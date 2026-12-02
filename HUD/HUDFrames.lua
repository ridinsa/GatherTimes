-- HUDFrames.lua : hiding the stock minimap decorations, addon skins / buttons and the stock tracking button
-- while the HUD is up. Part of the HUD module (see HUD.lua for the file layout).
local _, GT = ...
local HUD = GT.HUD

-- State private to this file
local hidden = {}                   -- frame -> true when WE hid it
local hookedHide, hidByOther, hidingNow = {}, {}, false   -- see HookHide: Hide() calls made by other addons
local managed = {}                  -- frame -> "deco" | "addon" | "tracking"
local hookedShow = {}
local cachedAddonFrames = {}
local addonCacheStale = true
local addonHideIndex, addonHideActive = 1, false
local addonChildScanThread, mbbWidgetScanThread

local SKIN_SCAN_BUDGET_MS, SKIN_SCAN_MAX_ITEMS = 0.75, 40
local scanClock, scanStarted, scanProcessed

local function BeginScanSlice()
    scanClock = debugprofilestop
    scanStarted = scanClock and scanClock()
    scanProcessed = 0
end

local function ScanSliceSpent()
    return scanProcessed >= SKIN_SCAN_MAX_ITEMS
        or (scanClock and scanClock() - scanStarted >= SKIN_SCAN_BUDGET_MS)
end

local function CountScanItem()
    scanProcessed = scanProcessed + 1
end

local function YieldScanIfSpent()
    if ScanSliceSpent() then coroutine.yield() end
end

---------------------------------------------------------------------------
-- Frame hiding (decorations, SexyMap, minimap buttons)
---------------------------------------------------------------------------

local DECORATIONS = {
    "MinimapCluster", "MinimapBackdrop", "MinimapBorder", "MinimapBorderTop",
    "MinimapZoomIn", "MinimapZoomOut", "MinimapZoneTextButton", "MinimapZoneText",
    "TimeManagerClockButton", "TimeManagerClockTicker", "TimeManagerClockButtonTicker",
    "GameTimeFrame", "MinimapClock", "MinimapClockFrame", "MiniMapWorldMapButton",
    "MiniMapMailFrame", "MiniMapBattlefieldFrame", "MiniMapInstanceDifficulty",
    "MinimapToggleButton", "MinimapNorthTag", "MinimapCompassTexture",
}
local ADDON_EXCLUDE   = { "^GatherTimes", "^MiniMapTracking" }   -- never treated as addon frames (our own frames)

-- Minimap skinning / re-anchoring addons. When one of these is loaded we also look at the frames and
-- textures it parents to the Minimap (borders, backdrops, panels, coordinate text ...), not just named buttons.
-- /gthud scan forces this for addons that are not on the list.
local SKIN_ADDONS = { "SexyMap", "Chinchilla", "ElvUI", "Tukui", "pfUI", "BasicMinimap", "SpartanUI", "Leatrix_Plus" }

local function IsAddonLoadedByName(n)
    local f = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    return f and f(n)
end

-- The list only changes when another addon loads, so it is built once and rebuilt after InvalidateAddonCache()
-- (this is asked every 0.1 s by the watcher: no IsAddOnLoaded calls and no new tables per tick).  Read-only for callers.
local skinCache
local function LoadedSkinAddons()
    if skinCache then return skinCache end
    local t = {}
    for _, n in ipairs(SKIN_ADDONS) do
        if IsAddonLoadedByName(n) then t[#t + 1] = n end
    end
    skinCache = t
    return t
end

local function SkinScanEnabled()
    return (HUD.root and HUD.root.deepScan and HUD.PerfLevel() == 0) or #LoadedSkinAddons() > 0   -- deep scan is off in Balanced / Lowest
end

-- Re-hide anything we manage if another addon shows it while the HUD is up.
-- (Stock tracking frames are always kept hidden: the HUD has its own tracking button.)
local HideFrame
local function ManagedShowHook(self)
    local kind = managed[self]
    if not kind then return end
    if not HUD.IsActive() then
        -- HUD off: only the stock tracking frames matter, and only while the HUD's own button replaces them
        if kind == "tracking" and HUD.db and HUD.db.tracking and HUD.UseOwnIdle and HUD.UseOwnIdle() then
            hidingNow = true; self:Hide(); hidingNow = false
        end
        return
    end
    if kind == "deco" or kind == "tracking"
       or (kind == "addon" and HUD.db.hideAddons) then
        HideFrame(self, kind)
    end
end

local function HookShow(f)
    if f.Show and not hookedShow[f] then
        hookedShow[f] = true
        hooksecurefunc(f, "Show", ManagedShowHook)
        if f.SetShown then       -- the game shows some of these with SetShown(true), which does not run the Show hook
            hooksecurefunc(f, "SetShown", function(self, shown) if shown then ManagedShowHook(self) end end)
        end
    end
end

-- A Hide() call on a frame the HUD hid, made by anyone but the HUD, means another addon wants it hidden too.
-- Those frames are not given back when the HUD turns off.
local function HookHide(f)
    if f.Hide and not hookedHide[f] then
        hookedHide[f] = true
        hooksecurefunc(f, "Hide", function(self)
            if not hidingNow and hidden[self] then hidByOther[self] = true end
        end)
    end
end

local function HideFrameInner(f, kind)
    if not (f and f.IsShown) then return end
    managed[f] = managed[f] or kind
    HookShow(f)
    HookHide(f)
    if f:IsShown() then
        hidingNow = true
        f:Hide()
        hidingNow = false
        hidden[f] = true
        hidByOther[f] = nil
    end
end

-- Some frames refuse method calls from addons ("Wrong object type for function", "bad self"). One such frame must
-- not abort the whole pass (an error while the HUD switches on makes ApplyHud roll the HUD back off), so every
-- single frame goes through pcall and is skipped when it fails.
HideFrame = function(f, kind)
    local ok = pcall(HideFrameInner, f, kind)
    if not ok then hidingNow = false end
end

-- GetChildren() / GetRegions() / GetAnimationGroups() return their objects as a vararg list. Packing that into
-- { ... } to loop over it builds a new table on every call, and these run every sweep. EachArg walks the values
-- straight off the stack instead: no table. fn must be a file-level function (a closure made per call would
-- allocate again), so anything it needs besides the object lives in an upvalue.
local function EachArg(fn, ...)
    for i = 1, select("#", ...) do fn((select(i, ...))) end
end

local function HideAsDeco(f) HideFrame(f, "deco") end

-- Finding the addon minimap buttons means looking through _G. On setups with many addons that is tens of
-- thousands of keys, and doing it in one go trips the client's "script ran too long" watchdog. So the scan is
-- time-sliced (about 3 ms per frame) and uses a cheap string prefilter instead of 7 pattern matches per key.
local cachedSet = {}
local scanKey, scanning, scanRestarts = nil, false, 0
local HideAddonFrames

local function MatchesAddonName(name)
    if name:sub(1, 11) == "GatherTimes" or name:sub(1, 15) == "MiniMapTracking" then return false end
    local c = name:byte(1)
    -- common button prefixes: SexyMap, LibDBIcon, MBB, MinimapButtonButton, and MinimapButtonCollect
    if c == 83 or c == 76 or c == 77 then            -- S, L, M
        if name:sub(1, 7) == "SexyMap" or name:sub(1, 12) == "LibDBIcon10_"
           or name:sub(1, 4) == "MBB_" or name:sub(1, 19) == "MinimapButtonButton"
           or name:sub(1, 20) == "MinimapButtonCollect" then
            return true
        end
    end
    if name:byte(-1) == 110 and name:sub(-5) == "utton" then   -- ends in "n": "...utton"
        return name:find("[Mm]ini[Mm]ap[Bb]utton$") ~= nil
    end
    return false
end

local function CacheIfFrame(name)
    local f = rawget(_G, name)
    if type(f) == "table" and not cachedSet[f] and type(f.Hide) == "function" and type(f.IsShown) == "function" then
        cachedSet[f] = true
        cachedAddonFrames[#cachedAddonFrames + 1] = f
        if HUD.IsActive() and HUD.db and HUD.db.hideAddons and not addonHideActive then
            addonHideIndex, addonHideActive = #cachedAddonFrames, true
        end
    end
end

local function ScanSlice()
    local started = debugprofilestop and debugprofilestop() or 0
    local count = 0
    local ok = pcall(function()
        local k = scanKey
        while true do
            k = next(_G, k)
            if k == nil then scanning = false; scanKey = nil; return end
            scanKey = k
            if type(k) == "string" and MatchesAddonName(k) then CacheIfFrame(k) end
            count = count + 1
            if count % 250 == 0 and debugprofilestop and debugprofilestop() - started > 3 then return end
        end
    end)
    if not ok then
        -- _G changed under the iterator ("invalid key to next"): start over, but not forever
        scanKey = nil
        scanRestarts = scanRestarts + 1
        if scanRestarts > 5 then scanning = false end
    end
    if scanning then
        C_Timer.After(0, ScanSlice)
    elseif HUD.IsActive() then
        HideAddonFrames()       -- scan finished: hide whatever it found
    end
end

local function GetFrameName(c) return c.GetName and c:GetName() end

local function CacheMinimapChild(c)
    local okn, n = pcall(GetFrameName, c)
    if okn and n and MatchesAddonName(n) then CacheIfFrame(n) end
end

local function CacheMinimapChildren(...)
    for i = 1, select("#", ...) do
        CacheMinimapChild(select(i, ...))
        CountScanItem()
        YieldScanIfSpent()
    end
end

local function RunMinimapChildCacheScan()
    CacheMinimapChildren(Minimap:GetChildren())
end

local function ProcessMinimapChildCacheSlice()
    if not addonChildScanThread or ScanSliceSpent() then return end
    local ok, err = coroutine.resume(addonChildScanThread)
    if not ok then
        addonChildScanThread = nil
        error(err, 0)
    end
    if coroutine.status(addonChildScanThread) == "dead" then addonChildScanThread = nil end
end

local function IsAnchoredToMBB(frame, mainButton)
    if frame == mainButton or not (frame.GetNumPoints and frame.GetPoint) then return false end
    local ok, count = pcall(frame.GetNumPoints, frame)
    if not ok or type(count) ~= "number" then return false end
    for i = 1, count do
        local okPoint, _, relativeTo = pcall(frame.GetPoint, frame, i)
        if okPoint and relativeTo == mainButton then return true end
    end
    return false
end

local function ScanMBBWidgets(...)
    local mainButton = rawget(_G, "MinimapButtonButtonButton")
    if not mainButton then return end
    for i = 1, select("#", ...) do
        local frame = select(i, ...)
        if IsAnchoredToMBB(frame, mainButton) then HideFrame(frame, "addon") end
        CountScanItem()
        YieldScanIfSpent()
    end
end

local function RunMBBWidgetScan()
    ScanMBBWidgets(UIParent:GetChildren())
end

local function ProcessMBBWidgetScanSlice()
    if not mbbWidgetScanThread or ScanSliceSpent() then return end
    local ok, err = coroutine.resume(mbbWidgetScanThread)
    if not ok then
        mbbWidgetScanThread = nil
        error(err, 0)
    end
    if coroutine.status(mbbWidgetScanThread) == "dead" then mbbWidgetScanThread = nil end
end

local function RefreshAddonFrameCache()
    addonCacheStale = false
    wipe(cachedAddonFrames)
    wipe(cachedSet)
    addonHideIndex, addonHideActive = 1, false
    -- quick, cheap sources first so the HUD is clean immediately
    local lib = _G.LibStub and _G.LibStub("LibDBIcon-1.0", true)
    if lib and lib.GetButtonList then
        for _, n in ipairs(lib:GetButtonList()) do CacheIfFrame("LibDBIcon10_" .. n) end
    end
    CacheIfFrame("MinimapButtonButtonButton")
    addonChildScanThread = coroutine.create(RunMinimapChildCacheScan)
    mbbWidgetScanThread = rawget(_G, "MinimapButtonButtonButton")
        and UIParent and UIParent.GetChildren and coroutine.create(RunMBBWidgetScan) or nil
    if scanning then
        -- a scan is already running but the cache was just wiped: restart it so nothing it already passed is lost
        scanKey, scanRestarts = nil, 0
    else
        scanning, scanKey, scanRestarts = true, nil, 0
        C_Timer.After(0, ScanSlice)
    end
end

-- One pass over the Minimap's children / regions looks at each object through these two functions. The size limit
-- is passed in an upvalue so no closure is created per object (they used to be, one pcall(function() ... end) each).
local sweepLimit = 0

local function SweepChild(c)
    local name = c:GetName()
    if name then
        local skip = false
        for _, pat in ipairs(ADDON_EXCLUDE) do
            if name:find(pat) then skip = true; break end
        end
        if not skip and c:GetWidth() >= sweepLimit then HideFrame(c, "addon") end
    elseif c:GetNumPoints() >= 2 or c:GetWidth() >= sweepLimit then
        HideFrame(c, "addon")
    end
end

local function SweepRegion(r)
    -- unnamed textures / text, or a named one as wide as the stock minimap (SexyMap names its border textures)
    if r.IsObjectType and (r:IsObjectType("Texture") or r:IsObjectType("FontString"))
       and (not r:GetName() or r:GetWidth() >= sweepLimit) then
        HideFrame(r, "addon")
    end
end

local function SweepChildSafe(c) pcall(SweepChild, c) end
local function SweepRegionSafe(r) pcall(SweepRegion, r) end

local sweepAcc, sweepFull, sweepCount = 0, 0, -1
local skinScanThread, skinScanActive = nil, false

local function ProcessSkinObject(object, isRegion)
    if isRegion then
        SweepRegionSafe(object)
    else
        SweepChildSafe(object)
    end
    CountScanItem()
    YieldScanIfSpent()
end

local function ProcessSkinObjects(isRegion, ...)
    for i = 1, select("#", ...) do
        ProcessSkinObject(select(i, ...), isRegion)
    end
end

local function RunSkinScan()
    -- Keep the API's returned objects on the coroutine stack instead of copying them into full temporary arrays.
    ProcessSkinObjects(false, Minimap:GetChildren())
    ProcessSkinObjects(true, Minimap:GetRegions())
    sweepFull = 0
end

local function BeginSkinScan()
    sweepLimit = (HUD.OrigWidth() or HUD.MINIMAP_BASE_SIZE) * 0.9
    sweepFull = 0
    skinScanThread = coroutine.create(RunSkinScan)
    skinScanActive = true
end

local function ProcessSkinScanSlice()
    if not skinScanThread or ScanSliceSpent() then return end
    local ok, err = coroutine.resume(skinScanThread)
    if not ok then
        skinScanThread, skinScanActive = nil, false
        error(err, 0)
    end
    if coroutine.status(skinScanThread) == "dead" then
        skinScanThread = nil
        skinScanActive = false
    end
end

local function BeginCachedAddonHide()
    if addonCacheStale then RefreshAddonFrameCache() end
    addonHideIndex, addonHideActive = 1, true
end

local function ProcessCachedAddonHideSlice()
    if not addonHideActive then return end
    while addonHideIndex <= #cachedAddonFrames and not ScanSliceSpent() do
        HideFrame(cachedAddonFrames[addonHideIndex], "addon")
        addonHideIndex = addonHideIndex + 1
        CountScanItem()
    end
    if addonHideIndex > #cachedAddonFrames then addonHideActive = false end
end

function HideAddonFrames()
    if not HUD.db.hideAddons then
        -- setting turned off while the HUD is up: give the addon frames back
        addonHideActive, skinScanActive, skinScanThread = false, false, nil
        addonChildScanThread, mbbWidgetScanThread = nil, nil
        for f in pairs(hidden) do
            if managed[f] == "addon" then f:Show(); hidden[f] = nil end
        end
        return
    end
    BeginScanSlice()
    BeginCachedAddonHide()
    ProcessCachedAddonHideSlice()
    ProcessMBBWidgetScanSlice()
    if SkinScanEnabled() then
        -- Skins/borders/panels that an addon hung on the Minimap. Map pins (HereBeDragons, GatherMate2, TomTom)
        -- are small single-anchor frames, so they never match: anonymous frames need 2+ anchors or to be as
        -- wide as the stock minimap, named frames only the latter. The immediate pass gets one bounded slice;
        -- SkinSweep finishes the snapshot over later updates.
        sweepCount = (Minimap:GetNumChildren() or 0) * 1000 + (Minimap:GetNumRegions() or 0)
        sweepAcc, sweepFull = 0, 0
        BeginSkinScan()
        ProcessSkinScanSlice()
    end
end

-- SexyMap and other skins can create or resize their frames and textures after the HUD came up, so the scan above
-- is continued in bounded slices and restarted when child counts change or the fallback interval expires.
-- A new frame or texture on the Minimap shows up in its child / region count and is handled at the next 0.5 s
-- check; a frame that was only resized is caught by the full pass every 4 s. Both intervals are stretched by the
-- Performance level (Balanced x2, Lowest x3).
function HUD.SkinSweep(dt)
    if not (HUD.IsActive() and HUD.db and HUD.db.hideAddons) then
        sweepAcc, sweepFull, sweepCount = 0, 0, -1
        addonHideActive, addonHideIndex = false, 1
        skinScanActive, skinScanThread = false, nil
        addonChildScanThread, mbbWidgetScanThread = nil, nil
        return
    end
    BeginScanSlice()
    if SkinScanEnabled() then
        dt = dt or 0
        sweepAcc = sweepAcc + dt
        -- the Eagle map adds no frames of its own, so the checks can be half as frequent while it is up
        local slow = HUD.PerfSlow() * (HUD.S.eagleMode and 2 or 1)
        if not skinScanActive then sweepFull = sweepFull + dt end
        if sweepAcc >= 0.5 * slow then
            sweepAcc = 0
            local count = (Minimap:GetNumChildren() or 0) * 1000 + (Minimap:GetNumRegions() or 0)
            if count ~= sweepCount or (not skinScanActive and sweepFull >= 4 * slow) then
                sweepCount = count
                BeginCachedAddonHide()
                BeginSkinScan()
            end
        end
    else
        sweepAcc, sweepFull, sweepCount = 0, 0, -1
        skinScanActive, skinScanThread = false, nil
    end
    ProcessCachedAddonHideSlice()
    ProcessMBBWidgetScanSlice()
    ProcessMinimapChildCacheSlice()
    if skinScanActive then ProcessSkinScanSlice() end
end

local function HideDecorations()
    for _, name in ipairs(DECORATIONS) do HideFrame(_G[name], "deco") end
    -- newer clients keep the +/- zoom buttons as fields of the Minimap (not globals) and show them while the mouse is over it
    for _, key in ipairs({ "ZoomIn", "ZoomOut", "ZoomHitArea" }) do
        if Minimap and type(Minimap[key]) == "table" then HideFrame(Minimap[key], "deco") end
    end
    if HUD.HideClockFrames then HUD.HideClockFrames() end
    HideAddonFrames()
end

local CLOCK_FRAMES = {
    "TimeManagerClockButton", "TimeManagerClockTicker", "TimeManagerClockButtonTicker",
    "GameTimeFrame", "MinimapClock", "MinimapClockFrame",
}

local HideTree
function HideTree(frame)
    if not frame then return end
    HideFrame(frame, "deco")
    if frame.GetRegions then EachArg(HideAsDeco, frame:GetRegions()) end
    if frame.GetChildren then EachArg(HideTree, frame:GetChildren()) end
end

function HUD.HideClockFrames()
    for i = 1, #CLOCK_FRAMES do
        HideTree(_G[CLOCK_FRAMES[i]])
    end
end

-- Frames whose visibility is driven by game state: what was true when the HUD hid them may be stale by now, so ask
-- the game again instead of blindly showing them (a mail icon must not come back after the mail was taken).
local function StillWanted(f)
    local mail = _G.MiniMapMailFrame
    if mail and (f == mail or f == _G.MiniMapMailIcon) and HasNewMail then
        return HasNewMail() and true or false
    end
    return true
end

local function ShowDecorations()
    for f in pairs(hidden) do
        if not hidByOther[f] and StillWanted(f) then f:Show() end
        hidden[f] = nil
        hidByOther[f] = nil
    end
end

local rehidePending = false
local function DoRehide()
    rehidePending = false
    if HUD.IsActive() then HideDecorations() end
end

local function ScheduleRehide()
    if rehidePending then return end
    rehidePending = true
    C_Timer.After(1, DoRehide)
end

---------------------------------------------------------------------------
-- Stock tracking button: kept out of the way while the HUD is up
---------------------------------------------------------------------------

-- The HUD has its own tracking button (Tracking.lua). The stock frames are only hidden here, never moved,
-- skinned or restyled, so SexyMap / BasicMinimap / ElvUI etc. can do whatever they like with them.
-- With SexyMap the stock button is a child of the Minimap, so without this it would follow the Minimap onto
-- the HUD (invisible at alpha 0 until the mouse happens to touch it).

local trackingShown = {}                -- stock tracking frame -> was it shown before we hid it

local function AddStockFrame(t, f)
    if type(f) == "table" and type(f.IsShown) == "function" and type(f.Hide) == "function" then
        t[#t + 1] = f
    end
end

-- into (optional): a table to refill instead of building a new one. Callers outside this file pass nothing and
-- get a fresh table they may keep; the periodic callers below hand in their own scratch table.
local function StockTrackingFrames(into)
    local t = into or {}
    if into then wipe(t) end
    AddStockFrame(t, _G.MiniMapTracking)
    AddStockFrame(t, _G.MiniMapTrackingButton)      -- child of MiniMapTracking; BasicMinimap re-parents it separately
    AddStockFrame(t, _G.MiniMapTrackingFrame)
    local cluster = _G.MinimapCluster
    if type(cluster) == "table" and type(cluster.Tracking) == "table" then
        AddStockFrame(t, cluster.Tracking)          -- newer client layouts
        AddStockFrame(t, cluster.Tracking.Button)
    end
    return t
end

local hideStockScratch, showStockScratch = {}, {}

local function HideStockTracking()
    for _, f in ipairs(StockTrackingFrames(hideStockScratch)) do
        if trackingShown[f] == nil then trackingShown[f] = f:IsShown() and true or false end
        managed[f] = "tracking"
        HookShow(f)
        if f:IsShown() then f:Hide() end
    end
end

-- Classic Era only shows MiniMapTracking while a tracking ability is active, and Blizzard decides that itself.
-- Tracking may have changed while the HUD was up, so ask Blizzard first and only then fall back to our memory.
local function RestoreStockFrame(f, wasShown)
    if type(f.UpdateState) == "function" and pcall(f.UpdateState, f) then return end
    if f == _G.MiniMapTracking then
        if type(_G.MiniMapTracking_Update) == "function" and pcall(_G.MiniMapTracking_Update) then return end
        local tex = _G.GetTrackingTexture and _G.GetTrackingTexture()
        if tex then f:Show() else f:Hide() end
        return
    end
    if wasShown then f:Show() end
end

local function ReleaseStockTracking()
    for f, wasShown in pairs(trackingShown) do
        trackingShown[f] = nil
        managed[f] = nil
        RestoreStockFrame(f, wasShown)
    end
end

-- HUD off: which tracking button is the one the player sees?
--   "stock" Blizzard's button, kept visible by the polling below: minimap addons (SexyMap "On Hover", ...) fade
--           it through animations, un-hooked method tables or a fade on a parent frame, none of which a
--           hooksecurefunc can see, so every 0.1 s we undo the fade on the button and its fading parents
--   "own"   the HUD's button (parented to UIParent, so no minimap addon can fade it); the stock one is hidden
--   "auto"  "own" when a minimap skin addon (SexyMap, ElvUI, ...) is loaded, otherwise "stock"
function HUD.UseOwnIdle()
    local mode = HUD.db and HUD.db.trackIdle or "auto"
    if mode == "own" then return true end
    if mode == "stock" then return false end
    return #LoadedSkinAddons() > 0
end

local function StockWanted()
    return not HUD.IsActive() and HUD.db and HUD.db.tracking and not HUD.UseOwnIdle()
end

-- Can this character track anything right now? Classic Era lists no tracking types (count 0 or missing) and
-- only exposes the active tracking icon, so that counts too.
local function CanTrack()
    local cm = _G.C_Minimap
    local getNum = _G.GetNumTrackingTypes or (cm and cm.GetNumTrackingTypes)
    if getNum then
        local ok, n = pcall(getNum)
        if ok and type(n) == "number" and n > 0 then return true end
    end
    if _G.GetTrackingTexture then
        local ok, tex = pcall(_G.GetTrackingTexture)
        if ok and tex then return true end
    end
    return false
end

-- Parents we never touch: they carry the user's own minimap opacity / the whole UI.
local function IsProtected(fr)
    return fr == _G.UIParent or fr == _G.WorldFrame or fr == _G.Minimap or fr == _G.MinimapCluster
end

local function StopGroup(g)
    if g.IsPlaying and g:IsPlaying() and g.Stop then pcall(g.Stop, g) end
end

local function StopAnims(fr)
    if fr.GetAnimationGroups then EachArg(StopGroup, fr:GetAnimationGroups()) end
end

local function Unfade(fr, onlyIfInvisible)
    StopAnims(fr)
    if fr.GetAlpha and fr.SetAlpha then
        local al = fr:GetAlpha()
        if al < (onlyIfInvisible and 0.05 or 1) then fr:SetAlpha(1) end
    end
end

local function UnfadeIfInvisible(fr) Unfade(fr, true) end

-- Button, its child frames and its icon/border textures, plus every container above it, are forced
-- visible on each tick. Nothing here is skipped because it "looks fine": the fade may sit on any of them,
-- and a hidden parent still reports alpha 1.
local function ForceStock(f)
    if not f:IsShown() then f:Show() end
    Unfade(f)
    if f.GetChildren then EachArg(UnfadeIfInvisible, f:GetChildren()) end
    if f.GetRegions then EachArg(UnfadeIfInvisible, f:GetRegions()) end
    local p = f:GetParent()
    local guard = 0
    while p and not IsProtected(p) and guard < 8 do
        Unfade(p)
        if p.IsShown and not p:IsShown() and p.Show then p:Show() end
        p = p.GetParent and p:GetParent() or nil
        guard = guard + 1
    end
end

-- light = true: periodic check only (no call into Blizzard's own update)
function HUD.ShowStockTracking(light)
    if not StockWanted() or not CanTrack() then return end
    if not light and type(_G.MiniMapTracking_Update) == "function" then pcall(_G.MiniMapTracking_Update) end
    for _, f in ipairs(StockTrackingFrames(showStockScratch)) do
        if f.SetAlpha and f.Show then ForceStock(f) end
    end
end

-- Called from HUD.OnUpdate (GatherTimes' update loop) every frame.  It checks every 0.1 s while something is off
-- (a minimap addon fading the stock button), and only every 0.5 s while all is fine.  The frame list is cached
-- for a few seconds instead of being rebuilt on every tick.
local watcherAcc, watcherWait = 0, 0.1
local stockCache, stockCacheAt = {}, nil

local function CachedStockFrames()
    local now = GetTime()
    if not stockCacheAt or now - stockCacheAt > 5 then
        StockTrackingFrames(stockCache)         -- refilled in place, the table itself lives for the whole session
        stockCacheAt = now
    end
    return stockCache
end

-- is every stock tracking frame really visible?  (effective alpha / visibility include ALL parents: the fade may
-- sit on any container above the button)
local function StockLooksFine()
    for _, f in ipairs(CachedStockFrames()) do
        if not (f:IsVisible() and f:GetEffectiveAlpha() >= 0.99) then return false end
    end
    return true
end

local function WatcherTick(dt)
    watcherAcc = watcherAcc + dt
    if watcherAcc < watcherWait * HUD.PerfSlow() then return end
    watcherAcc = 0
    if HUD.IsActive() or not (HUD.db and HUD.db.tracking) then watcherWait = 0.5; return end
    if HUD.UseOwnIdle() then
        -- our own button replaces Blizzard's: keep the stock one out of sight (no duplicate)
        watcherWait = 0.1
        for _, f in ipairs(CachedStockFrames()) do
            managed[f] = "tracking"
            HookShow(f)             -- hide it the instant Blizzard shows it again, no flicker
            if f:IsShown() then f:Hide() end
        end
        local btn = _G.GatherTimesHUDTrackingButton
        -- a character that cannot track never gets the button: do not retry it ten times a second
        if CanTrack() and not (btn and btn:IsShown()) then HUD.Tracking.Update() end
    elseif not CanTrack() or StockLooksFine() then       -- nothing to track, or all fine: check less often
        watcherWait = 0.5
    else
        watcherWait = 0.1
        HUD.ShowStockTracking(true)
    end
end

---------------------------------------------------------------------------
-- What the other HUD files use
---------------------------------------------------------------------------

HUD.IsAddonLoadedByName = IsAddonLoadedByName
HUD.LoadedSkinAddons = LoadedSkinAddons
HUD.StockTrackingFrames = StockTrackingFrames
HUD.HideDecorations = HideDecorations
HUD.ShowDecorations = ShowDecorations
HUD.HideStockTracking = HideStockTracking
HUD.ReleaseStockTracking = ReleaseStockTracking
HUD.ScheduleRehide = ScheduleRehide
HUD.WatcherTick = WatcherTick
function HUD.InvalidateAddonCache() addonCacheStale = true; skinCache = nil end
function HUD.IsHiddenByHud(f) return hidden[f] or false end

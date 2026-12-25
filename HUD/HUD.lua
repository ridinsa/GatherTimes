-- HUD.lua : the built-in minimap HUD module of GatherTimes.
--
-- Gathering overlay for WoW Classic Era (Interface 11509): minimap takeover + restore, mask selection
-- (Masks\a00.tga, the blank mask), player arrow, rings, compass letters, heading readout, the HUD's own tracking
-- button, and the refresh of the node pins (GatherTimes timers / spawn spots, GatherMate2, TomTom) that
-- live on the Minimap.
--
-- File layout (HUD\, loaded in this order by GatherTimes.toc; all files share one table, GT.HUD):
--   HUD.lua            this file, the core: constants, defaults, helpers, the shared state table HUD.S, HUD.Cfg
--   HUDProfiles.lua    saved variables (GatherTimesDB.hud) and the profiles
--   HUDMinimap.lua     minimap mask, takeover / restore, player arrow, mouse state, ping marker
--   GatherTimes_Eagle\HUDEagle.lua (load on demand)  Eagle Eye / remote-view detection, the Eagle map switch, preview, zoom and size keys
--   HUDApply.lua       applying and restoring the HUD, keeping it in place against other minimap addons
--   HUDSet.lua         Preview, SetEnabled / Toggle and HUD.Set (the one entry point for settings)
--   HUDLifecycle.lua   HUD.Init / OnEvent / OnUpdate (called by Events.lua)
--   HUDFrames.lua      hiding minimap decorations and addon skins / buttons, and the stock tracking button
--   HUDPins.lua        asks the node pins on the minimap to lay themselves out again
--   HUDAutoGather.lua  switches the HUD on while Find Herbs / Minerals / Treasure is active
--   HUDOverlay.lua     rings, compass letters, heading readout
--   HUDTracking.lua    the HUD's own tracking button
--   HUDSlash.lua       /gthud commands and the status / info output
--   HUDConfig.lua      the HUD settings panel
-- Runtime state that other files need is reached through HUD.* functions (HUD.IsActive(), HUD.OrigWidth(),
-- HUD.WasAutoEnabled() ...), never by sharing locals: a file-level `local` is private to its file.
-- The files split out of this one share their runtime values in the table HUD.S (local S = HUD.S) and their
-- internal functions in HUD.I; neither is part of the public HUD.* API.
--
-- Ownership: these files hold the HUD logic only. GatherTimes owns the lifecycle:
--   * Events.lua  - ADDON_LOADED / PLAYER_ENTERING_WORLD / ... and the update loop call
--                   HUD.Init(), HUD.OnEvent(event, ...) and HUD.OnUpdate(elapsed)
--   * Core.lua    - slash commands (/gt hud ..., /gthud ...) call HUD.Slash(msg)
--   * Config.lua  - all settings live in GatherTimesDB.hud
--   * HUDConfig.lua - the HUD settings panel (opened from the HUD button in the main window)
-- No event frames, slash commands or SavedVariables of its own.

local addonName, GT = ...

local HUD = {}
GT.HUD = HUD

-- Keybinding labels (Key Bindings -> AddOns -> GatherTimes). The binding itself is in Bindings.xml.
BINDING_HEADER_GATHERTIMES = "GatherTimes"
BINDING_NAME_GATHERTIMES_HUD_TOGGLE = GT.TR("Toggle HUD")
BINDING_NAME_GATHERTIMES_EAGLE_ZOOM_IN = GT.TR("Eagle map: zoom in")
BINDING_NAME_GATHERTIMES_EAGLE_ZOOM_OUT = GT.TR("Eagle map: zoom out")
BINDING_NAME_GATHERTIMES_EAGLE_SIZE = GT.TR("Eagle map: next size")

---------------------------------------------------------------------------
-- Constants and defaults
---------------------------------------------------------------------------

local MINIMAP_BASE_SIZE = 140            -- stock minimap diameter (fallback only)
-- Size actually used on screen: the saved value limited to what fits right now. The profile itself keeps the
-- value the player chose, so one login at a small window or high UI scale no longer shrinks it for good.
function HUD.EffectiveSize(db)
    db = db or HUD.db
    local v = db and db.size or HUD.DEFAULTS.size
    return math.max(HUD.LIMITS.size[1], math.min(v, HUD.MaxSize()))
end
-- largest HUD size that fits on the screen: a bigger map is pushed down by the game (ring moves off-centre)
function HUD.MaxSize()
    local screen = UIParent and UIParent:GetHeight() or 0
    return math.max(150, math.min(HUD.LIMITS.size[2], math.floor(screen)))
end
local STOCK_MASK     = "Textures\\MinimapMask"
local STOCK_ARROW    = "Interface\\Minimap\\MinimapArrow"
HUD.MINIMAP_BASE_SIZE = MINIMAP_BASE_SIZE   -- (HUDFrames.lua)

HUD.BLIP_SCALES = { 1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 1.8, 1.9, 2 }
HUD.LIMITS = {
    size = { 150, 1400 },
    eagleSize = { 150, 1400 },
    ring = { 0, 700 },
    ringYd = { 0, 250 },
    zoom = { 0, 5 },
    trackingX = { -1500, 1500 },
    trackingY = { -1000, 1000 },
    trackingSize = { 20, 80 },
    ringDensity  = { 4, 128 },
    idleX = { -1500, 1500 },
    idleY = { -1500, 1500 },
}

-- Per-profile settings
HUD.DEFAULTS = {
    size          = 770,
    blipScale     = 1.4,           -- scale minimap blips while keeping the HUD map the same size
    alpha         = 0,             -- 0 = fully transparent map, 1 = opaque (10% steps)
    zoom          = 0,
    rotate        = true,
    arrow         = true,          -- show the player arrow
    routeLine     = true,          -- show the route line on the minimap while the HUD is on
    compact       = false,         -- compact map: 75% size, no rings, no compass letters, no heading readout
    arrowScale    = 90,            -- player arrow size in %; 100 = the game's own arrow, anything else = the addon's arrow
    dirs          = false,         -- N/E/S/W letters
    heading       = false,         -- heading readout (e.g. "NE 45")
    priorityReadout = false,        -- nearest ready node, or nearest respawn timer
    routeReadout  = false,         -- current step of a planned route
    ring          = 179,           -- ring radius in px, 0 = off
    ring2         = 0,             -- optional second ring radius, 0 = off
    ringUnit      = "px",          -- "px": ring radius is in screen pixels, "yd": in yards (follows zoom and size)
    ringYd        = 0,             -- ring radius in yards (ringUnit = "yd"), 0 = off
    ring2Yd       = 0,             -- second ring in yards, 0 = off
    ringColor     = { 1, 1, 1, 0.6 },
    ringColor2    = { 1, 1, 1, 0.6 },   -- colour of the second ring
    ringCombatRed = true,              -- temporarily turn ring 1 red while in combat (on by default)
    ringThickness = 2,
    ringSegments  = 256,
    ringStyle     = "solid",       -- "solid" (line), "stripes" or "dots"
    ringDensity   = 128,           -- stripes or dots around the ring (4-128)
    tracking      = true,          -- show the HUD's own tracking button
    trackingSize  = 50,            -- tracking button size in px (was fixed at 31)
    idleX         = 0,             -- tracking button offset while the HUD is OFF (from the minimap's top-left)
    idleY         = 0,
    trackIdle     = "stock",       -- tracking button while the HUD is OFF: "auto" | "own" | "stock"
    trackingX     = 7,             -- tracking button offset from its default spot (right edge of the HUD)
    trackingY     = 347,
    hideAddons    = true,          -- hide minimap addon skins / button frames (SexyMap, ElvUI, LibDBIcon ...)
    mountFade     = false,         -- hide the HUD while mounted
    autoGather    = false,         -- auto-enable while Find Herbs/Minerals/Treasure is active
    autoOffCity   = true,          -- auto-disable the HUD in resting cities, towns and inns
    -- Eagle Eye map: while the hunter's Eagle Eye is on, the HUD stays on but the map is drawn centred, at its
    -- own size / mask / zoom, without the compass letters and readouts (the camera is away from the character).
    eagleMap      = true,          -- false = the old behaviour: the HUD is switched off during Eagle Eye
    eagleSize     = 310,           -- map diameter in px
    eagleAlpha    = 0,             -- map opacity (mask a00 ... a10), 1 = opaque
    eagleZoom     = 0,
    eagleRotate   = true,          -- rotate with the camera direction
    eagleScale    = true,          -- distance scale: the edge of the map and a half-way ring, labelled in yards
    eagleArrow    = true,          -- keep your own arrow on the Eagle map: the map is centred on your body, the camera is away
    eagleNearest  = true,          -- readout of the nearest known node (name, ready / time left, yards) while it is up
    nodeDotShow   = true,          -- show ready-node circles on the map
    nodeDots      = true,          -- pulse ready-node circles; off keeps a static circle (HUDPins.lua)
    nodeDotsAll   = false,         -- include all enabled items instead of only the current selection
    hideLabelsIdle = true,         -- hide the Gx labels and (G) timers on the normal minimap; they show while the HUD is on
    eagleAutoZoom = true,          -- zoom the Eagle map in as far as it can go while the nearest READY node still fits (this view only; the zoom keys switch it off for the view)
    eagleReadyOnly = false,        -- the Eagle map shows the labels of READY nodes only (overrides eagleHideLabels): waiting timers stay hidden
    eagleHideLabels = true,        -- hide the Gx group labels and the (G) timers on the map while the Eagle map is up
    hideLayer     = true,          -- hide the layer info (e.g. "Layer 1") while the HUD or the Eagle map is on
    eagleHover    = true,          -- the Eagle map takes the mouse (clicks pass through) so the game's herb / ore hover tooltips work
    eagleHoverKey = "auto",        -- Eagle map hover key, independent from the normal HUD's hudHoverKey
    hudHoverKey   = "ctrl",        -- normal HUD hover key; an old saved "alt" means "auto"
    hudHover      = true,          -- the HUD map shows node hover tooltips in auto mode (off: it ignores the mouse)
    chaseReadout  = false,         -- in combat: the enemies targeting you, with their distance in yards (HUDChase.lua)
    chaseOffX     = 0,             -- that list sits just below the HUD map; these move it from there (px)
    chaseOffY     = 0,
}

function HUD.NormalizeBlipScale(value)
    local best, distance = HUD.BLIP_SCALES[1], math.huge
    for _, scale in ipairs(HUD.BLIP_SCALES) do
        local d = math.abs(value - scale)
        if d < distance then best, distance = scale, d end
    end
    return best
end


---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------

local function Print(msg)
    GT.cprint("|cff33ff99HUD:|r " .. tostring(msg))
end
HUD.Print = Print

local function Debug(msg)
    if HUD.root and HUD.root.debug then Print("|cff888888" .. tostring(msg) .. "|r") end
end

local function Clamp(v, lo, hi)
    v = tonumber(v)
    if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then return lo end
    return math.max(lo, math.min(hi, v))
end
local function Round(v)
    v = tonumber(v)
    if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then return 0 end
    return math.floor(v + 0.5)
end
HUD.Clamp, HUD.Round = Clamp, Round

local function CopyAny(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, x in pairs(v) do t[k] = CopyAny(x) end
    return t
end

local function MaskPath(alpha)
    local step = math.floor(Clamp(alpha, 0, 1) * 10 + 0.5)
    return string.format("Interface\\AddOns\\%s\\Masks\\a%02d.tga", addonName, step)
end
local BLANK_TEXTURE = MaskPath(0)   -- a00.tga is fully transparent

---------------------------------------------------------------------------
-- State (runtime only; nothing here is written to SavedVariables)
---------------------------------------------------------------------------

local S = {
    active = false,                  -- the HUD is on
    autoEnabled = false,             -- HUD was switched on by autoGather
    orig = nil,                      -- snapshot of the stock minimap
    applying = false,                -- true while WE move the minimap (ignored by the re-apply hooks)
    eagleMode = false,               -- the Eagle Eye map is up (HUD on, drawn with the eagle* settings)
    eaglePreview = false,            -- the settings panel's Preview button holds the Eagle map up without Eagle Eye
    eagleSizeStep = 1,               -- which of EAGLE_SIZE_STEPS the "next size" key is on
    charState = nil,                 -- GatherTimesDB.hud.chars[charKey]
    eagleSuspended = false,          -- legacy Eagle Eye mode: the HUD is switched off for now
    eagleBusy = false,               -- HUD.SetEnabled is being called by the Eagle code itself
    eagleAutoZoom = nil,             -- zoom picked by "auto-fit" for this Eagle view (nil = use the saved eagleZoom)
    eagleZoomManual = false,         -- a zoom key was used during this Eagle view: auto-fit leaves the zoom alone
}
HUD.S = S          -- the runtime state shared by all HUD files (never saved)
HUD.I = {}         -- internal functions shared between the HUD files (not part of the public HUD.* API)
local EAGLE_SIZE_STEPS = { 1, 1.5, 0.65 }   -- the "next size" key: the saved size, then bigger, then smaller (this view only)
HUD.EAGLE_SIZE_STEPS = EAGLE_SIZE_STEPS
function HUD.EagleSizeMul() return EAGLE_SIZE_STEPS[S.eagleSizeStep] or 1 end

-- The Eagle map code lives in the load-on-demand folder GatherTimes_Eagle (Core\Modules.lua loads it when it is in use).
-- Until it is loaded these answer "no remote view / nothing to do"; the real functions replace them (HUDEagle.lua).
do
    local function No() return false end
    local function Nothing() end
    HUD.EagleClass, HUD.EagleEyeActive, HUD.EagleSuspended, HUD.EaglePreviewing, HUD.EagleCastIsView = No, No, No, No, No
    HUD.EagleInvalidate, HUD.EagleCast, HUD.EagleCastEnd, HUD.EagleZoom, HUD.EagleNextSize = Nothing, Nothing, Nothing, Nothing, Nothing
    HUD.EagleAura, HUD.EagleLater = Nothing, Nothing
    -- the option was switched on in the world: load the map when this class has a remote view
    function HUD.EagleCheck()
        if not HUD.EagleLoaded and GT.ModuleWanted and GT.ModuleWanted("eagle") and GT.LoadModule("eagle", true) and HUD.EagleLoaded then
            return HUD.EagleCheck()
        end
    end
    -- Preview works for every class: it loads the map on the first click
    function HUD.EaglePreview(state)
        if not HUD.EagleLoaded and GT.LoadModule and GT.LoadModule("eagle") and HUD.EagleLoaded then
            return HUD.EaglePreview(state)
        end
        return false
    end
end


function HUD.IsActive() return S.active end
function HUD.WasAutoEnabled() return S.autoEnabled end      -- (HUDAutoGather.lua)
function HUD.OrigWidth() return S.orig and S.orig.width end   -- stock minimap width while the HUD is up (HUDFrames.lua)

-- The settings the map is drawn with right now: the profile, or - while the Eagle Eye map is up - the profile with
-- the eagle* values laid over it. Everything that draws the map or the overlay reads this, never HUD.db directly;
-- the profile itself is never changed by Eagle Eye.
local eagleView = setmetatable({}, { __index = function(_, k) return HUD.db and HUD.db[k] end })
-- Performance level (account-wide, HUD options, "Performance" tab):
--   0 Full      normal speed and saved ring detail; while the active HUD shows Eagle Eye, use HUD rings on the Eagle map
--   1 Balanced  the Eagle map stays, its own rings are hidden and the HUD's rings are used instead; rings are capped at PERF_MAX_SEGMENTS pieces;
--               the update loops run slower; deep scan is off
--   2 Lowest    no rings, no Eagle map (the names still show during Eagle Eye); slowest loops; deep scan is off
-- The levels are views over the profile, so the saved ring values are never changed: back on Full they return.
local PERF_MAX_SEGMENTS = 48
local PERF_TICK  = { [0] = 1, 3, 4 }      -- compass letters / heading (base 0.03 s) and the player arrow (Lowest 0.12 s: still smooth enough to read)
local PERF_SLOW  = { [0] = 1, 2, 3 }      -- readouts, ring radius check, watcher, skin sweep (their own base times)
local PERF_TIMER = { [0] = 1, 1, 2 }      -- the once-a-second timer refresh
HUD.PERF_LEVELS = { [0] = "Full", "Balanced", "Lowest" }

function HUD.PerfLevel()
    local l = HUD.root and tonumber(HUD.root.perfLevel) or 0
    return (l == 1 or l == 2) and l or 0
end
function HUD.PerfTick() return PERF_TICK[HUD.PerfLevel()] end
function HUD.PerfSlow() return PERF_SLOW[HUD.PerfLevel()] end
function HUD.PerfTimerStep()
    if not S.active then return 1 end            -- HUD off: the main timer window keeps its normal speed
    return PERF_TIMER[HUD.PerfLevel()]
end
function HUD.LowSpec() return HUD.PerfLevel() == 2 end          -- Lowest (kept for the Eagle / mouse code)

local lowView = setmetatable({ ring = 0, ring2 = 0, ringYd = 0, ring2Yd = 0 }, {
    __index = function(_, k) return HUD.db and HUD.db[k] end,
})
local balView = setmetatable({}, {
    __index = function(_, k)
        local db = HUD.db
        if not db then return nil end
        if k == "ringSegments" then return math.min(db.ringSegments or PERF_MAX_SEGMENTS, PERF_MAX_SEGMENTS) end
        return db[k]
    end,
})

-- Compact map (profile option, Options tab): drawn at 75% of the size, with no rings, no compass letters and no
-- heading readout. The saved settings are read through this view, so they are not changed.
local COMPACT_SCALE = 0.75
local compactView = setmetatable({ ring = 0, ring2 = 0, ringYd = 0, ring2Yd = 0, dirs = false, heading = false }, {
    __index = function(_, k)
        local db = HUD.db
        if not db then return nil end
        if k == "size" then return math.floor((db.size or HUD.DEFAULTS.size) * COMPACT_SCALE + 0.5) end
        return db[k]
    end,
})

-- The Eagle view is laid over the profile once and then reused: HUD.Cfg() is asked many times a second (overlay,
-- mouse check, player arrow, hover code), and rebuilding ~20 fields on every call was the biggest steady cost of the
-- Eagle map. It is rebuilt when something that feeds it changed (HUD.InvalidateCfg(): HUD.Set, HUD.SetRoot, every
-- HUD apply / refresh, next-size key, profile switch) and, as a safety net, at least once a second (the screen size
-- behind HUD.MaxSize() can change without any of those).
local cfgGen, eagleBuiltGen, eagleBuiltDb, eagleBuiltAt = 0, -1, nil, 0
local EAGLE_VIEW_MAX_AGE = 1
function HUD.InvalidateCfg() cfgGen = cfgGen + 1 end

function HUD.Cfg()
    local db = HUD.db
    if not (S.eagleMode and db) then
        if db and db.compact then return compactView end
        -- one read of the performance level (this function runs several times every frame)
        local level = db and HUD.PerfLevel()
        if level == 2 then return lowView end           -- Lowest (same as HUD.LowSpec)
        if level == 1 then return balView end
        return db
    end
    local v = eagleView
    local now = GetTime()
    if eagleBuiltGen == cfgGen and eagleBuiltDb == db and now - eagleBuiltAt < EAGLE_VIEW_MAX_AGE then return v end
    eagleBuiltGen, eagleBuiltDb, eagleBuiltAt = cfgGen, db, now
    v.size = math.floor(db.eagleSize * HUD.EagleSizeMul() + 0.5)
    v.alpha, v.rotate = db.eagleAlpha, db.eagleRotate
    v.arrow = db.eagleArrow ~= false            -- your arrow marks the body at the map centre while the eagle scouts (own switch, not the HUD arrow setting)
    local edge = math.max(0, math.floor(HUD.EffectiveSize(v) / 2) - 2)
    v.hoverTips = db.eagleHover and true or false   -- (ConfigureMinimapInner)
    v.zoom = (db.eagleAutoZoom and S.eagleAutoZoom) or db.eagleZoom
    v.ring = 0                                      -- no standalone Eagle-edge ring; scale labels still mark the map edge
    v.ringUnit = "px"                               -- the Eagle distance scale uses fixed map positions, in pixels ...
    v.scaleCaps = db.eagleScale and true or false   -- ... and are captioned with the yards they stand for (HUDOverlay.lua)
    v.ring2 = db.eagleScale and math.floor(edge / 2) or 0      -- half-way ring of the distance scale
    v.ringYd, v.ring2Yd = db.ringYd, db.ring2Yd
    -- Full and Balanced use the HUD's rings on the active Eagle map, hiding Eagle-specific rings and scale rings.
    -- Balanced additionally caps ring segments and slows the update loops.
    local perf = HUD.PerfLevel()
    local bal = perf == 1
    local useHudRings = bal or (perf == 0 and S.active)
    v.ringSegments = math.min(db.ringSegments or PERF_MAX_SEGMENTS, bal and PERF_MAX_SEGMENTS or 256)
    if useHudRings then
        local k = HUD.EffectiveSize(v) / HUD.EffectiveSize(db)
        v.ringUnit = db.ringUnit
        v.ring  = math.min(edge, math.floor(db.ring * k + 0.5))
        v.ring2 = math.min(edge, math.floor(db.ring2 * k + 0.5))
        v.ringYd, v.ring2Yd = db.ringYd, db.ring2Yd
        v.scaleCaps = false
    end
    -- A solid ring needs no more pieces than the map has pixels to show: one piece per ~16 px of the edge is
    -- already a smooth circle (the chord is off the true circle by well under a pixel). Fewer pieces means fewer
    -- Line objects laid out and drawn every time the Eagle map comes up. Stripes / dots keep the saved count,
    -- their look depends on it.
    if db.ringStyle == nil or db.ringStyle == "solid" then
        v.ringSegments = math.min(v.ringSegments, math.max(24, math.ceil(math.pi * HUD.EffectiveSize(v) / 16)))
    end
    v.dirs, v.heading, v.routeReadout = false, false, false
    v.priorityReadout = db.eagleNearest and true or false      -- nearest node: the same readout the normal HUD has
    return v
end
function HUD.EagleMapUp() return S.eagleMode end

-- Gx labels and (G) timers on the minimap: hidden (alpha 0, so the pin library's own Show / Hide is not fought)
-- while the Eagle map is up and "eagleHideLabels" is on. Read by Pins.lua / TextTimers.lua when a frame is made or
-- shown; HUD.UpdateEagleLabels() re-applies it to every frame that already exists.
-- ready: true for a node / spot that is READY, false for one that is still waiting, nil when the caller does not know.
-- "Ready nodes only" (eagleReadyOnly) hides the waiting ones and keeps the ready ones on the Eagle map.
function HUD.MiniLabelAlpha(ready)
    local db = HUD.db
    if not db then return 1 end
    if not S.active then return db.hideLabelsIdle and 0 or 1 end      -- normal minimap
    if not S.eagleMode then return 1 end
    if db.eagleReadyOnly then return ready == false and 0 or 1 end
    return db.eagleHideLabels and 0 or 1
end
function HUD.UpdateEagleLabels()
    if GT.RefreshMiniLabelAlpha then pcall(GT.RefreshMiniLabelAlpha) end
    if HUD.HideLayerText then pcall(HUD.HideLayerText, true) end      -- layer text: hidden / restored with the HUD
end

-- Layer text ("Layer 1" from other addons) is hidden while the HUD is up
-- The layer label lives in the global frame MinimapLayerFrame (a child of the Minimap). While the HUD is on and
-- "hideLayer" is set, that frame is made transparent; it is restored after. Its owner only calls Show / Hide on it,
-- so the transparency is not fought.
local layerFrameHidden = false
function HUD.HideLayerText(force)
    local f = _G.MinimapLayerFrame
    if not f then return end
    local active = (S.active and HUD.db and HUD.db.hideLayer) and true or false
    if active then
        if not layerFrameHidden or force then f:SetAlpha(0); layerFrameHidden = true end
    elseif layerFrameHidden then
        f:SetAlpha(1)
        layerFrameHidden = false
    end
end

-- How far the minimap sees right now: the distance from the centre to the edge of the map, in yards. It depends on
-- the zoom level and on being indoors or outdoors (the HUD size does not change it). Newer clients report it
-- directly; older ones use the same size table HereBeDragons uses (diameters in yards, per zoom level).
local MAP_DIAMETER = {
    indoor  = { [0] = 300, 240, 180, 120, 80, 50 },
    outdoor = { [0] = 466 + 2 / 3, 400, 333 + 1 / 3, 266 + 2 / 3, 200, 133 + 1 / 3 },
}
-- Reach (centre to edge, yards) of each zoom level, indoors or outdoors as it is right now. Used to fit the zoom.
function HUD.MapRadiusAt(zoom)
    local t = MAP_DIAMETER[(IsIndoors and IsIndoors()) and "indoor" or "outdoor"]
    return (t[zoom] or t[0]) / 2
end

function HUD.MapRadiusYards()
    if C_Minimap and C_Minimap.GetViewRadius then
        local ok, r = pcall(C_Minimap.GetViewRadius)
        if ok and type(r) == "number" and r > 0 then return r end
    end
    local zoom = Minimap:GetZoom() or 0
    local t = MAP_DIAMETER[(IsIndoors and IsIndoors()) and "indoor" or "outdoor"]
    return (t[zoom] or t[0]) / 2
end


-- shared with the other HUD files (they load after this one)
HUD.Debug, HUD.CopyAny, HUD.MaskPath = Debug, CopyAny, MaskPath
HUD.BLANK_TEXTURE, HUD.STOCK_MASK, HUD.STOCK_ARROW = BLANK_TEXTURE, STOCK_MASK, STOCK_ARROW

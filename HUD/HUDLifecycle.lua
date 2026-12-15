-- HUDLifecycle.lua : Init, OnEvent and OnUpdate (called by Events.lua). Part of the HUD module (see HUD.lua).
local _, GT = ...
local HUD = GT.HUD
local S = HUD.S

---------------------------------------------------------------------------
-- Lifecycle: driven by GatherTimes (Events.lua)
---------------------------------------------------------------------------

local ldbCallbackOwner = {}
local ldbRegistered = false
local function RegisterLDBIconCallback()
    if ldbRegistered then return end
    local ok, ldbi = pcall(LibStub, "LibDBIcon-1.0", true)
    if ok and ldbi and ldbi.RegisterCallback then
        ldbRegistered = pcall(ldbi.RegisterCallback, ldbCallbackOwner, "LibDBIcon_IconCreated", function()
            HUD.InvalidateAddonCache()
            if S.active then HUD.ScheduleRehide() end
        end)
    end
end

-- Called once by GatherTimes on its own ADDON_LOADED, after GT.SanitizeDB().
function HUD.Init()
    HUD.I.InitDB()
end

-- Forwarded by Events.lua: ADDON_LOADED (other addons only), PLAYER_ENTERING_WORLD, PLAYER_LOGOUT,
-- MINIMAP_UPDATE_TRACKING, zone/resting changes, PLAYER_MOUNT_DISPLAY_CHANGED, UNIT_AURA, UNIT_SPELLCAST_* (player).
function HUD.OnEvent(event, arg1, arg2, arg3)
    if event == "ADDON_LOADED" then
        -- another addon loaded: it may have created minimap buttons
        HUD.InvalidateAddonCache()
        if S.active then HUD.ScheduleRehide() end
        return
    end
    if not HUD.db then return end

    if event == "PLAYER_ENTERING_WORLD" then
        local isLogin, isReload = arg1, arg2
        HUD.EagleCastEnd(nil, true)
        HUD.EagleInvalidate()
        HUD.EagleCheck()
        if isLogin or isReload then
            RegisterLDBIconCallback()
        end
        if S.active then
            HUD.I.ApplyHud()                      -- minimap can be reset by the loading screen
            C_Timer.After(2, HUD.I.Enforce)
        end
        HUD.CheckAutoGather()
        if not S.active then C_Timer.After(1, HUD.Tracking.Refresh) end

    elseif event == "MINIMAP_UPDATE_TRACKING" then
        HUD.Tracking.Refresh()
        HUD.CheckAutoGather()

    elseif event == "PLAYER_UPDATE_RESTING" or event == "ZONE_CHANGED"
        or event == "ZONE_CHANGED_INDOORS" or event == "ZONE_CHANGED_NEW_AREA" then
        HUD.CheckAutoGather()

    elseif event == "UNIT_SPELLCAST_CHANNEL_START" or event == "UNIT_SPELLCAST_CHANNEL_STOP"
        or event == "UNIT_SPELLCAST_SUCCEEDED" or event == "UNIT_SPELLCAST_INTERRUPTED" then
        -- The Eagle map module is not loaded (not wanted, or it was just switched on): the stand-in loads it when it
        -- is wanted. A class without a remote view has nothing to switch on a cast, so it stops here.
        if not HUD.EagleLoaded then
            if event ~= "UNIT_SPELLCAST_SUCCEEDED" then HUD.EagleCheck() end
            return
        end
        if not HUD.EagleClass() then return end
        if event == "UNIT_SPELLCAST_SUCCEEDED" then
            if not (arg3 and HUD.EagleCastIsView(arg3)) then return end   -- any other spell: nothing to do
            HUD.EagleCast(arg3)
        elseif event == "UNIT_SPELLCAST_CHANNEL_STOP" then
            HUD.EagleCastEnd(arg3, true)
        elseif event ~= "UNIT_SPELLCAST_CHANNEL_START" then
            HUD.EagleCastEnd(arg3)
        else
            HUD.EagleInvalidate()                       -- drop the per-frame answer
        end
        HUD.EagleCheck()
        HUD.EagleLater(0.1)                             -- channel info can lag the event by a moment (one flag, no timer object)

    elseif event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
        HUD.Overlay.CombatChanged(event == "PLAYER_REGEN_DISABLED")

    elseif event == "PLAYER_MOUNT_DISPLAY_CHANGED" or event == "UNIT_AURA" then
        if event == "UNIT_AURA" then
            -- fires many times a second: the Eagle check is only flagged (HUD.EagleAura), and the HUD's own
            -- visibility only needs a look when something depends on buffs (mounted fade, or the legacy
            -- "switch the HUD off during Eagle Eye" mode on a class that has a remote view)
            local remote = HUD.EagleClass()
            if remote then HUD.EagleAura() end
            local db = HUD.db
            if not (db.mountFade or (remote and not db.eagleMap)) then return end
        end
        if S.active then HUD.UpdateVisibility() end       -- mounts (if the option is on)

    elseif event == "PLAYER_LOGOUT" then
        if S.active and S.orig then
            -- the CVar and zoom outlive the UI session; put them back
            pcall(SetCVar, "rotateMinimap", S.orig.rotate)
            pcall(Minimap.SetZoom, Minimap, S.orig.zoom)
            HUD.root.origRotate = nil
        end
    end
end

-- Called while the HUD is active or its idle tracking button is being dragged. Each part is isolated
-- so one failure is reported once instead of every frame.
-- A part that errors is paused for 5 seconds and then tried again (a transient nil must not disable the compass
-- until /reload). The error is reported once per outage, not on every retry.
local pausedUntil, reported = {}, {}
local hudProfile
local PROFILE_PARTS = {
    "active update", "idle update", "overlay", "tracking", "units",
    "layer", "eagle", "mouse", "watcher", "perf", "skins",
}

local function ProfileClock()
    return debugprofilestop and debugprofilestop() or GetTime() * 1000
end

local function ProfileStart()
    if hudProfile and hudProfile.active then return ProfileClock() end
end

local function ProfileEnd(name, started)
    if not started or not (hudProfile and hudProfile.active) then return end
    local elapsed = ProfileClock() - started
    local stat = hudProfile.stats[name]
    if not stat then stat = { total = 0, calls = 0, max = 0 }; hudProfile.stats[name] = stat end
    stat.total = stat.total + elapsed
    stat.calls = stat.calls + 1
    if elapsed > stat.max then stat.max = elapsed end
end

function HUD.ProfilePerformance(action)
    action = (action or ""):lower()
    if action == "start" then
        hudProfile = {
            active = true,
            startedAt = GetTime(),
            memoryAt = collectgarbage("count"),
            stats = {},
        }
        HUD.Print("HUD profiling started. Leave the HUD on or off, then use /gthud profilehud report.")
        return
    end
    if action == "stop" then
        if not hudProfile then HUD.Print("No HUD profile is available."); return end
        hudProfile.stoppedAt = GetTime()
        hudProfile.memoryAtStop = collectgarbage("count")
        hudProfile.active = false
        HUD.Print("HUD profiling stopped. Use /gthud profilehud report to view results.")
        return
    end
    if action ~= "report" then
        HUD.Print("/gthud profilehud start | report | stop")
        return
    end
    if not hudProfile then HUD.Print("No HUD profile. Use /gthud profilehud start first."); return end

    local elapsed = math.max(0, (hudProfile.stoppedAt or GetTime()) - hudProfile.startedAt)
    local memoryDelta = (hudProfile.memoryAtStop or collectgarbage("count")) - hudProfile.memoryAt
    HUD.Print(string.format("HUD profile: %.1f s, Lua heap %+0.1f KB", elapsed, memoryDelta))
    for _, name in ipairs(PROFILE_PARTS) do
        local stat = hudProfile.stats[name]
        if stat then
            HUD.Print(string.format("  %s: %.2f ms total, %.3f ms avg, %.3f ms max (%d calls)",
                name, stat.total, stat.total / stat.calls, stat.max, stat.calls))
        end
    end
end

local function Guard(name, fn, ...)
    local until_ = pausedUntil[name]
    if until_ and GetTime() < until_ then return end
    local started = ProfileStart()
    local ok, err = pcall(fn, ...)
    ProfileEnd(name, started)
    if ok then
        pausedUntil[name], reported[name] = nil, nil
    else
        pausedUntil[name] = GetTime() + 5
        if not reported[name] then
            reported[name] = true
            GT.ReportError("HUD " .. name, err)
        end
    end
end

-- Low-FPS hint: with the HUD on at "Full", the frame rate is sampled once a second for 30 s. If the average is under
-- PERF_FPS the player gets ONE chat line pointing at the Performance option (never repeated: perfSuggested is saved).
local PERF_FPS, PERF_SAMPLES = 25, 30
local perfAcc, perfSum, perfN = 0, 0, 0
function HUD.PerfWatch(dt)
    local root = HUD.root
    if not (root and root.perfSuggest and not root.perfSuggested and S.active and HUD.PerfLevel() == 0) then
        perfAcc, perfSum, perfN = 0, 0, 0
        return
    end
    perfAcc = perfAcc + (dt or 0)
    if perfAcc < 1 then return end
    perfAcc = 0
    perfSum, perfN = perfSum + (GetFramerate and GetFramerate() or 60), perfN + 1
    if perfN < PERF_SAMPLES then return end
    local avg = perfSum / perfN
    perfSum, perfN = 0, 0
    if avg < PERF_FPS then
        root.perfSuggested = true
        HUD.Print(GT.TRF("Your frame rate is low (%d FPS). Try Performance: Balanced in the HUD options (Perf tab), or /gthud perf balanced.", math.floor(avg + 0.5)))
    end
end

-- Per frame: only what must follow the mouse or the screen every frame (the compass overlay, which has its own
-- rotation timer, and the tracking button while it is being dragged). Everything else runs from one 0.1 s timer
-- and gets the accumulated time, so each of those functions keeps its own interval as before.
local SLOW_STEP = 0.1
local slowAcc = 0
local hoverAcc = 0
local overlayAcc = 0
local unitHoverWanted = false
local chaseAcc, chaseWanted = 0, false

function HUD.OnUpdate(dt)
    if not HUD.db then return end                          -- nothing set up yet: no profiling, no work
    local active = HUD.IsActive()
    local label = active and "active update" or "idle update"
    local updateStarted = ProfileStart()
    if active and HUD.Overlay.IsShown() then
        -- Every frame only while something rotates (compass letters / heading, every 0.03 s). The Eagle map has
        -- neither, so the rest of the overlay (combat colour, ring radius, nearest-node readout, all with their own
        -- slower intervals) is looked at ten times a second with the time that has gone by.
        overlayAcc = overlayAcc + (dt or 0)
        if overlayAcc >= SLOW_STEP or HUD.Overlay.NeedsFrame() then
            local step = overlayAcc
            overlayAcc = 0
            Guard("overlay", HUD.Overlay.OnUpdate, step)
        end
    else
        overlayAcc = 0
    end
    if HUD.Tracking.IsDragging() then Guard("tracking", HUD.Tracking.OnUpdate) end

    local wantUnitHover = active and HUD.db.hudHover and not S.eagleMode
    if wantUnitHover then
        unitHoverWanted = true
        hoverAcc = hoverAcc + (dt or 0)
        if hoverAcc >= 0.03 then
            local step = hoverAcc
            hoverAcc = 0
            Guard("units", HUD.UnitHoverUpdate, step)
        end
    elseif unitHoverWanted then
        unitHoverWanted = false
        local step = math.max(0.03, hoverAcc)
        hoverAcc = 0
        Guard("units", HUD.UnitHoverUpdate, step)
    else
        hoverAcc = 0
    end

    -- enemies targeting you, with their distance (HUDChase.lua): five times a second while the HUD is on
    if active and HUD.db.chaseReadout and HUD.ChaseUpdate then
        chaseWanted = true
        chaseAcc = chaseAcc + (dt or 0)
        if chaseAcc >= 0.2 then
            local step = chaseAcc
            chaseAcc = 0
            Guard("chase", HUD.ChaseUpdate, step)
        end
    elseif chaseWanted then
        chaseWanted, chaseAcc = false, 0
        if HUD.ChaseHide then HUD.ChaseHide() end
    end

    slowAcc = slowAcc + (dt or 0)
    if slowAcc >= SLOW_STEP then
        local step = slowAcc
        slowAcc = 0
        Guard("layer", HUD.HideLayerText)                   -- hides/restores the layer label with the HUD
        if HUD.EagleLoaded then Guard("eagle", HUD.EagleTick, step) end
        Guard("mouse", HUD.MouseTick, step)
        Guard("watcher", HUD.WatcherTick, step)
        Guard("perf", HUD.PerfWatch, step)
        Guard("skins", HUD.SkinSweep, step)
    end
    ProfileEnd(label, updateStarted)
end

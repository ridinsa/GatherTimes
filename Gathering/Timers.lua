-- Timers.lua
local _, GT = ...
local READY_LINGER = GT.READY_LINGER
local UI = GT.UI
local nodes = GT.nodes
local order = GT.order

GT.UpdateList = function() end
local errorShown = {}
GT.groupTimersDirty = true

-- A timer whose update raises an error is QUARANTINED: it is left alone for a while (its map label is removed,
-- its saved data is kept) instead of failing again every second.  It is tried again after QUARANTINE_FIRST
-- seconds, then after twice as long each time it fails again, up to QUARANTINE_MAX.  The first success lifts
-- the quarantine.  Runtime only (weak keys, never saved): a /reload gives every timer a fresh start.
local QUARANTINE_FIRST, QUARANTINE_MAX = 30, 300
local quarantine = setmetatable({}, { __mode = "k" })     -- node -> { fails = n, retryAt = server time }

local timerProfile
local function ProfileClock()
    return debugprofilestop and debugprofilestop() or GetTime() * 1000
end

local function ProfileBegin()
    if timerProfile and timerProfile.active then return ProfileClock() end
end

local function ProfileEnd(name, started)
    if not started or not (timerProfile and timerProfile.active) then return end
    local elapsed = ProfileClock() - started
    local stat = timerProfile.stats[name]
    if not stat then stat = { total = 0, calls = 0, max = 0 }; timerProfile.stats[name] = stat end
    stat.total = stat.total + elapsed
    stat.calls = stat.calls + 1
    if elapsed > stat.max then stat.max = elapsed end
end

local PROFILE_PHASES = {
    "total", "timer nodes", "empty-node detection", "proximity check", "group normalization",
    "route suggestion", "spawn pins", "list window",
}

function GT.ProfileTimerLoop(action)
    action = (action or ""):lower()
    if action == "start" then
        timerProfile = {
            startedAt = GetTime(),
            memoryAt = collectgarbage("count"),
            stats = {},
            nodes = 0,
            quarantined = 0,
            active = true,
        }
        GT.cprint(GT.TR("Timer-loop profiling started. Leave the addon idle, then use /gt profile report."))
        return
    end
    if action == "stop" then
        if not timerProfile then GT.cprint(GT.TR("Timer-loop profiling is not active.")); return end
        timerProfile.stoppedAt = GetTime()
        timerProfile.memoryAtStop = collectgarbage("count")
        timerProfile.active = false
        GT.cprint(GT.TR("Timer-loop profiling stopped. Use /gt profile report to view the captured results."))
        return
    end
    if action ~= "report" then
        GT.cprint("/gt profile start | report | stop")
        return
    end
    if not timerProfile then GT.cprint(GT.TR("No timer-loop profile. Use /gt profile start first.")); return end

    local p = timerProfile
    local elapsed = math.max(0, (p.stoppedAt or GetTime()) - p.startedAt)
    local memoryDelta = (p.memoryAtStop or collectgarbage("count")) - p.memoryAt
    GT.cprint(string.format("Timer-loop profile: %.1f s, %d node visits (%d quarantined skips), Lua heap %+0.1f KB",
        elapsed, p.nodes, p.quarantined, memoryDelta))
    for _, name in ipairs(PROFILE_PHASES) do
        local stat = p.stats[name]
        if stat then
            GT.cprint(string.format("  %s: %.2f ms total, %.3f ms avg, %.3f ms max (%d calls)",
                name, stat.total, stat.total / stat.calls, stat.max, stat.calls))
        end
    end
end

function GT.QuarantinedTimers()
    local n = 0
    for _ in pairs(quarantine) do n = n + 1 end
    return n
end

function GT.QuarantinedTimerDetails()
    local now = GetServerTime()
    local out = {}
    for node, q in pairs(quarantine) do
        if type(node) == "table" then
            out[#out + 1] = string.format("sid=%s failures=%d retry=%ds",
                tostring(node.sid or "?"),
                q.fails or 0,
                math.max(0, (q.retryAt or now) - now))
        end
    end
    table.sort(out)
    return out
end

-- Central timer state transition. Loot, "taken", estimated-empty and zone-clear logic must all use this
-- shape so a timer cannot silently gain conflicting flags or stale alert state.
function GT.UpsertTimer(key, sp, opts)
    opts = opts or {}
    if type(key) ~= "string" or type(sp) ~= "table" or type(GatherTimesDB[key]) ~= "table" then
        return nil
    end
    if not GT.IsFiniteNumber(sp.mapID) or not GT.IsFiniteNumber(sp.x) or not GT.IsFiniteNumber(sp.y) then
        return nil
    end
    local now = GT.IsFiniteNumber(opts.time) and opts.time or GetServerTime()
    local list = GatherTimesDB[key]
    local node
    local duplicates = {}
    for i = 1, #list do
        local n = list[i]
        if type(n) == "table" then
            local sameSid = sp.sid ~= nil and n.sid == sp.sid
            local sameSpot = GT.IsFiniteNumber(n.mapID) and GT.IsFiniteNumber(n.x)
                and GT.IsFiniteNumber(n.y) and n.mapID == sp.mapID
                and math.sqrt((n.x - sp.x)^2 + (n.y - sp.y)^2) < GT.MERGE_DIST
            if sameSid or sameSpot then
                if not node then
                    node = n
                else
                    duplicates[#duplicates + 1] = i
                end
            end
        end
    end
    if node then
        quarantine[node] = nil
        node.mapID, node.x, node.y, node.sid = sp.mapID, sp.x, sp.y, sp.sid
        node.time = now
        node.realm = GT.RealmName()
        if GT.InvalidateRoute then GT.InvalidateRoute("timer update") end
        for i = #duplicates, 1, -1 do
            local idx = duplicates[i]
            local old = list[idx]
            if old then
                quarantine[old] = nil
                if GT.RemoveTextTimer then pcall(GT.RemoveTextTimer, old) end
            end
            table.remove(list, idx)
        end
    else
        node = { mapID = sp.mapID, x = sp.x, y = sp.y, sid = sp.sid,
            time = now, realm = GT.RealmName() }
        list[#list + 1] = node
    end
    node.qty = opts.qty
    node.est = opts.est == true or nil
    node.taken = opts.taken == true or nil
    GT.groupTimersDirty = true
    if GT.InvalidateSpawnPins then GT.InvalidateSpawnPins() end
    if opts.resetAlerts ~= false then
        node._hasAlerted, node._soundDone = nil, nil
        node._leaveAlerted = nil
    end
    if GT.RemoveTextTimer then pcall(GT.RemoveTextTimer, node) end
    node._left, node._dist, node._peers, node._primary = nil, nil, nil, nil
    return node
end

-- one line of timer text ("Peacebloom 9:55")  -- file level on purpose: a closure created inside
-- ProcessNode would be new garbage for every node, every second
local function TimerLine(nodeDef, n, now)
    local l = nodeDef.timer - (now - n.time)
    if l <= 0 then return string.format("%s |cff00ff00READY|r", nodeDef.prefix) end
    return string.format("%s %s%d:%02d%s", nodeDef.prefix, n.est and "~" or "",
        math.floor(l / 60), math.floor(l % 60), n.taken and (" |cffff9933" .. GT.TR("taken") .. "|r") or "")
end

local function ProcessNode(nodeKey, nodeDef, list, i, now, curMap, c)
    local node = list[i]
    local left = nodeDef.timer - (now - node.time)
    node._left = left
    if left <= -(c.readyLinger or READY_LINGER) then
        GT.RemoveTextTimer(node)
        table.remove(list, i)
        GT.groupTimersDirty = true
        if GT.InvalidateSpawnPins then GT.InvalidateSpawnPins() end
        return
    end
    if not GT.IsEnabled(nodeKey) then
        GT.RemoveTextTimer(node)
        return
    end
    node._dist = GT.GetDistance(node)
    if c.leaveAlert and left > 0 and not node._leaveAlerted and (UI.lastLeave or 0) + 20 < now then
        local cx, cy = node.x, node.y
        local sp = c.groupMode and GT.SpawnOfNode(nodeKey, node)
        if sp then
            local res = GT.ComputeGroups(nodeKey, sp.mapID)
            local g = res.of[sp] and res.groups[res.of[sp]]
            if g then cx, cy = GT.GroupCentroid(g) end
        end
        local d = GT.GetDistanceXY(node.mapID, cx, cy)
        if d and d > 40 and d <= c.routeRange and left <= d / c.speed + c.leaveEarly then
            node._leaveAlerted = true
            if GT.CooldownOK("leave", nodeKey, node, 240) then     -- once per group
            UI.lastLeave = now
            -- the "leave now" ping only plays for node types that have a sound set (not "None")
            local snd = GT.SoundEntry(c.sounds[nodeKey] or 1)
            if snd and snd.id ~= 0 and not node.est and GT.AfterLoginOK() and d <= c.chimeRange then pcall(PlaySound, 3175, "Master") end
            if c.screenAlert then
                local col = GT.Col(nodeKey)
                local gl = GT.GroupLabelForNode(nodeKey, node)
                GT.ShowScreenAlert(GT.TRF("Leave now: %s%s ready in %d:%02d",
                    nodeDef.label, gl and (" " .. gl) or "",
                    math.floor(left / 60), math.floor(left % 60)),
                    col[1], col[2], col[3], GT.NodeIcon(nodeKey), GT.TRF("%d yd", math.floor(d)))
            end
            end
        end
    end
    -- labels follow the main dropdown (picked item / all checked); alerts above do not
    local visible = GT.IsShown(nodeKey) and ((not c.zoneOnly) or node.mapID == curMap)
    if left <= 0 then
        if node.time + nodeDef.timer <= (GT.loginServerTime or 0) then
            node._hasAlerted, node._soundDone = true, true   -- ran out before login: still shown as READY, but no alert / sound
        elseif c.alertItems[nodeKey] ~= false and not node._hasAlerted and not node._soundDone
            and (c.soundOutOfRange or GT.CanReadyAlert(nodeKey, node)) then
            -- the sound: every node once when its timer reaches 0, even when you are out of the alert range
            node._soundDone = true
            GT.FireReadySound(nodeKey, node)
        end
        -- the on-screen alert keeps the alert range: it waits until you are in range
        if not node._hasAlerted and c.alertItems[nodeKey] ~= false and GT.CanReadyAlert(nodeKey, node) then
            node._hasAlerted = true
            GT.FireReadyAlert(nodeKey, nodeDef, node)
        end
    else
        node._hasAlerted, node._soundDone = nil, nil
    end
    local showLabel = not c.groupMode or node._primary ~= false      -- a group-mode sibling has no label of its own
    if visible and showLabel then
        if not node._miniFrame then GT.CreateTextTimer(node, nodeKey) end
        local txt = TimerLine(nodeDef, node, now)
        if c.groupMode and node._peers then
            for _, peer in ipairs(node._peers) do txt = txt .. "\n" .. TimerLine(nodeDef, peer, now) end
        end
        local gl = GT.GroupLabelForNode(nodeKey, node)
        if gl then txt = gl .. "\n" .. txt end
        -- only touch a label when its text really changed; the world-map label only while the map is open
        if node._miniFrame and node._txtMini ~= txt then
            node._miniFrame.label:SetText(txt); node._txtMini = txt
        end
        -- Eagle map "ready nodes only": the label appears the moment its timer runs out (and is hidden again when it restarts)
        local mf, hud = node._miniFrame, GT.HUD
        if mf and hud and hud.MiniLabelAlpha then
            local a = hud.MiniLabelAlpha(left <= 0)
            if mf._a ~= a then mf:SetAlpha(a); mf._a = a end
        end
        -- a timer that has run out is a ready node: its donut shows on the HUD (HUDPins.lua)
        if mf and hud and hud.NodeDotSet then hud.NodeDotSet(mf, left <= 0, node, nodeKey) end
        if node._worldFrame and node._txtWorld ~= txt and WorldMapFrame and WorldMapFrame:IsShown() then
            node._worldFrame.label:SetText(txt); node._txtWorld = txt
        end
    else
        GT.RemoveTextTimer(node)
    end
end

function GT.RefreshTimers()
    local totalStart = ProfileBegin()
    local now = GetServerTime()
    local curMap = C_Map.GetBestMapForUnit("player")
    local c = GT.cfg()
    local nodesStart = ProfileBegin()
    for _, nodeKey in ipairs(order) do
        local nodeDef = nodes[nodeKey]
        local list = GatherTimesDB[nodeKey]
        for i = #list, 1, -1 do
            local node = list[i]
            local q = node ~= nil and quarantine[node]
            if timerProfile and timerProfile.active then
                if q and now < q.retryAt then
                    timerProfile.quarantined = timerProfile.quarantined + 1
                else
                    timerProfile.nodes = timerProfile.nodes + 1
                end
            end
            if not q or now >= q.retryAt then
                local ok, err = pcall(ProcessNode, nodeKey, nodeDef, list, i, now, curMap, c)
                if ok then
                    if q then quarantine[node] = nil end             -- it works again
                else
                    -- set this timer aside but keep its data: one bad entry must not wipe the saved timers,
                    -- and it must not fail again every second until the cause is fixed
                    if node ~= nil then
                        local fails = (q and q.fails or 0) + 1
                        quarantine[node] = { fails = fails,
                            retryAt = now + math.min(QUARANTINE_MAX, QUARANTINE_FIRST * 2 ^ (fails - 1)) }
                    end
                    pcall(GT.RemoveTextTimer, node)
                    if not errorShown[nodeKey] then
                        errorShown[nodeKey] = true
                        GT.ReportError("node " .. nodeKey .. " (timer set aside, retried later)", err)
                    end
                end
            end
        end
    end
    ProfileEnd("timer nodes", nodesStart)
    local dwellStart = ProfileBegin()
    local dok, derr = pcall(GT.CheckDwell)
    if not dok and not errorShown._dwell then
        errorShown._dwell = true
        GT.ReportError("empty-node detection", derr)
    end
    ProfileEnd("empty-node detection", dwellStart)
    local proximityStart = ProfileBegin()
    local cok, cerr = pcall(GT.CheckProximity)
    if not cok and not errorShown._chime then
        errorShown._chime = true
        GT.ReportError("proximity sound", cerr)
    end
    ProfileEnd("proximity check", proximityStart)
    GT.routeTick = GT.routeTick + 1
    if GT.cfg().groupMode and GT.groupTimersDirty then
        local normalizeStart = ProfileBegin()
        pcall(GT.NormalizeGroupTimers)
        ProfileEnd("group normalization", normalizeStart)
    end
    if GT.routeTick % 2 == 0 then
        local routeStart = ProfileBegin()
        local rok, rerr = pcall(GT.ComputeNext)
        if not rok and not errorShown._route then
            errorShown._route = true
            GT.ReportError("route suggestion", rerr)
        end
        ProfileEnd("route suggestion", routeStart)
    end
    if GT.SyncSpawnPinsIfDirty then
        local pinsStart = ProfileBegin()
        local pok, perr = pcall(GT.SyncSpawnPinsIfDirty, GT.routeTick % 3 == 0)
        if not pok and not errorShown._pins then
            errorShown._pins = true
            GT.ReportError("spawn dots", perr)
        end
        ProfileEnd("spawn pins", pinsStart)
    end
    local listStart = ProfileBegin()
    local ok, err = pcall(GT.UpdateList)
    if not ok and not errorShown._list then
        errorShown._list = true
        GT.ReportError("list window", err)
    end
    ProfileEnd("list window", listStart)
    ProfileEnd("total", totalStart)
end

-- ============================================================
-- CLEAR ON ZONE CHANGE  (Timing panel: "Clear timers and alerts when I change zone", off by default)
-- ============================================================
-- Removes every running / ready timer (and its map label) and the alert state, so no ready sound or alert can
-- fire for them afterwards.  Learned respawn data and the spawn spots are not touched.
function GT.ClearAllTimers()
    local n = 0
    for _, key in ipairs(order) do
        local list = GatherTimesDB[key]
        for i = #list, 1, -1 do
            pcall(GT.RemoveTextTimer, list[i])
            table.remove(list, i)
            n = n + 1
        end
    end
    for k in pairs(quarantine) do quarantine[k] = nil end
    GT.groupTimersDirty = false
    if GT.ClearAlerts then pcall(GT.ClearAlerts) end
    if GT.InvalidateRoute then GT.InvalidateRoute("timers cleared") end
    pcall(GT.SyncSpawnPins)
    return n
end

-- Called from Events.lua: ZONE_CHANGED_NEW_AREA (the zone changed), PLAYER_UPDATE_RESTING (a town, city or inn is
-- entered) and PLAYER_ENTERING_WORLD (only remembers where you are, so login and loading screens clear nothing).
local lastZoneMap, lastResting
local settleUntil = 0          -- resting / zone data is still settling after a login or loading screen: no clearing until then
local function ZoneCheck(event, isLogin, isReload)
    local map = C_Map.GetBestMapForUnit("player")
    local resting = IsResting and IsResting() and true or false
    local changed = false
    if event == "ZONE_CHANGED_NEW_AREA" then
        changed = lastZoneMap ~= nil and map ~= nil and map ~= lastZoneMap
    elseif event == "PLAYER_ENTERING_WORLD" then
        -- a loading screen (boat, zeppelin, portal, instance) is a zone change too; login and /reload only remember
        changed = not isLogin and not isReload and lastZoneMap ~= nil and map ~= nil and map ~= lastZoneMap
    elseif event == "PLAYER_UPDATE_RESTING" then
        changed = resting and lastResting == false and GetTime() >= settleUntil
    end
    if event == "PLAYER_ENTERING_WORLD" then settleUntil = GetTime() + 6 end   -- logging in inside a town is not "entering" it
    if map then lastZoneMap = map end
    lastResting = resting
    if changed and GT.ResetLootContext then GT.ResetLootContext() end
    if changed and GT.CharGet("clearOnZone", false) then
        local n = GT.ClearAllTimers()
        if n > 0 then GT.cprint(GT.TRF("Zone changed: %d timer(s) and the alerts were cleared.", n)) end
    end
end
function GT.CheckZoneClear(event, isLogin, isReload)
    ZoneCheck(event, isLogin, isReload)
    if event == "ZONE_CHANGED_NEW_AREA" or event == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(1, function() pcall(ZoneCheck, "ZONE_CHANGED_NEW_AREA") end)   -- the map id can lag the event
    end
end

-- ============================================================
-- STATS + HEALTH
-- ============================================================

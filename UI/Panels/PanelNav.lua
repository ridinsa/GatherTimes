-- PanelNav.lua : the "Nav" panel  (sub-tabs: Route / Markers / Arrow)
local _, GT = ...
GT.panelBuilders = GT.panelBuilders or {}
-- NOTE: GT.UI is created by Util.lua, which loads AFTER this file, so it is read lazily (GT.UI.x)

local function Note(parent, y, text)
    local fs = GT.Font(parent, nil, "OVERLAY", "GameFontDisableSmall")
    fs:SetPoint("TOPLEFT", 2, y)
    fs:SetWidth(284)
    fs:SetJustifyH("LEFT")
    fs:SetText(GT.TR(text))
    return fs
end

local function AddTip(frame, title, description, anchor)
    if frame.EnableMouse then frame:EnableMouse(true) end
    frame:HookScript("OnEnter", function(self)
        GT.Tip:SetOwner(self, anchor or "ANCHOR_RIGHT")
        GT.Tip:AddLine(GT.TR(title))
        GT.Tip:AddLine(GT.TR(description), 0.85, 0.85, 0.85, true)
        GT.Tip:Show()
    end)
    frame:HookScript("OnLeave", function() GT.Tip:Hide() end)
end

-- nearest enabled spawn in range -> TomTom waypoint (without TomTom: only the route target, shown on the Timers panel)
local function WaypointToNearest()
    local curMap = C_Map.GetBestMapForUnit("player")
    local c = GT.cfg()
    local best, bestD, bestKey
    for _, key in ipairs(GT.order) do
        if GT.IsEnabled(key) then
            for _, sp in ipairs(GT.spawns[key]) do
                if sp.mapID == curMap
                    and (not c.routeConfirmedOnly or GT.SpawnConfidence(sp) == "confirmed") then
                    local d = GT.GetDistance(sp)
                    if d and d <= c.routeRange and (not bestD or d < bestD) then
                        best, bestD, bestKey = sp, d, key
                    end
                end
            end
        end
    end
    if not best then GT.cprint(GT.TR("No node in range.")); return end

    local label = GT.nodes[bestKey].label
    if GT.UI.TomTomAvailable() then
        if GT.navWp and TomTom.RemoveWaypoint then pcall(TomTom.RemoveWaypoint, TomTom, GT.navWp) end
        if GT.listWp and TomTom.RemoveWaypoint then pcall(TomTom.RemoveWaypoint, TomTom, GT.listWp) end
        GT.listWp = nil                              -- the last click wins: one GatherTimes click waypoint at a time
        local ok, uid = pcall(TomTom.AddWaypoint, TomTom, best.mapID, best.x, best.y,
            { title = label, persistent = false, minimap = true, world = true,
              crazy = true, from = "GatherTimes" })
        GT.navWp = ok and uid or nil
        GT.cprint(GT.TRF("TomTom waypoint set to %s (%d yd)", label, math.floor(bestD)))
    else
        -- no TomTom: the target still shows on the Timers panel ("Next:"), but no waypoint can be drawn
        GT.routeTarget = { ref = best, kind = "spawn", mapID = best.mapID, x = best.x, y = best.y, dist = bestD }
        GT.cprint(GT.TR("TomTom is not installed, or the TomTom option is off."))
    end
end

-- the three tabs share the 288 px content width of the panel: 3 x 94 px + 2 gaps of 3 px
local TAB_W, TAB_GAP = 94, 3

GT.panelBuilders.Nav = function(panel, content)
    local cfg = GT.cfg
    local subs, tabs, active = {}, {}, "route"

    local function ShowSub(id)
        active = id
        for sid, f in pairs(subs) do f:SetShown(sid == id) end
        for sid, b in pairs(tabs) do GT:SetButtonActive(b, sid == id) end
    end

    local function AddSub(id, text, index, description)
        local b = GT:CreateFlatButton(content, text, TAB_W, 20)
        b:SetPoint("TOPLEFT", (index - 1) * (TAB_W + TAB_GAP), 0)
        b:SetScript("OnClick", function() ShowSub(id) end)
        AddTip(b, text, description, "ANCHOR_TOP")
        tabs[id] = b
        local f = CreateFrame("Frame", nil, content)
        f:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -30)
        f:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", 0, 0)
        f:Hide()
        subs[id] = f
        return f
    end
    local route   = AddSub("route",   "Route",   1, "Plan and manage an optimized gathering route.")
    local markers = AddSub("markers", "Markers", 2, "Control spawn pins and group labels on the map and minimap.")
    local arrow   = AddSub("arrow",   "Arrow",   3, "Configure the direction arrow and TomTom waypoint options.")

    local function Check(parent, y, text, get, set, description)
        local cb = GT:CreateCheckLabel(parent, text, get, set)
        cb:SetPoint("TOPLEFT", 2, y)
        AddTip(cb, text, description)
        return cb
    end
    local function Slider(parent, y, label, lo, hi, step, key, description, after)
        local s = GT:CreateSlider(parent, 288, label, lo, hi, step,
            function() return cfg()[key] end,
            function(v) cfg()[key] = v; if after then after() end end)
        s:SetPoint("TOPLEFT", 0, y)
        AddTip(s.slider, label:gsub(": %%s.*$", ""), description)
        GT.uiRefresh[#GT.uiRefresh + 1] = function() s:Refresh() end
        return s
    end
    local function Button(parent, text, w, x, y, fn, description)
        local b = GT:CreateFlatButton(parent, text, w, 20)
        b:SetPoint("TOPLEFT", x, y)
        b:SetScript("OnClick", fn)
        AddTip(b, text, description, "ANCHOR_TOP")
        return b
    end

    ---------------------------------------------------------------- Route
    Check(route, -4, "Only include ready nodes",
        function() return cfg().routeOnlyReady end, function(v) cfg().routeOnlyReady = v end,
        "Include only nodes that are ready now; turn this off to include nodes ready by arrival.")
    Check(route, -26, "Use confirmed locations only",
        function() return cfg().routeConfirmedOnly end, function(v)
            cfg().routeConfirmedOnly = v
            if GT.InvalidateRoute then GT.InvalidateRoute("route-confidence") end
        end,
        "Route only to locations with at least six observed gathers. Imported, unvisited locations are unverified.")
    Check(route, -48, "Draw route on map",
        function() return cfg().routeDrawMap end, function(v) cfg().routeDrawMap = v end,
        "Draw the planned route on the world map.")
    local routeItems = { GT.TR("All enabled resources") }
    for _, key in ipairs(GT.order) do routeItems[#routeItems + 1] = GT.TR(GT.nodes[key].label) end
    local routeItem = GT:CreateDropdown(route, 288, 18, routeItems, function(index)
        cfg().routeItem = index == 1 and "all" or GT.order[index - 1]
    end, 8)
    routeItem:SetPoint("TOPLEFT", 0, -70)
    AddTip(routeItem, "Route resources", "Choose one enabled resource type to route, or include all enabled resources.")
    local function RefreshRouteItem()
        local selected = 1
        for i, key in ipairs(GT.order) do
            if cfg().routeItem == key then selected = i + 1; break end
        end
        routeItem:SetSelected(selected)
    end
    RefreshRouteItem()
    GT.uiRefresh[#GT.uiRefresh + 1] = RefreshRouteItem
    Check(route, -94, "Prioritize low-inventory resources",
        function() return cfg().routeLowStock end, function(v) cfg().routeLowStock = v end,
        "Favor resources you have less of in your bags when choosing route stops.")
    Slider(route, -116, "Stock target: %s", 1, 200, 1, "routeStockTarget",
        "The inventory amount used as the target when prioritizing low-stock resources.")
    Slider(route, -150, "Max route nodes: %s", 10, 100, 5, "routeMaxNodes",
        "Limit how many candidate stops the route can include.")
    Slider(route, -184, "Time window: %s sec", 60, 1800, 60, "routeTimeWindow",
        "When ready-only is off, include timers expected to become ready within this window.")
    Button(route, "Build route", 92, 0, -218, function() GT.UI.RouteOptimizer:Plan() end,
        "Calculate an optimized route from the current settings and active node data.")
    Button(route, "Next step", 92, 96, -218, function() GT.UI.RouteOptimizer:Next() end,
        "Advance the active route to its next node.")
    Button(route, "Clear route", 92, 192, -218, function() GT.UI.RouteOptimizer:Clear() end,
        "Stop following the route and remove its map line and waypoint.")
    local status = GT.Font(route, nil, "OVERLAY", "GameFontNormalSmall")
    status:SetPoint("TOPLEFT", 2, -244)
    Note(route, -270, "Pick one resource or all enabled. Builds a route through active timers. Auto-arrow needs TomTom.")

    --------------------------------------------------------------- Markers
    Check(markers, -4,  "Show spawn pins on map and minimap", function() return cfg().showSpawns end,
        function(v) cfg().showSpawns = v; pcall(GT.SyncSpawnPins) end,
        "Show remembered herb and ore locations on the world map and minimap.")
    Check(markers, -26, "Show group labels (G1, G2...)", function() return cfg().showGroups end,
        function(v) cfg().showGroups = v; pcall(GT.SyncSpawnPins); GT.RefreshTimers() end,
        "Show each spawn group's label on map pins and in the Timers list.")
    Check(markers, -48, "Dots for other items", function() return cfg().otherDots ~= false end,
        function(v) cfg().otherDots = v; pcall(GT.SyncSpawnPins) end,
        "Show small unlabeled dots for other remembered resources on the map.")
    Check(markers, -70, "Smart nearby clusters",
        function() return cfg().smartClusters ~= false end,
        function(v) cfg().smartClusters = v; pcall(GT.SyncSpawnPins) end,
        "Merge nearby spots of the same resource into one map pin and show the cluster size.")
    Check(markers, -92, "Hide spots gathered this session",
        function() return cfg().hideGatheredSpots end,
        function(v) cfg().hideGatheredSpots = v; pcall(GT.SyncSpawnPins) end,
        "Hide spawn pins for locations you have gathered from during this session.")
    Check(markers, -114, "Right-click a spot: group menu",
        function() return cfg().menuMap end,
        function(v)
            cfg().menuMap = v
            if GT.RefreshMenuMouse then GT.RefreshMenuMouse() end
        end,
        "Show the GatherTimes spot actions menu when you right-click a map or minimap spot.")
    Check(markers, -136, "Show item icons on pins",
        function() return cfg().pinItemIcons ~= false end,
        function(v)
            cfg().pinItemIcons = v
            pcall(GT.SyncSpawnPins)
        end,
        "Show each item's icon in its map pin label.")
    Check(markers, -158, "Show soft-target alerts",
        function() return cfg().softTargetNotice end,
        function(v)
            cfg().softTargetNotice = v
            if GT.RefreshSoftTargetNotice then GT.RefreshSoftTargetNotice() end
        end,
        "Show an on-screen item notification when a herb or ore becomes the soft-interact target.")
    Check(markers, -180, "Pulse soft-target alerts",
        function() return cfg().softTargetPulse ~= false end,
        function(v) cfg().softTargetPulse = v end,
        "Animate the soft-target alert's border and halo. Turn this off for a steady outline.")
    Button(markers, "Refresh pins", 120, 0, -206, function()
        pcall(GT.SyncSpawnPins)
        GT.cprint(GT.TR("Map / minimap pins refreshed."))
    end, "Redraw the GatherTimes spawn pins on the map and minimap.")
    -- where a spot is recorded while you gather (moved here from General: it changes the spot's map position)
    local offsetSlider = GT:CreateSlider(markers, 288, "Node offset while gathering: %s", 0, 8, 1,
        function() return cfg().nodeOffsetYd end, function(v) cfg().nodeOffsetYd = v end,
        function(v) return v == 0 and GT.TR("off") or GT.TRF("%d yd", v) end)
    offsetSlider:SetPoint("TOPLEFT", 0, -234)
    GT.uiRefresh[#GT.uiRefresh + 1] = function() offsetSlider:Refresh() end
    AddTip(offsetSlider.slider, "Node offset while gathering",
        "Adjust the recorded node position by this distance while gathering. Zero disables the offset.")
    Note(markers, -278, "Pins mark remembered spots. The G number matches the Timers list.")
    Check(markers, -302, "Move soft-target indicator",
        function() return GT.IsSoftIndicatorUnlocked and GT.IsSoftIndicatorUnlocked() end,
        function(v) if GT.SetSoftIndicatorUnlocked then GT.SetSoftIndicatorUnlocked(v) end end,
        "Unlock the centre-screen soft-target notice to drag it and resize it with the mouse wheel. Lock it again when placed.")
    Button(markers, "Reset position", 120, 0, -326, function()
        if GT.ResetSoftIndicatorPosition then GT.ResetSoftIndicatorPosition() end
    end, "Put the soft-target notice back in the centre of the screen at normal size.")

    ----------------------------------------------------------------- Arrow
    Check(arrow, -4,  "Use TomTom integration", function() return cfg().tomtom end,
        function(v) cfg().tomtom = v; if not v then GT.ClearWaypoints() end end,   -- all waypoints + auto-nearest (refreshes the checkbox)
        "Use TomTom for navigation waypoints. Turning this off clears GatherTimes waypoints.")
    Check(arrow, -26, "Auto-advance arrow to next route node", function() return cfg().routeAutoArrow end,
        function(v) cfg().routeAutoArrow = v end,
        "Automatically point to the next route stop when you reach the current one.")
    Check(arrow, -48, "Auto-set waypoint to nearest node", function() return cfg().tomTomAutoNearest end,
        function(v)
            cfg().tomTomAutoNearest = v
            if v then
                C_Timer.After(1, function()
                    if cfg().tomTomAutoNearest then GT.UI.UpdateTomTomNearest() end
                end)
            else
                GT.UI.StopTomTomAutoNearest()
            end
        end,
        "Keep a TomTom waypoint set to the nearest enabled node within the distance threshold.")
    Slider(arrow, -76, "Arrow distance threshold: %s yd", 10, 500, 10, "routeRange",
        "Maximum distance used when selecting nearby nodes for route and waypoint targets.")
    Button(arrow, "Clear waypoint", 138, 0, -118, function()
        GT.ClearWaypoints()
        GT.cprint(GT.TR("Waypoint cleared."))
    end, "Remove GatherTimes waypoints from TomTom.")
    Button(arrow, "Waypoint to nearest", 138, 150, -118, WaypointToNearest,
        "Set a TomTom waypoint or direction arrow to the nearest enabled node within range.")
    Note(arrow, -148, "Needs TomTom. Points to the nearest enabled node in range and follows the active route.")

    ------------------------------------------------------------- show/update
    panel:SetScript("OnShow", function() ShowSub(active) end)
    local t = 0
    panel:SetScript("OnUpdate", function(_, elapsed)
        t = t + elapsed
        if t >= 1 then
            t = 0
            if active == "route" then                       -- only while the Route tab is open
                GT.SetTextIfChanged(status, GT.TR("Route:") .. " " .. GT.UI.RouteOptimizer:GetStatus())
            end
        end
    end)
    GT.SetTextIfChanged(status, GT.TR("Route:") .. " " .. GT.UI.RouteOptimizer:GetStatus())
    ShowSub("route")
end

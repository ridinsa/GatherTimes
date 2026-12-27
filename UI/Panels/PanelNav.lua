-- PanelNav.lua : the "Nav" panel  (sub-tabs: Route / Markers / Arrow / Skill)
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

-- Four tabs share the 288 px content width of the panel.
local TAB_W, TAB_GAP = 69, 3

GT.panelBuilders.Nav = function(panel, content)
    local cfg = GT.cfg
    local subs, tabs, active = {}, {}, "route"
    local RefreshSkillPane

    local function ShowSub(id)
        active = id
        for sid, f in pairs(subs) do f:SetShown(sid == id) end
        for sid, b in pairs(tabs) do GT:SetButtonActive(b, sid == id) end
        if id == "skill" and RefreshSkillPane then RefreshSkillPane() end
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
    local skill   = AddSub("skill",   "Skill",   4, "Track Herbalism or Mining skill, find known zones, and browse the herb / ore guide.")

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
        function() return cfg().routeDrawMap end, function(v) cfg().routeDrawMap = v; GT.RouteLine.Hide() end,
        "Draw the route line on the world map and minimap.")
    Check(route, -70, "Auto line for the picked resource",
        function() return cfg().routeAutoLine end, function(v) cfg().routeAutoLine = v; GT.RouteLine.Hide() end,
        "When Build route is clicked, draw a loop through known spots. When off, Build route uses active timers.")
    local routeItems, routeItemKeys = {}, {}
    local routeItem
    local lastRouteMapID, lastRouteSpawnRevision
    local function RefreshRouteItem()
        local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
        routeItemKeys = GT.RouteLine.KeysOnMap(mapID)
        routeItems = { { text = GT.TR("All enabled resources"), checkable = false } }
        local selection, count, onlyKey = cfg().routeItem, 0, nil
        for i, key in ipairs(routeItemKeys) do
            local checked = (type(selection) == "table" and selection[key] == true) or selection == key
                or ((selection == "all" or selection == nil) and GT.IsEnabled(key))
            routeItems[i + 1] = {
                text = GT.TR(GT.nodes[key].label),
                checked = checked,
            }
            if checked then count, onlyKey = count + 1, key end
        end
        lastRouteMapID = mapID
        lastRouteSpawnRevision = GT.spawnDataRevision or 0
        if selection == "all" then
            routeItem:SetMultiLabel(GT.TR("All enabled resources"))
        elseif count == 0 then
            routeItem:SetMultiLabel(GT.TR("No resources selected"))
        elseif count == 1 then
            routeItem:SetMultiLabel(GT.TR(GT.nodes[onlyKey].label))
        else
            routeItem:SetMultiLabel(GT.TRF("%d resources selected", count))
        end
        routeItem:SetItems(routeItems)
    end
    local function SetRouteSelection(index)
        if index == 1 then
            cfg().routeItem = "all"
        else
            local key = routeItemKeys[index - 1]
            if not key then RefreshRouteItem(); return end
            GT.ToggleRouteResourceSelection(key)
        end
        RefreshRouteItem()
        -- a route planned for the old choice would hide the new line
        if GT.UI.RouteOptimizer:IsActive() then GT.InvalidateRoute("route-item") end
        GT.RouteLine.Hide()
    end
    routeItem = GT:CreateDropdown(route, 288, 18, routeItems, SetRouteSelection, 8, nil, true, {
        bulk = function(checked, indices)
            local current, selected = cfg().routeItem, {}
            if type(current) == "table" then
                for key, value in pairs(current) do if value then selected[key] = true end end
            elseif current == "all" then
                for _, key in ipairs(GT.order) do
                    if GT.IsEnabled(key) then selected[key] = true end
                end
            else
                selected[current] = true
            end
            for _, index in ipairs(indices) do
                local key = routeItemKeys[index - 1]
                if key then
                    if checked then selected[key] = true else selected[key] = nil end
                end
            end
            cfg().routeItem = selected
            RefreshRouteItem()
            if GT.UI.RouteOptimizer:IsActive() then GT.InvalidateRoute("route-item") end
            GT.RouteLine.Hide()
        end,
    })
    routeItem:SetPoint("TOPLEFT", 0, -92)
    AddTip(routeItem, "Route resources",
        "Choose resource types with known spots in the current zone. The list updates when you change zones.")
    RefreshRouteItem()
    GT.uiRefresh[#GT.uiRefresh + 1] = RefreshRouteItem
    Check(route, -116, "Prioritize low-inventory resources",
        function() return cfg().routeLowStock end, function(v) cfg().routeLowStock = v end,
        "Favor resources you have less of in your bags when choosing route stops.")
    Slider(route, -138, "Stock target: %s", 1, 200, 1, "routeStockTarget",
        "The inventory amount used as the target when prioritizing low-stock resources.")
    Slider(route, -172, "Max route nodes: %s", 10, 100, 5, "routeMaxNodes",
        "Limit how many candidate stops the route can include.")
    Slider(route, -206, "Time window: %s sec", 60, 1800, 60, "routeTimeWindow",
        "When ready-only is off, include timers expected to become ready within this window.")
    Button(route, "Build route", 92, 0, -240, function() GT.RouteLine.Show(); GT.UI.RouteOptimizer:Plan() end,
        "Build a route from the selected resources. Auto line uses known spots; otherwise it uses active timers.")
    Button(route, "Clear route", 92, 96, -240, function() GT.RouteLine.Hide(); GT.UI.RouteOptimizer:Clear() end,
        "Stop following the route and remove its map line and waypoint.")
    local status = GT.Font(route, nil, "OVERLAY", "GameFontNormalSmall")
    status:SetPoint("TOPLEFT", 2, -266)
    local function RefreshRouteStatus()
        if GT.UI.RouteOptimizer:IsActive() then
            GT.SetTextIfChanged(status, GT.TR("Route:") .. " " .. GT.UI.RouteOptimizer:GetStatus())
        else
            GT.SetTextIfChanged(status, "")
        end
    end
    local progressBar = CreateFrame("Frame", nil, route)
    progressBar:SetSize(284, 6)
    progressBar:SetPoint("TOPLEFT", 2, -280)
    local progressTrack = progressBar:CreateTexture(nil, "BACKGROUND")
    progressTrack:SetAllPoints()
    progressTrack:SetTexture("Interface\\Buttons\\WHITE8X8")
    progressTrack:SetVertexColor(0.18, 0.18, 0.18, 1)
    local progressFill = progressBar:CreateTexture(nil, "ARTWORK")
    progressFill:SetSize(48, 6)
    progressFill:SetTexture("Interface\\Buttons\\WHITE8X8")
    progressFill:SetVertexColor(1, 0.72, 0.12, 1)
    progressBar:Hide()
    Note(route, -292, "Select multiple resources or all enabled. Auto line uses known spots; otherwise routes through active timers. Auto-arrow needs TomTom.")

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
    Check(markers, -278, "Move soft-target indicator",
        function() return GT.IsSoftIndicatorUnlocked and GT.IsSoftIndicatorUnlocked() end,
        function(v) if GT.SetSoftIndicatorUnlocked then GT.SetSoftIndicatorUnlocked(v) end end,
        "Unlock the centre-screen soft-target notice to drag it and resize it with the mouse wheel. Lock it again when placed.")
    Button(markers, "Reset position", 120, 0, -302, function()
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

    ----------------------------------------------------------------- Skill
    local profession = "Herbalism"
    local herbButton = GT:CreateFlatButton(skill, "Herbalism", 93, 20)
    herbButton:SetPoint("TOPLEFT", 0, 0)
    local miningButton = GT:CreateFlatButton(skill, "Mining", 93, 20)
    miningButton:SetPoint("TOPLEFT", 97, 0)
    local guideButton = GT:CreateFlatButton(skill, "Guide", 93, 20)
    guideButton:SetPoint("TOPRIGHT", 0, 0)
    AddTip(guideButton, "Guide", "All herbs and ores: required skill, best zones, and open a zone on the map. Click again to return.",
        "ANCHOR_TOP")
    local mine = CreateFrame("Frame", nil, skill)        -- everything about your own skill (hidden by the guide)
    mine:SetAllPoints(skill)
    local guide = GT.BuildGuideView(skill)

    local skillText = GT.Font(mine, nil, "OVERLAY", "GameFontNormalSmall")
    skillText:SetPoint("TOPLEFT", 2, -28)
    skillText:SetWidth(284)
    local progress = mine:CreateTexture(nil, "ARTWORK")
    progress:SetTexture("Interface\\Buttons\\WHITE8X8")
    progress:SetVertexColor(0.25, 0.75, 0.25, 1)
    progress:SetPoint("TOPLEFT", 2, -49)
    progress:SetSize(1, 7)
    local etaText = GT.Font(mine, nil, "OVERLAY", "GameFontDisableSmall")
    etaText:SetPoint("TOPLEFT", 2, -61)
    etaText:SetWidth(284)
    local zonesTitle = GT.Font(mine, nil, "OVERLAY", "GameFontNormalSmall")
    zonesTitle:SetPoint("TOPLEFT", 2, -84)
    zonesTitle:SetText(GT.TR("Best known zones for skill-ups"))
    local routeSkill = GT:CreateFlatButton(mine, "Route skill-ups", 112, 20)
    routeSkill:SetPoint("TOPRIGHT", mine, "TOPRIGHT", 0, -82)
    routeSkill:SetScript("OnClick", function()
        GT.UI.RouteOptimizer:Plan({ skillProfession = profession })
    end)
    AddTip(routeSkill, "Route skill-ups",
        "Plan a route through the spots on this map that can still give a skill-up for the selected profession. "
        .. "Uses the Route tab's settings (ready-only, time window, range).", "ANCHOR_TOP")
    local emptyZones = GT.Font(mine, nil, "OVERLAY", "GameFontDisableSmall")
    emptyZones:SetPoint("TOPLEFT", 2, -111)
    emptyZones:SetWidth(284)

    local zoneList = GT:CreateScrollList(mine, 288, 168, 34,
        function(list)
            local row = CreateFrame("Button", nil, list)
            row:EnableMouse(true)
            row.name = GT.Font(row, nil, "OVERLAY", "GameFontNormalSmall")
            row.name:SetPoint("TOPLEFT", 2, -2)
            row.name:SetWidth(270)
            row.info = GT.Font(row, nil, "OVERLAY", "GameFontDisableSmall")
            row.info:SetPoint("TOPLEFT", 2, -17)
            row.info:SetWidth(270)
            row:SetScript("OnClick", function(self)
                if self.item then GT.OpenZoneMap(self.item.mapID, self.item.keys) end
            end)
            AddTip(row, "Open zone map", "Open the selected zone on the world map.")
            return row
        end,
        function(row, zone)
            row.name:SetText(zone.name)
            local names = {}
            for i = 1, math.min(2, #zone.keys) do
                local def = GT.nodes[zone.keys[i]]
                names[#names + 1] = GT.TR(def and def.label or zone.keys[i])
            end
            if #zone.keys > 2 then names[#names + 1] = GT.TRF("+%d more", #zone.keys - 2) end
            row.info:SetText(GT.TRF("%d spots (%d confirmed): %s", zone.spots, zone.confirmed,
                table.concat(names, ", ")))
        end)
    zoneList:SetPoint("TOPLEFT", mine, "TOPLEFT", 0, -108)
    Note(mine, -285, "Rankings use saved known spots; imported or sparse data may be incomplete.")
    Note(mine, -306, "Click a zone to open its map.")

    local function SelectProfession(value)
        profession = value
        GT:SetButtonActive(herbButton, profession == "Herbalism")
        GT:SetButtonActive(miningButton, profession == "Mining")
        guide.SetProfession(profession)
        if RefreshSkillPane then RefreshSkillPane() end
    end
    guideButton:SetScript("OnClick", function()
        local show = not guide.frame:IsShown()
        guide.frame:SetShown(show)
        mine:SetShown(not show)
        GT:SetButtonActive(guideButton, show)
        if show then guide.Refresh() else RefreshSkillPane() end
    end)
    herbButton:SetScript("OnClick", function() SelectProfession("Herbalism") end)
    miningButton:SetScript("OnClick", function() SelectProfession("Mining") end)
    local lastSkillDataRevision = GT.spawnDataRevision or 0
    RefreshSkillPane = function()
        lastSkillDataRevision = GT.spawnDataRevision or 0
        if guide.frame:IsShown() then guide.Refresh() end
        local current, cap = GT.PlayerSkill(profession, true)
        if not GT.IsFiniteNumber(current) then
            skillText:SetText(GT.TRF("%s is not learned.", GT.TR(profession)))
            progress:SetWidth(1)
            etaText:SetText("")
            zoneList:SetItems({})
            emptyZones:SetText(GT.TR("Learn this profession to see recommendations."))
            emptyZones:Show()
            return
        end

        current = math.max(0, math.floor(current))
        local hasCap = GT.IsFiniteNumber(cap) and cap > 0
        local capText = hasCap and tostring(math.floor(cap)) or "?"
        skillText:SetText(GT.TRF("Current skill: %d / %s", current, capText))
        local width = skill:GetWidth() - 4
        local fraction = hasCap and math.min(1, current / cap) or 0
        progress:SetWidth(math.max(1, width * fraction))

        local eta = GT.SkillEta and GT.SkillEta(profession)
        if eta and eta.nodes and eta.minutes then
            etaText:SetText(GT.TRF("Next point: about %d gathers (%d min)", eta.nodes, eta.minutes))
        elseif eta and eta.nodes then
            etaText:SetText(GT.TRF("Next point: about %d gathers", eta.nodes))
        elseif eta then
            etaText:SetText(GT.TR("Gather until a skill-up to estimate the next point."))
        else
            etaText:SetText("")
        end

        local zones = GT.SkillZoneRecommendations(profession, current, hasCap and cap or nil, 5)
        zoneList:SetItems(zones)
        if #zones == 0 then
            emptyZones:SetText(GT.TR(hasCap and current >= cap
                and "At skill cap: no known nodes can grant a skill-up."
                or "No known eligible spawn spots."))
            emptyZones:Show()
        else
            emptyZones:Hide()
        end
    end
    GT.RefreshSkillPanel = function()
        if active == "skill" then RefreshSkillPane() end
    end
    GT:SetButtonActive(herbButton, true)

    ------------------------------------------------------------- show/update
    panel:SetScript("OnShow", function() ShowSub(active) end)
    local t = 0
    local progressX, progressDirection = 0, 1
    local wasCalculating = false
    panel:SetScript("OnUpdate", function(_, elapsed)
        t = t + elapsed
        local calculating = active == "route" and GT.RouteLine and GT.RouteLine.IsCalculating
            and GT.RouteLine.IsCalculating()
        if calculating then
            wasCalculating = true
            progressBar:Show()
            progressX = progressX + elapsed * 180 * progressDirection
            if progressX >= 284 - 48 then progressX, progressDirection = 284 - 48, -1
            elseif progressX <= 0 then progressX, progressDirection = 0, 1 end
            progressFill:ClearAllPoints()
            progressFill:SetPoint("LEFT", progressBar, "LEFT", progressX, 0)
            GT.SetTextIfChanged(status, GT.TR("Building route line..."))
        else
            progressBar:Hide()
            if wasCalculating and active == "route" then
                RefreshRouteStatus()
            end
            wasCalculating = false
        end
        if t >= 1 then
            t = 0
            if active == "route" then                       -- only while the Route tab is open
                local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
                if mapID ~= lastRouteMapID
                    or (GT.spawnDataRevision or 0) ~= lastRouteSpawnRevision then
                    RefreshRouteItem()
                end
                if not calculating then RefreshRouteStatus() end
            elseif active == "skill" and (GT.spawnDataRevision or 0) ~= lastSkillDataRevision then
                RefreshSkillPane()
            end
        end
    end)
    RefreshRouteStatus()
    ShowSub("route")
end

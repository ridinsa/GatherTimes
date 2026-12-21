-- Pins.lua
local addonName, GT = ...
local HBDPins = GT.HBDPins
local order = GT.order
local routeState = GT.routeState
local spawnBySid = GT.spawnBySid
local uiRefresh = GT.uiRefresh

local RefreshMenuMouse -- (SyncSpawnPins, ClearSpawns live on GT)

do
    local SPAWN_REF = addonName .. " spawns"
    local spawnPins, pinPool = {}, {}
    local MAX_PINS = 1200
    local DOT_SIZE, DOT_ALPHA = 6, 0.5          -- the small dot on world-map pins that have no label
    local DOT_TEXTURE = "Interface\\Buttons\\WHITE8X8"
    local DOT_MASK = "Interface\\CHARACTERFRAME\\TempPortraitAlphaMask"   -- round corners; if the client lacks it the dot stays square

    -- 0 while the HUD's Eagle map hides the Gx labels, else 1 (HUD.lua: HUD.MiniLabelAlpha)
    local function MiniAlpha(ready)
        local h = GT.HUD
        return h and h.MiniLabelAlpha and h.MiniLabelAlpha(ready) or 1
    end

    local function NewPin(parent, size, yoff)
        local fr = CreateFrame("Frame", nil, parent)
        fr:SetSize(size, size)
        fr.tex = fr:CreateTexture(nil, "OVERLAY")
        if parent == Minimap then
            fr.tex:SetAllPoints()                    -- (never shown on the minimap)
        else
            fr.tex:SetTexture(DOT_TEXTURE)
            if fr.tex.SetMask then pcall(fr.tex.SetMask, fr.tex, DOT_MASK) end
            fr.tex:ClearAllPoints()
            fr.tex:SetPoint("CENTER", fr, "CENTER", 0, 0)
            fr.tex:SetSize(DOT_SIZE, DOT_SIZE)
        end
        fr.tex:Hide()
        fr.num = fr:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        fr.num:SetPoint("TOP", fr, "CENTER", 0, yoff)
        fr.num:SetFont(GT.FontFile("Fonts\\FRIZQT__.TTF"), GT.MapFontSize(GT.cfg().fontMini), "OUTLINE")
        fr.num:Hide()
        if parent == Minimap then
            fr:EnableMouse(false)
            if GT.HUD and GT.HUD.NodeDotCreate then GT.HUD.NodeDotCreate(fr) end
        else
            fr:EnableMouse(true)
            fr:SetHitRectInsets(-10, -10, -4, -24)
            -- hover: just the item name, in the resource's colour (right-click still opens the spot menu).
            -- No item link: that needs the item cached and a server request, the name is there at once.
            fr:SetScript("OnEnter", function(self)
                local def = self.key and GT.nodes[self.key]
                if not (def and GameTooltip) then return end
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                local col = GT.Col(self.key)
                GameTooltip:AddLine(GT.TR(def.label), col[1], col[2], col[3])
                local confidence, visits = GT.SpawnConfidence(self.spot)
                GameTooltip:AddLine(GT.TRF("Location confidence: %s (%d gathers)",
                    GT.TR(confidence == "unverified" and "Unverified"
                        or confidence == "learning" and "Learning"
                        or confidence == "established" and "Established" or "Confirmed"),
                    visits), 0.85, 0.85, 0.85)
                if self.clusterCount and self.clusterCount > 1 then
                    GameTooltip:AddLine(GT.TRF("%d nearby spots", self.clusterCount), 0.85, 0.85, 0.85)
                end
                GameTooltip:Show()
            end)
            fr:SetScript("OnLeave", function() GameTooltip:Hide() end)
            fr:SetScript("OnMouseUp", function(self, btn)
                if btn == "RightButton" and self.spot and GT.OpenSpotMenu then
                    GT.OpenSpotMenu(self, self.spot, self.key)
                end
            end)
        end
        return fr
    end

    local function RemoveSpawnPin(sp)
        local p = spawnPins[sp]
        if not p then return end
        if HBDPins then
            if p.miniOn and p.mini then HBDPins:RemoveMinimapIcon(SPAWN_REF, p.mini) end
            HBDPins:RemoveWorldMapIcon(SPAWN_REF, p.world)
        end
        p.miniOn, p.lbl, p.lblMini, p.dot = false, nil, nil, nil
        p.world.num:Hide()                           -- a reused pin must not start with the old label showing
        if p.mini then p.mini.num:Hide(); p.mini:Hide() end
        if GT.HUD and GT.HUD.NodeDotSet then GT.HUD.NodeDotSet(p.mini, false) end
        p.world:Hide()
        spawnPins[sp] = nil
        pinPool[#pinPool + 1] = p
    end

    local function CreateSpawnPin(sp, key)
        local p = table.remove(pinPool)
        if not p then
            p = { world = NewPin(WorldMapFrame:GetCanvas(), 10, -5) }       -- p.mini is created later, only if the minimap needs it
        end
        p.world:Show()                 -- the minimap half is added by SyncSpawnPins (only for the picked / checked nodes)
        p.miniOn = false
        HBDPins:AddWorldMapIconMap(SPAWN_REF, p.world, sp.mapID, sp.x, sp.y, 1)
        spawnPins[sp] = p
    end

    -- short item name for the pin label when "All checked" is picked: "(Pea)" -> "Pea G1"
    -- With item icons enabled, use the item's icon (GT.ItemTag, Core\Data.lua): "[icon] G1".
    -- With the option off, use the old bracket-less prefix ("G G1").
    local legacyName = {}
    local function ShortName(key)
        if GT.cfg().pinItemIcons ~= false then return GT.ItemTag(key) end
        local s = legacyName[key]
        if not s then s = (GT.nodes[key].prefix or key):gsub("[()]", ""); legacyName[key] = s end
        return s
    end

    -- Spawn dots are limited to MAX_PINS.  When there are more spots than that, the spots on the map you are on
    -- come first and, inside each group, the nearest ones (GT.PinBefore).  Distance alone was not enough: a spot
    -- on another map can be closer in yards than one on yours.
    -- Scratch tables are reused; unchanged pins are not rebuilt on every timer tick.
    local candSp, candKey, candD, candIdx, candOwn = {}, {}, {}, {}, {}
    local PinBefore = GT.PinBefore
    local function ByRank(a, b) return PinBefore(candOwn[a], candD[a], a, candOwn[b], candD[b], b) end
    local want, groupRes, clusterCounts, clusterBuckets = {}, {}, {}, {}
    local spawnPinsDirty = true
    local spawnPinsRanked = false
    local CLUSTER_RADIUS = 0.012

    function GT.InvalidateSpawnPins()
        spawnPinsDirty = true
    end

    local function ClearClusterBuckets()
        for _, byMap in pairs(clusterBuckets) do
            for _, byX in pairs(byMap) do
                for _, byY in pairs(byX) do
                    for _, bucket in pairs(byY) do wipe(bucket) end
                end
            end
        end
    end

    local function ClusterBucket(key, mapID, cellX, cellY, create)
        local byMap = clusterBuckets[key]
        if not byMap then
            if not create then return nil end
            byMap = {}; clusterBuckets[key] = byMap
        end
        local byX = byMap[mapID]
        if not byX then
            if not create then return nil end
            byX = {}; byMap[mapID] = byX
        end
        local byY = byX[cellX]
        if not byY then
            if not create then return nil end
            byY = {}; byX[cellX] = byY
        end
        local bucket = byY[cellY]
        if not bucket and create then
            bucket = {}; byY[cellY] = bucket
        end
        return bucket
    end

    local function FindCluster(sp, key)
        local cellX = math.floor(sp.x / CLUSTER_RADIUS)
        local cellY = math.floor(sp.y / CLUSTER_RADIUS)
        local nearest, nearestOrder
        for dx = -1, 1 do
            for dy = -1, 1 do
                local bucket = ClusterBucket(key, sp.mapID,
                    cellX + dx, cellY + dy, false)
                if bucket then
                    for i = 1, #bucket do
                        local entry = bucket[i]
                        local other = entry.sp
                        local x, y = other.x - sp.x, other.y - sp.y
                        if x * x + y * y <= CLUSTER_RADIUS * CLUSTER_RADIUS
                            and (not nearestOrder or entry.order < nearestOrder) then
                            nearest, nearestOrder = other, entry.order
                        end
                    end
                end
            end
        end
        return nearest
    end

    local function AddClusterRepresentative(sp, key, order)
        local bucket = ClusterBucket(key, sp.mapID, math.floor(sp.x / CLUSTER_RADIUS),
            math.floor(sp.y / CLUSTER_RADIUS), true)
        bucket[#bucket + 1] = { sp = sp, order = order }
    end

    -- Is a timer running at this spot?  One index per item per sync (see GT.BuildTimerIndex) and one answer per
    -- spot: the question is asked twice per pin below.  Both tables are emptied at the start of every sync.
    local timerIdx, activeAt = {}, {}
    local function TimerAt(key, sp)
        local a = activeAt[sp]
        if a == nil then
            local ix = timerIdx[key]
            if ix == nil then ix = GT.BuildTimerIndex(key) or false; timerIdx[key] = ix end
            a = GT.HasActiveTimerAt(key, sp, ix) and true or false
            activeAt[sp] = a
        end
        return a
    end

    GT.SyncSpawnPins = function()
        if not HBDPins then return end
        for k in pairs(timerIdx) do timerIdx[k] = nil end
        for k in pairs(activeAt) do activeAt[k] = nil end
        wipe(want)
        wipe(groupRes)
        wipe(clusterCounts)
        ClearClusterBuckets()
        local c = GT.cfg()
        local curMap = C_Map.GetBestMapForUnit("player")
        local count = 0
        local multi = GT.ViewMode() == "checked"         -- "All checked": several items on the map, so name them
        GT._spawnClusterCounts = nil
        spawnPinsRanked = false
        if c.showSpawns then
            local nc, old = 0, #candIdx
            for _, key in ipairs(order) do
                -- the WORLD MAP gets every herb / ore; the minimap follows the main-window dropdown (below)
                for _, sp in ipairs(c.zoneOnly and GT.SpawnsOnMap(key, curMap) or GT.spawns[key]) do
                    local gathered = GT.sessionGatheredSpots and GT.sessionGatheredSpots[key]
                    if not (c.hideGatheredSpots and gathered and gathered[sp.sid]) then
                        nc = nc + 1
                        candSp[nc], candKey[nc], candIdx[nc] = sp, key, nc
                    end
                end
            end
            for i = nc + 1, old do candSp[i], candKey[i], candIdx[i], candD[i], candOwn[i] = nil, nil, nil, nil, nil end
            if nc > MAX_PINS then
                -- too many: current map first, then by distance (a spot with no known distance goes last)
                for i = 1, nc do
                    candD[i] = GT.GetDistance(candSp[i]) or math.huge
                    candOwn[i] = (candSp[i].mapID == curMap) and 0 or 1
                end
                table.sort(candIdx, ByRank)
            end
            spawnPinsRanked = nc > MAX_PINS
            local clusterOrder = 0
            for j = 1, nc do
                if count >= MAX_PINS then break end
                local i = candIdx[j]
                -- a running timer draws its own text, but only for nodes the dropdown shows
                if not (GT.IsShown(candKey[i]) and TimerAt(candKey[i], candSp[i])) then
                    local sp, key = candSp[i], candKey[i]
                    local rep = sp
                    if c.smartClusters then
                        local clusterRep = FindCluster(sp, key)
                        if clusterRep then rep = clusterRep end
                        if not clusterRep or clusterRep == sp then
                            clusterOrder = clusterOrder + 1
                            AddClusterRepresentative(sp, key, clusterOrder)
                            clusterCounts[sp] = 1
                        else
                            clusterCounts[rep] = (clusterCounts[rep] or 1) + 1
                        end
                    else
                        clusterCounts[sp] = 1
                    end
                    if rep == sp then
                        want[rep] = key
                        count = count + 1
                    end
                end
            end
            GT._spawnClusterCounts = clusterCounts
        end
        for sp in pairs(spawnPins) do
            if not want[sp] then RemoveSpawnPin(sp) end
        end
        for sp, key in pairs(want) do
            if not spawnPins[sp] then CreateSpawnPin(sp, key) end
            local p = spawnPins[sp]
            local clusterCount = (GT._spawnClusterCounts and GT._spawnClusterCounts[sp]) or 1
            p.world.clusterCount = clusterCount
            p.world.spot, p.world.key = sp, key
            -- minimap half: only for what the dropdown shows
            local showAllDots = GT.HUD and GT.HUD.NodeDotsShowAll and GT.HUD.NodeDotsShowAll()
                and GT.IsEnabled(key)
            local showMini = (GT.IsShown(key) or showAllDots) and not TimerAt(key, sp)
            if showMini ~= (p.miniOn or false) then
                p.miniOn = showMini
                if showMini then
                    if not p.mini then
                        p.mini = NewPin(Minimap, 8, -10)     -- first time this pin is on the minimap: build the frame now
                        p.styled = nil                       -- so the colour loop below styles the new frame
                    end
                    p.mini:Show()
                    p.mini:SetAlpha(MiniAlpha(true))         -- a spot with no timer running is ready
                    HBDPins:AddMinimapIconMap(SPAWN_REF, p.mini, sp.mapID, sp.x, sp.y, false, false)
                    if GT.HUD and GT.HUD.NodeDotSet then GT.HUD.NodeDotSet(p.mini, true, sp, key) end
                elseif p.mini then
                    HBDPins:RemoveMinimapIcon(SPAWN_REF, p.mini)
                    p.mini:Hide()
                    if GT.HUD and GT.HUD.NodeDotSet then GT.HUD.NodeDotSet(p.mini, false) end
                end
            end
            if p.mini then p.mini.spot, p.mini.key, p.mini.clusterCount = sp, key, clusterCount end
            local label, labelMini
            if c.showGroups and GT.IsShown(key) then        -- labels only for what the dropdown shows; the other pins stay hoverable
                local byMap = groupRes[key]
                if not byMap then byMap = {}; groupRes[key] = byMap end
                local g = byMap[sp.mapID]
                if not g then g = GT.ComputeGroups(key, sp.mapID); byMap[sp.mapID] = g end
                if g.of[sp] then
                    label = ShortName(key) .. " G" .. g.of[sp]          -- world map: several items, so always name them
                    labelMini = multi and label or ("G" .. g.of[sp])
                end
            end
            if clusterCount > 1 then
                local suffix = " x" .. clusterCount
                label = (label or ShortName(key)) .. suffix
                labelMini = labelMini and (labelMini .. suffix) or ("x" .. clusterCount)
            end
            if p.lbl ~= label then
                p.lbl = label
                if label then p.world.num:SetText(label); p.world.num:Show() else p.world.num:Hide() end
            end
            if p.mini and p.lblMini ~= labelMini then
                p.lblMini = labelMini
                if labelMini then p.mini.num:SetText(labelMini); p.mini.num:Show() else p.mini.num:Hide() end
            end
            -- a small see-through dot in the item's colour on every world-map pin that shows no label (the items
            -- you did not pick), so there is something to point at and hover.  Off with cfg.otherDots == false.
            local dot = (c.otherDots ~= false) and not label
            if p.dot ~= dot then
                p.dot = dot
                if dot then p.world.tex:Show() else p.world.tex:Hide() end
            end
            local styled = tostring(GT.cfg().colors[key])
            if p.styled ~= styled then
                p.styled = styled
                local col = GT.Col(key)
                p.world.num:SetTextColor(col[1], col[2], col[3])
                p.world.tex:SetVertexColor(col[1], col[2], col[3], DOT_ALPHA)
                if p.mini then
                    p.mini.tex:Hide()
                    p.mini.num:SetTextColor(col[1], col[2], col[3])
                end
            end
        end
        spawnPinsDirty = false
    end

    function GT.SyncSpawnPinsIfDirty(periodic)
        if spawnPinsDirty or (periodic and spawnPinsRanked) then GT.SyncSpawnPins() end
    end

    RefreshMenuMouse = function()
        local map = true   -- world map frames always take the mouse (tooltip + right-click menu); the minimap never does
        for _, key in ipairs(order) do
            for _, n in ipairs(GatherTimesDB[key]) do
                if n._worldFrame then n._worldFrame:EnableMouse(map) end
            end
        end
        for _, p in pairs(spawnPins) do p.world:EnableMouse(map) end
        for _, p in ipairs(pinPool) do p.world:EnableMouse(map) end
    end
    uiRefresh[#uiRefresh + 1] = function() RefreshMenuMouse() end
    GT.RefreshMenuMouse = RefreshMenuMouse      -- called when the Settings checkbox changes

    -- Eagle map: hide / show every Gx label and every (G) timer text on the minimap (see HUD.MiniLabelAlpha)
    function GT.RefreshMiniLabelAlpha()
        local a = MiniAlpha(true)
        for _, p in pairs(spawnPins) do if p.mini then p.mini:SetAlpha(a) end end
        local now = GetServerTime()
        for _, key in ipairs(order) do
            local def = GT.nodes[key]
            for _, n in ipairs(GatherTimesDB[key]) do
                local mf = n._miniFrame
                if mf then
                    local na = MiniAlpha(def and (def.timer - (now - n.time) <= 0) or nil)
                    mf:SetAlpha(na); mf._a = na
                end
            end
        end
    end

    -- same text size on every pin label (minimap and world map), used pins and pooled ones alike
    -- A pin gets the current font when it is made (NewPin), so only a font / size / language change needs this pass.
    -- The HUD asks for it after every apply (Eagle map on / off, size key, zoom); it used to SetFont every label each time.
    local styledFile, styledSize
    function GT.RestylePins()
        local file = GT.FontFile("Fonts\\FRIZQT__.TTF")
        local size = GT.MapFontSize(GT.cfg().fontMini)
        if file == styledFile and size == styledSize then return end
        styledFile, styledSize = file, size
        for _, p in pairs(spawnPins) do
            if p.mini then p.mini.num:SetFont(file, size, "OUTLINE") end
            p.world.num:SetFont(file, size, "OUTLINE")
        end
        for _, p in ipairs(pinPool) do
            if p.mini then p.mini.num:SetFont(file, size, "OUTLINE") end
            p.world.num:SetFont(file, size, "OUTLINE")
        end
    end

    GT.ClearSpawns = function()
        for sp in pairs(spawnPins) do RemoveSpawnPin(sp) end
        for _, key in ipairs(order) do wipe(GT.spawns[key]) end
        wipe(spawnBySid)
        GT.cfg().groupStore = {}
        GT.groupRebuild = GT.groupRebuild + 1
        routeState.lastSid = nil
        GT.routeTarget = nil
        if GT.InvalidateSpawnPins then GT.InvalidateSpawnPins() end
    end
end

-- ============================================================
-- TOMTOM INTEGRATION
-- ============================================================

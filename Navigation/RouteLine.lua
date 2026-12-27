-- RouteLine.lua : draws the route as a line on the world map and on the minimap.
--   * after Build route is clicked: a loop through every selected resource's known nodes in the zone,
--     from GatherMate2's database and your own spots
--     (timers, range, "only ready" and "confirmed only" do not apply: it is the farming path, not the next target)
--   * a route planned with Build route: the remaining stops of that route
local _, GT = ...

local Line = {}
GT.RouteLine = Line

local MERGE_YARDS = 30        -- spots closer than this are one stop: you see both from there
local MAX_STOPS = 160         -- cap ordering work and line count on maps with large imported databases

-- ------------------------------------------------------------ geometry (pure, covered by Tests\run.lua)
local function Dist(a, b)
    local dx, dy = a.wx - b.wx, a.wy - b.wy
    return math.sqrt(dx * dx + dy * dy)
end

-- points: { x, y (map), wx, wy (yards) }.  Returns new points, nearby ones averaged into one.
local function Merge(points, radius, tick)
    -- Check only nearby yard-grid cells, reindexing a merged center when its average moves.
    local out, buckets = {}, {}
    local function Bucket(cx, cy, create)
        local row = buckets[cx]
        if not row then
            if not create then return nil end
            row = {}
            buckets[cx] = row
        end
        local bucket = row[cy]
        if not bucket and create then
            bucket = {}
            row[cy] = bucket
        end
        return bucket
    end
    local function AddToBucket(point)
        point.cx, point.cy = math.floor(point.wx / radius), math.floor(point.wy / radius)
        local bucket = Bucket(point.cx, point.cy, true)
        bucket[#bucket + 1] = point
    end
    for _, p in ipairs(points) do
        if tick then tick() end
        local cx, cy = math.floor(p.wx / radius), math.floor(p.wy / radius)
        local hit
        for x = cx - 1, cx + 1 do
            local row = buckets[x]
            if row then
                for y = cy - 1, cy + 1 do
                    local bucket = row[y]
                    if bucket then
                        for _, s in ipairs(bucket) do
                            if tick then tick() end
                            if Dist(s, p) <= radius and (not hit or s.order < hit.order) then hit = s end
                        end
                    end
                end
            end
        end
        if hit then
            local n = hit.count + 1
            for _, f in ipairs({ "x", "y", "wx", "wy" }) do hit[f] = hit[f] + (p[f] - hit[f]) / n end
            hit.count = n
            local nextX, nextY = math.floor(hit.wx / radius), math.floor(hit.wy / radius)
            if nextX ~= hit.cx or nextY ~= hit.cy then
                local oldBucket = Bucket(hit.cx, hit.cy, false)
                for i, s in ipairs(oldBucket) do
                    if s == hit then table.remove(oldBucket, i); break end
                end
                if #oldBucket == 0 then buckets[hit.cx][hit.cy] = nil end
                AddToBucket(hit)
            end
        else
            local point = { x = p.x, y = p.y, wx = p.wx, wy = p.wy, count = 1, order = #out + 1 }
            out[#out + 1] = point
            AddToBucket(point)
        end
    end
    for _, point in ipairs(out) do
        point.cx, point.cy, point.order = nil, nil, nil
    end
    return out
end

-- Closed loop: nearest neighbour, then 2-opt until nothing crosses any more (bounded).
function Line.OrderLoop(points, tick, report)
    local n = #points
    if n < 4 then return points end
    local route, used = { points[1] }, { [1] = true }
    for i = 2, n do
        if report then report(0.35 + 0.2 * i / n) end
        local from, best, bestD = route[i - 1]
        for j = 1, n do
            if tick then tick() end
            if not used[j] then
                local d = Dist(from, points[j])
                if not bestD or d < bestD then best, bestD = j, d end
            end
        end
        used[best] = true
        route[i] = points[best]
    end
    local improved, passes = true, 0
    while improved and passes < 4 do
        improved, passes = false, passes + 1
        for i = 1, n - 2 do
            if report then report(0.55 + 0.45 * (passes - 1 + i / n) / 4) end
            for j = i + 2, (i == 1) and n - 1 or n do
                if tick then tick() end
                local a, b, c, d = route[i], route[i + 1], route[j], route[j % n + 1]
                if Dist(a, c) + Dist(b, d) + 0.01 < Dist(a, b) + Dist(c, d) then
                    local l, r = i + 1, j
                    while l < r do
                        if tick then tick() end
                        route[l], route[r] = route[r], route[l]
                        l, r = l + 1, r - 1
                    end
                    improved = true
                end
            end
        end
    end
    return route
end

function Line.BuildLoop(points, tick, report)
    local radius = MERGE_YARDS
    local stops = Merge(points, radius, tick)
    while #stops > MAX_STOPS do
        if tick then tick() end
        radius = radius * math.min(4, math.max(1.5, math.sqrt(#stops / MAX_STOPS)))
        stops = Merge(points, radius, tick)
    end
    return Line.OrderLoop(stops, tick, report)
end

-- The part of segment (x1,y1)-(x2,y2) inside a circle (or a square) of radius r around 0,0; nil when outside.
function Line.Clip(x1, y1, x2, y2, r, square)
    local dx, dy = x2 - x1, y2 - y1
    local t0, t1 = 0, 1
    if square then
        local function Edge(p, q)
            if p == 0 then return q >= 0 end
            local t = q / p
            if p < 0 then t0 = math.max(t0, t) else t1 = math.min(t1, t) end
            return t0 <= t1
        end
        if not (Edge(-dx, x1 + r) and Edge(dx, r - x1) and Edge(-dy, y1 + r) and Edge(dy, r - y1)) then return nil end
    else
        local a = dx * dx + dy * dy
        if a == 0 then return nil end
        local b = 2 * (x1 * dx + y1 * dy)
        local disc = b * b - 4 * a * (x1 * x1 + y1 * y1 - r * r)
        if disc <= 0 then return nil end
        local root = math.sqrt(disc)
        t0 = math.max(0, (-b - root) / (2 * a))
        t1 = math.min(1, (-b + root) / (2 * a))
        if t0 >= t1 then return nil end
    end
    return x1 + dx * t0, y1 + dy * t0, x1 + dx * t1, y1 + dy * t1
end

-- ------------------------------------------------------------ what to draw
local function World(x, y, mapID)
    if not GT.HBD then return nil end
    local ok, wx, wy, inst = pcall(GT.HBD.GetWorldCoordinatesFromZone, GT.HBD, x, y, mapID)
    if ok and wx then return wx, wy, inst end
end

local function ZonePoints(keys, mapID, tick, report)
    local points, sum, inst = {}, 0, nil
    local function Add(x, y)
        local wx, wy, i = World(x, y, mapID)
        if wx then
            inst = i
            points[#points + 1] = { x = x, y = y, wx = wx, wy = wy }
            sum = sum + x * 7 + y * 13
        end
    end
    for k, key in ipairs(keys) do
        if report then report(0.2 * (k - 1) / #keys) end
        for _, sp in ipairs(GT.SpawnsOnMap(key, mapID)) do
            if tick then tick() end
            Add(sp.x, sp.y)
        end
        -- GatherMate2's own nodes are used as they are, no import needed
        if GT.GatherMateSpots then
            for _, p in ipairs(GT.GatherMateSpots(key, mapID)) do
                if tick then tick() end
                if not GT.FindSpawn(key, mapID, p.x, p.y) then Add(p.x, p.y) end
            end
        end
    end
    return points, #points .. ":" .. string.format("%.4f", sum), inst
end

-- one cached loop per map: the player's zone (minimap) and the zone open on the world map can differ
local cache = {}
local activeWorkers = 0
local function ForgetWorker(c)
    if c.worker then
        c.worker = nil
        activeWorkers = activeWorkers - 1
    end
end
function Line.IsCalculating()
    return activeWorkers > 0
end

local function ZonePath(selectionID, keys, mapID)
    local now = GetTime()
    local c = cache[mapID]
    if c and c.key ~= selectionID then ForgetWorker(c); c = nil end
    if c and c.ready and now - c.checked < 2 then
        c.checked = now
        return c.path, false, c.error
    end
    if not c then
        c = { key = selectionID, checked = now, ready = false }
        cache[mapID] = c
    end
    if c.ready or not c.worker then
        ForgetWorker(c)
        local previousSig, previousPath = c.sig, c.path
        c.ready, c.error, c.progress = false, nil, 0
        local function Progress(f) if f > c.progress then c.progress = math.min(1, f) end end   -- never goes back
        c.worker = coroutine.create(function()
            local work = 0
            local function Tick()
                work = work + 1
                if work >= 400 then work = 0; coroutine.yield() end
            end
            local points, sig, inst = ZonePoints(keys, mapID, Tick, Progress)
            if sig == previousSig then return previousPath, sig end
            Progress(0.2)
            local stops = #points >= 2 and Line.BuildLoop(points, Tick, Progress) or {}
            local path = #stops >= 2 and {
                points = stops, closed = #stops > 2, inst = inst,
                key = #keys == 1 and keys[1] or nil, spots = #points,
            } or false
            return path, sig
        end)
        activeWorkers = activeWorkers + 1
    end
    local completed = false
    repeat
        local ok, path, sig = coroutine.resume(c.worker)
        if not ok then
            ForgetWorker(c)
            c.ready, c.path, c.error = true, false, path
            if GT.ReportError then GT.ReportError("route line", path) else error(path, 0) end
            completed = true
        elseif coroutine.status(c.worker) == "dead" then
            ForgetWorker(c)
            c.ready, c.path, c.sig, c.checked = true, path, sig, GetTime()
            completed = true
        end
    until completed or CreateFrame
    if completed and c.reportPending then
        c.reportPending = nil
        if Line.Report then Line.Report() end
    end
    return c.path or nil, not c.ready, c.error        -- while re-checking, the previous line stays
end

-- 0..1 while the first line for this map is being calculated, else nil
function Line.Progress(mapID)
    local c = mapID and cache[mapID]
    if c and c.worker and not c.path then return c.progress or 0 end
    return nil
end

local function PlannedPath(mapID)
    local ro = GT.UI and GT.UI.RouteOptimizer
    local stops = ro and ro.GetStops and ro:GetStops()
    if not stops then return nil end
    local points, inst = {}, nil
    for _, s in ipairs(stops) do
        if s.mapID == mapID then
            local wx, wy, i = World(s.x, s.y, mapID)
            if wx then inst = i; points[#points + 1] = { x = s.x, y = s.y, wx = wx, wy = wy } end
        end
    end
    return { points = points, closed = false, inst = inst }
end

-- The resources the automatic line is for: Nav > Route, else the single one picked in the main window.
function Line.Keys()
    local selection = GT.cfg().routeItem
    if type(selection) == "string" and selection ~= "all" then return { selection } end
    if type(selection) == "table" then
        local keys = {}
        for _, key in ipairs(GT.order) do
            if selection[key] then keys[#keys + 1] = key end
        end
        return #keys > 0 and keys or nil
    end
    if GT.ViewMode and GT.ViewMode() == "item" then
        for _, k in ipairs(GT.order) do
            if GT.IsShown(k) then return { k } end
        end
    end
    return nil
end
function Line.KeysOnMap(mapID)
    local keys = {}
    if not mapID then return keys end
    for _, key in ipairs(GT.order) do
        local known = GT.SpawnsOnMap(key, mapID)[1]
        if not known and GT.GatherMateSpots then
            local spots = GT.GatherMateSpots(key, mapID)
            known = spots and spots[1]
        end
        if known then keys[#keys + 1] = key end
    end
    return keys
end
function Line.Key()
    local keys = Line.Keys()
    return keys and #keys == 1 and keys[1] or nil
end

-- The loop asked for with "open map" (guide / Skill tab): these resources, in that zone only.
-- Returns the number of known spots there; a line needs at least 2.
function Line.ShowZone(keys, mapID)
    local count = 0
    for _, key in ipairs(keys) do
        count = count + #GT.SpawnsOnMap(key, mapID)
        if GT.GatherMateSpots then
            for _, p in ipairs(GT.GatherMateSpots(key, mapID)) do
                if not GT.FindSpawn(key, mapID, p.x, p.y) then count = count + 1 end
            end
        end
    end
    Line.zone = count >= 2 and { mapID = mapID, keys = keys, id = "zone:" .. table.concat(keys, "\1") } or nil
    return count
end

-- The path for one map, or nil.  On its own map the "open map" loop wins; then a planned route, then the
-- automatic zone loop.
function Line.PathFor(mapID)
    local c = GT.cfg()
    if not (mapID and c.routeDrawMap) then return nil end
    local zone = Line.zone
    if zone and zone.mapID == mapID then return ZonePath(zone.id, zone.keys, mapID) or nil end
    local planned = PlannedPath(mapID)
    if planned then return planned end
    local keys = Line.Keys()
    if not (Line.autoRequested and c.routeAutoLine and keys) then return nil end
    local selectionID = table.concat(keys, "\1")
    if selectionID == Line.hidden then return nil end
    return ZonePath(selectionID, keys, mapID) or nil
end

-- Build route explicitly requests the automatic known-spots loop.
function Line.Show()
    Line.zone = nil
    Line.hidden = nil
    Line.autoRequested = true
end
function Line.Hide()
    Line.zone = nil
    Line.autoRequested = false
    local keys = Line.Keys()
    Line.hidden = keys and table.concat(keys, "\1") or nil
end

-- chat line after Build route, so an empty zone does not look like a broken feature
function Line.Report()
    local c = GT.cfg()
    local keys = Line.Keys()
    if not (Line.autoRequested and c.routeAutoLine and c.routeDrawMap and keys) then return end
    local mapID = C_Map.GetBestMapForUnit("player")
    if not mapID then return end
    local label = #keys == 1 and GT.TR(GT.nodes[keys[1]].label)
        or GT.TRF("%d selected resources", #keys)
    local path, pending, err = ZonePath(table.concat(keys, "\1"), keys, mapID)
    if err then return end
    if pending then
        local c = cache[mapID]
        if c then c.reportPending = true end
        return
    end
    if path then
        GT.cprint(GT.TRF("Route line: %s, %d known spots in this zone.", label, path.spots))
    elseif #keys > 1 then
        GT.cprint(GT.TRF("Route line: not enough known spots for %s in this zone (need 2).", label))
    else
        GT.cprint(GT.TRF("Route line: not enough known %s spots in this zone (need 2).", label))
    end
    if #keys == 1 and GT.GatherMateSpots then
        local _, info = GT.GatherMateSpots(keys[1], mapID)
        if info then
            GT.cprint(GT.TRF("GatherMate2 nodes here: %d in your database, %d in GatherMate2_Data.", info.own, info.data))
            if info.problem then GT.cprint(GT.TRF("GatherMate2_Data could not be loaded: %s", info.problem)) end
        end
    end
end

-- ------------------------------------------------------------ drawing
if not CreateFrame then return end       -- Tests\run.lua has no frames

local function NewLayer(parent, levelAbove, name)
    local f = CreateFrame("Frame", name, parent)
    f:SetAllPoints(parent)
    f:SetFrameLevel(parent:GetFrameLevel() + levelAbove)
    f.lines, f.used = {}, 0
    return f
end

local function Segment(layer, anchor, x1, y1, x2, y2, thickness, r, g, b, a)
    layer.used = layer.used + 1
    local l = layer.lines[layer.used]
    if not l then
        l = layer:CreateLine(nil, "OVERLAY")
        layer.lines[layer.used] = l
    end
    l:SetColorTexture(r, g, b, a)
    l:SetThickness(thickness)
    l:SetStartPoint(anchor, layer, x1, y1)
    l:SetEndPoint(anchor, layer, x2, y2)
    l:Show()
end

local function Finish(layer)
    for i = layer.used + 1, #layer.lines do layer.lines[i]:Hide() end
end

local function Color(path)
    local col = path.key and GT.Col(path.key)
    if col then return col[1], col[2], col[3] end
    return 1, 0.8, 0                                  -- planned route: the gold of its numbered pins
end

local mini, world

local function DrawMinimap()
    if mini then mini.used = 0 end
    local hud = GT.HUD
    local hideForHUD = hud and hud.IsActive and hud.IsActive() and hud.db and hud.db.routeLine == false
    local path = not hideForHUD and Minimap:IsShown() and Line.PathFor(C_Map.GetBestMapForUnit("player"))
    if path and GT.HBD then
        local px, py, inst = GT.HBD:GetPlayerWorldPosition()
        local rotate = GetCVar("rotateMinimap") == "1"
        local facing = rotate and GetPlayerFacing() or 0
        local radius = GT.HUD and GT.HUD.MapRadiusYards and GT.HUD.MapRadiusYards()
            or (C_Minimap and C_Minimap.GetViewRadius and C_Minimap.GetViewRadius())
        if px and facing and radius and radius > 0 and inst == path.inst then
            -- HUD's minimap skin sweep hides anonymous full-size children; keep this owned layer excluded.
            mini = mini or NewLayer(Minimap, 2, "GatherTimesRouteLineMinimap")
            local half = Minimap:GetWidth() / 2
            local scale = half / radius
            local square = GetMinimapShape and GetMinimapShape() == "SQUARE"
            local cos, sin = math.cos(facing), math.sin(facing)
            -- same transform as HereBeDragons-Pins uses, so the line runs through the node pins
            local function ToScreen(p)
                local dx, dy = px - p.wx, py - p.wy
                if rotate then dx, dy = dx * cos - dy * sin, dx * sin + dy * cos end
                return dx * scale, -dy * scale
            end
            local r, g, b = Color(path)
            local n = #path.points
            for i = 1, path.closed and n or n - 1 do
                local ax, ay = ToScreen(path.points[i])
                local bx, by = ToScreen(path.points[i % n + 1])
                local x1, y1, x2, y2 = Line.Clip(ax, ay, bx, by, half * 0.96, square)
                if x1 then Segment(mini, "CENTER", x1, y1, x2, y2, 2, r, g, b, 0.75) end
            end
        end
    end
    if mini then Finish(mini) end
end

-- progress bar at the top of the world map while the line is being calculated
local BAR_W = 220
local bar
local function ShowProgress(map, fraction)
    if not fraction then
        if bar then bar:Hide() end
        return
    end
    if not bar then
        local parent = map.ScrollContainer or map          -- not the canvas: the bar must not zoom with the map
        bar = CreateFrame("Frame", nil, parent)
        bar:SetSize(BAR_W, 18)
        bar:SetPoint("TOP", parent, "TOP", 0, -12)
        bar:SetFrameStrata("TOOLTIP")
        local back = bar:CreateTexture(nil, "BACKGROUND")
        back:SetAllPoints()
        back:SetColorTexture(0, 0, 0, 0.8)
        bar.fill = bar:CreateTexture(nil, "ARTWORK")
        bar.fill:SetPoint("TOPLEFT", 2, -2)
        bar.fill:SetHeight(14)
        bar.fill:SetColorTexture(0.85, 0.65, 0.1, 0.9)
        bar.text = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        bar.text:SetPoint("CENTER")
    end
    bar.fill:SetWidth(math.max(1, (BAR_W - 4) * fraction))
    bar.text:SetText(GT.TRF("Drawing route line... %d%%", math.floor(fraction * 100)))
    bar:Show()
end

local function DrawWorldMap()
    local map = WorldMapFrame
    if not (map and map:IsShown() and map.GetMapID) then return end
    local canvas = map:GetCanvas()
    if world then world.used = 0 end
    local path = Line.PathFor(map:GetMapID())
    ShowProgress(map, not path and Line.Progress(map:GetMapID()) or nil)
    local w, h = canvas:GetWidth(), canvas:GetHeight()
    if path and w > 0 and h > 0 then
        world = world or NewLayer(canvas, 2000)      -- above the map art and the explored-area overlays
        -- the canvas is scaled by the map zoom: keep the line the same width on screen
        local zoom = map.ScrollContainer and map.ScrollContainer.GetCanvasScale
            and map.ScrollContainer:GetCanvasScale() or 1
        local thickness = 2.5 / (zoom > 0 and zoom or 1)
        local r, g, b = Color(path)
        local n = #path.points
        for i = 1, path.closed and n or n - 1 do
            local a, c = path.points[i], path.points[i % n + 1]
            Segment(world, "TOPLEFT", a.x * w, -a.y * h, c.x * w, -c.y * h, thickness, r, g, b, 0.85)
        end
    end
    if world then Finish(world) end
end

local driver = CreateFrame("Frame")
local sinceMini, sinceWorld, failed = 0, 0, false
driver:SetScript("OnUpdate", function(_, elapsed)
    if failed or not GT.ready then return end
    local c = GT.cfg()
    local ro = GT.UI and GT.UI.RouteOptimizer
    local wanted = c.routeDrawMap and (Line.zone or (Line.autoRequested and c.routeAutoLine)
        or (ro and ro.IsActive and ro:IsActive()))
    if not wanted then
        if mini and mini.used > 0 then mini.used = 0; Finish(mini) end
        if world and world.used > 0 then world.used = 0; Finish(world) end
        if bar then bar:Hide() end
        sinceMini, sinceWorld = 0, 0
        return
    end
    sinceMini, sinceWorld = sinceMini + elapsed, sinceWorld + elapsed
    local ok, err = true, nil
    if sinceMini >= 0.05 then
        sinceMini = 0
        ok, err = pcall(DrawMinimap)
    end
    -- while a line is being calculated for the open map, work on it every frame instead of 5 times a second
    local map = WorldMapFrame
    local busy = map and map:IsShown() and map.GetMapID and Line.Progress(map:GetMapID())
    if ok and (busy or sinceWorld >= 0.2) then
        sinceWorld = 0
        ok, err = pcall(DrawWorldMap)
    end
    if not ok then                        -- report once and stop: never an error 20 times a second
        failed = true
        if GT.ReportError then GT.ReportError("route line", err) end
    end
end)

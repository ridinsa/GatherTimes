-- GuideData.lua : herb / ore guide (suggested farming zones) and "open this zone on the world map".
-- Skill numbers are NOT repeated here: they come from GT.SKILLS (Skills.lua).
-- The zones are Classic (1-300) farming suggestions from public guides, not a list of every spawn.
local _, GT = ...

-- { map id on Classic Era / TBC / Cataclysm, map id on Mists / Retail, zone level low, high, faction }
-- faction: "A" / "H" for a zone that mainly suits one side. Levels are Classic zone levels.
local ZONES = {
    durotar = { 1411, 1, 1, 10, "H" },      mulgore = { 1412, 7, 1, 10, "H" },
    barrens = { 1413, 10, 10, 25, "H" },
    alterac = { 1416, 25, 30, 40, nil, 1424 },   -- no Alterac map since Cataclysm: Hillsbrad (6th value)
    arathi = { 1417, 14, 30, 40 },          badlands = { 1418, 15, 35, 45 },
    blastedlands = { 1419, 17, 45, 55 },    tirisfal = { 1420, 18, 1, 10, "H" },
    silverpine = { 1421, 21, 10, 20, "H" }, wplaguelands = { 1422, 22, 51, 58 },
    eplaguelands = { 1423, 23, 53, 60 },    hillsbrad = { 1424, 25, 20, 30 },
    hinterlands = { 1425, 26, 40, 50 },     dunmorogh = { 1426, 27, 1, 10, "A" },
    searinggorge = { 1427, 32, 43, 50 },    burningsteppes = { 1428, 36, 50, 58 },
    elwynn = { 1429, 37, 1, 10, "A" },      duskwood = { 1431, 47, 18, 30, "A" },
    lochmodan = { 1432, 48, 10, 20, "A" },  redridge = { 1433, 49, 15, 25, "A" },
    stranglethorn = { 1434, 50, 30, 45 },   swampofsorrows = { 1435, 51, 35, 45 },
    westfall = { 1436, 52, 10, 20, "A" },   wetlands = { 1437, 56, 20, 30 },
    teldrassil = { 1438, 57, 1, 10, "A" },  darkshore = { 1439, 62, 10, 20, "A" },
    ashenvale = { 1440, 63, 18, 30 },       thousandneedles = { 1441, 64, 25, 35 },
    stonetalon = { 1442, 65, 15, 27 },      desolace = { 1443, 66, 30, 40 },
    feralas = { 1444, 69, 40, 50 },         tanaris = { 1446, 71, 40, 50 },
    azshara = { 1447, 76, 45, 55 },         felwood = { 1448, 77, 48, 55 },
    ungoro = { 1449, 78, 48, 55 },          silithus = { 1451, 81, 55, 60 },
    winterspring = { 1452, 83, 53, 60 },
}
GT.GUIDE_ZONES = ZONES

local GUIDE = {
    peacebloom = { "elwynn", "dunmorogh", "teldrassil", "durotar", "tirisfal", "mulgore" },
    silverleaf = { "elwynn", "dunmorogh", "teldrassil", "durotar", "tirisfal", "mulgore" },
    earthroot = { "dunmorogh", "darkshore", "westfall", "barrens", "tirisfal" },
    mageroyal = { "westfall", "darkshore", "lochmodan", "barrens", "silverpine" },
    briarthorn = { "redridge", "lochmodan", "darkshore", "barrens", "silverpine" },
    swiftthistle = { "darkshore", "ashenvale", "barrens", "silverpine" },
    stranglekelp = { "stranglethorn", "wetlands", "hillsbrad", "darkshore" },
    bruiseweed = { "stonetalon", "ashenvale", "redridge", "lochmodan", "barrens" },
    wildsteelbloom = { "stonetalon", "wetlands", "stranglethorn", "arathi", "barrens" },
    gravemoss = { "duskwood", "wetlands", "hillsbrad", "arathi" },
    kingsblood = { "hillsbrad", "wetlands", "stonetalon" },
    liferoot = { "wetlands", "stranglethorn" },
    fadeleaf = { "swampofsorrows", "arathi" },
    goldthorn = { "arathi", "stranglethorn", "swampofsorrows" },
    khadgarswhisker = { "arathi", "stranglethorn", "swampofsorrows", "hinterlands" },
    wintersbite = { "alterac" },
    firebloom = { "searinggorge", "tanaris", "blastedlands" },
    purplelotus = { "tanaris", "hinterlands", "azshara" },
    arthastears = { "wplaguelands", "eplaguelands" },
    sungrass = { "feralas", "hinterlands", "azshara" },
    blindweed = { "swampofsorrows", "ungoro" },
    ghostmushroom = { "hinterlands", "ungoro" },
    gromsblood = { "felwood", "blastedlands", "desolace" },
    goldensansam = { "hinterlands", "azshara", "ungoro", "felwood" },
    dreamfoil = { "azshara", "ungoro" },
    mountainsilversage = { "ungoro", "azshara", "winterspring" },
    plaguebloom = { "wplaguelands", "eplaguelands", "felwood" },
    icecap = { "winterspring" },
    blacklotus = { "burningsteppes", "winterspring", "eplaguelands", "silithus" },

    copperore = { "elwynn", "dunmorogh", "darkshore", "durotar", "mulgore", "tirisfal" },
    tinore = { "redridge", "hillsbrad", "ashenvale", "barrens" },
    incendiciteore = { "wetlands" },
    lesserbloodstoneore = { "arathi" },
    silverore = { "redridge", "hillsbrad", "ashenvale", "barrens" },
    ironore = { "arathi", "desolace", "thousandneedles" },
    induriumore = { "badlands" },
    goldore = { "arathi", "desolace", "thousandneedles" },
    mithrilore = { "tanaris", "hinterlands", "burningsteppes", "eplaguelands" },
    truesilverore = { "tanaris", "hinterlands", "ungoro", "winterspring" },
    darkironore = { "searinggorge", "burningsteppes" },
    richthorium = { "ungoro", "burningsteppes", "wplaguelands", "eplaguelands", "winterspring" },
}
GT.GUIDE = GUIDE

local NOTES = {
    swiftthistle = "Has no node of its own: it comes from Mageroyal and Briarthorn.",
    stranglekelp = "Grows underwater along coasts and in lakes.",
    wintersbite = "After Cataclysm, Alterac is part of Hillsbrad.",
    ghostmushroom = "Mostly in caves.",
    blacklotus = "Rare: only a few are up at a time.",
    incendiciteore = "Found in few places; mostly wanted for a quest.",
    lesserbloodstoneore = "Found in few places; mostly wanted for a quest.",
    silverore = "Rare spawn that can appear in place of other veins.",
    goldore = "Rare spawn that can appear in place of other veins.",
    truesilverore = "Rare spawn that can appear in place of other veins.",
    darkironore = "Also inside Blackrock Depths and Molten Core.",
    richthorium = "Small veins need 245, Rich veins need 275.",
}
GT.GUIDE_NOTES = NOTES

local MODERN = { retail = true, mists = true }          -- clients that use the newer map ids
local CLASSIC_LEVELS = { era = true, tbc = true, forever = true, unknown = true }

local function MapInfo(id)
    if not (id and C_Map and C_Map.GetMapInfo) then return nil end
    local ok, info = pcall(C_Map.GetMapInfo, id)
    if ok and type(info) == "table" then return info end
    return nil
end

-- map id of a guide zone on this client, or nil when the client does not have it
local function ZoneMapID(zone)
    if MODERN[GT.flavor] then return MapInfo(zone[2]) and zone[2] or nil end
    if MapInfo(zone[1]) then return zone[1] end
    if MapInfo(zone[6]) then return zone[6] end
    if GT.flavor == "forever" and MapInfo(zone[2]) then return zone[2] end
    return nil
end

local function KnownSpots(key, mapID)
    local n = 0
    for _, sp in ipairs((GT.spawns and GT.spawns[key]) or {}) do
        if sp.mapID == mapID then n = n + 1 end
    end
    return n
end

-- { { mapID, name, low, high, faction, spots }, ... } : the suggested zones of one herb / ore on this client
function GT.GuideZones(key)
    local out, seen = {}, {}
    for _, zoneKey in ipairs(GUIDE[key] or {}) do
        local zone = ZONES[zoneKey]
        local mapID = zone and ZoneMapID(zone)
        if mapID and not seen[mapID] then
            seen[mapID] = true
            local levels = CLASSIC_LEVELS[GT.flavor or "unknown"]
            out[#out + 1] = {
                mapID = mapID, name = MapInfo(mapID).name or ("Map " .. mapID),
                low = levels and zone[3] or nil, high = levels and zone[4] or nil,
                faction = zone[5], spots = KnownSpots(key, mapID),
            }
        end
    end
    return out
end

-- herbs or ores ("herb" / "ore"), lowest required skill first
function GT.GuideKeys(kind)
    local keys, index = {}, {}
    for i, key in ipairs(GT.order) do
        if GT.nodes[key].kind == kind and GUIDE[key] then
            keys[#keys + 1] = key
            index[key] = i
        end
    end
    table.sort(keys, function(a, b)
        local x, y = GT.SKILLS[a][1], GT.SKILLS[b][1]
        if x ~= y then return x < y end
        return index[a] < index[b]
    end)
    return keys
end

-- keys (optional): draw a route line through the known spots of these resources in that zone
local function ZoneLine(mapID, keys)
    if not (keys and #keys > 0 and GT.RouteLine and GT.RouteLine.ShowZone) then return end
    if not GT.cfg().routeDrawMap then
        GT.cprint(GT.TR("Route line is off. Turn on Nav > Route > Draw route on map."))
        return
    end
    local ok, count = pcall(GT.RouteLine.ShowZone, keys, mapID)
    if not ok then
        if GT.ReportError then GT.ReportError("zone route line", count) end
    elseif count >= 2 then
        GT.cprint(GT.TRF("Route line: %d known spots. Clear route (Nav > Route) removes it.", count))
    else
        GT.cprint(GT.TR("No route line yet: it needs 2 known spots here. Gather in this zone or install GatherMate2_Data."))
    end
end

function GT.OpenZoneMap(mapID, keys)
    local frame = WorldMapFrame
    if not (frame and frame.SetMapID) then
        GT.cprint(GT.TR("The world map is unavailable."))
        return false
    end
    local ok, err = pcall(function()
        if not frame:IsShown() then
            if ShowUIPanel then ShowUIPanel(frame) else frame:Show() end
        end
        frame:SetMapID(mapID)
    end)
    if not ok then
        if GT.ReportError then GT.ReportError("open zone map", err) end
        GT.cprint(GT.TR("Could not open that zone map."))
    else
        ZoneLine(mapID, keys)
    end
    return ok
end

-- ---------------------------------------------------------------------------
-- "Farm next": the one zone that suits your skill, character level and faction best.
local BAND_WEIGHT = { orange = 3, yellow = 2, green = 1 }
local RARE = { silverore = true, goldore = true, truesilverore = true, blacklotus = true,
    incendiciteore = true, lesserbloodstoneore = true }      -- worth picking up, not worth travelling for
local LEVEL_MARGIN = 3                                        -- zones starting this far above you are still offered

-- returns a zone { mapID, name, low, high, keys = {...}, spots } or nil and the reason as text
function GT.GuideRecommend(profession)
    if not CLASSIC_LEVELS[GT.flavor or "unknown"] then
        return nil, GT.TR("Suggestions use Classic skill numbers, so they are off on this client.")
    end
    local skill, cap = GT.PlayerSkill(profession, true)
    if not GT.IsFiniteNumber(skill) then return nil, GT.TRF("%s is not learned.", GT.TR(profession)) end
    if GT.IsFiniteNumber(cap) and cap > 0 and skill >= cap then
        return nil, GT.TRF("You are at your skill cap (%d). Visit a trainer, or pick from the list.", cap)
    end
    local level = UnitLevel and UnitLevel("player")
    local side = UnitFactionGroup and UnitFactionGroup("player")
    side = (side == "Alliance" and "A") or (side == "Horde" and "H") or nil

    local zones = {}
    for _, key in ipairs(GT.GuideKeys(profession == "Mining" and "ore" or "herb")) do
        local required, yellow, green, grey = GT.SkillBands(key)
        if skill >= required and skill < grey and key ~= "swiftthistle" then
            local weight = BAND_WEIGHT[skill < yellow and "orange" or (skill < green and "yellow" or "green")]
            if RARE[key] then weight = weight * 0.25 end
            for _, zone in ipairs(GT.GuideZones(key)) do
                local sideOK = not (side and zone.faction) or zone.faction == side
                local levelOK = not (GT.IsFiniteNumber(level) and zone.low) or zone.low <= level + LEVEL_MARGIN
                if sideOK and levelOK then
                    local z = zones[zone.mapID]
                    if not z then
                        z = { mapID = zone.mapID, name = zone.name, low = zone.low, high = zone.high,
                            keys = {}, score = 0, spots = 0 }
                        zones[zone.mapID] = z
                    end
                    z.keys[#z.keys + 1] = key
                    z.score = z.score + weight
                    z.spots = z.spots + zone.spots
                end
            end
        end
    end

    local best
    for _, z in pairs(zones) do
        z.total = z.score + math.min(z.spots, 20) / 20        -- your own spots break near ties
        if not best or z.total > best.total
            or (z.total == best.total and ((z.low or 0) > (best.low or 0)
                or ((z.low or 0) == (best.low or 0) and z.mapID < best.mapID))) then
            best = z
        end
    end
    if not best then return nil, GT.TR("No suggested zone fits your skill and level yet.") end
    return best
end

-- tick these items (never unticks anything), then open the zone
function GT.GuideFarm(zone)
    local enabled = GT.cfg().enabled
    local ui = GatherTimesDB and GatherTimesDB._ui
    local names = {}
    for _, key in ipairs(zone.keys) do
        enabled[key] = true
        -- the main window's item filter also hides pins, so widen it
        if ui and type(ui.mainItems) == "table" then ui.mainItems[key] = true
        elseif ui and ui.mainItem and ui.mainItem ~= "all" and ui.mainItem ~= key then ui.mainItem = "all" end
        names[#names + 1] = GT.TR(GT.nodes[key].label)
    end
    if GT.RefreshTimers then GT.RefreshTimers() end
    if GT.OnNodesChanged then GT:OnNodesChanged() end
    GT.cprint(GT.TRF("Now tracking: %s", table.concat(names, ", ")))
    GT.OpenZoneMap(zone.mapID, zone.keys)
end

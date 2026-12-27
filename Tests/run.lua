local scriptDir = arg and arg[0] and arg[0]:match("^(.*[\\\\/])") or ""
local root = scriptDir or ""
if root ~= "" then
    local f = io.open(root .. "Core\\Data.lua", "r")
    if f then f:close()
    else
        root = root .. "..\\"
    end
else
    root = "..\\"
end

local failures = 0
local function test(name, fn)
    local ok, err = pcall(fn)
    if ok then
        io.write("PASS ", name, "\n")
    else
        failures = failures + 1
        io.write("FAIL ", name, ": ", tostring(err), "\n")
    end
end

local function assertTrue(v, msg)
    if not v then error(msg or "assertion failed", 2) end
end

_G.date = _G.date or function() return "00:00:00" end
_G.time = _G.time or function() return 1000 end
_G.print = _G.print or print
_G.seterrorhandler = _G.seterrorhandler or function() return nil end
_G.geterrorhandler = _G.geterrorhandler or function() return nil end
_G.GetTime = _G.GetTime or function() return 1000 end
_G.GetServerTime = _G.GetServerTime or function() return 1000 end
_G.GetRealmName = _G.GetRealmName or function() return "Test Realm" end
_G.GetNormalizedRealmName = _G.GetNormalizedRealmName or function() return "TestRealm" end
_G.UnitName = _G.UnitName or function() return "Tester" end
_G.C_Map = _G.C_Map or {}
_G.C_GameRules = _G.C_GameRules or { IsHardcoreActive = function() return false end }
_G.wipe = _G.wipe or function(t) for k in pairs(t) do t[k] = nil end end

GatherTimesDB = {
    _cfg = {},
    _ui = {},
    _char = {},
    _otherRealms = {},
    _spawns = {},
    _spawnNext = 1,
}

local GT = {}
GT.IsValidLang = function() return true end
GT.UI = {}
GT.visitedSid = {}
GT.stats = { counts = {}, other = {} }
GT.spawns = {}
GT.spawnBySid = {}

local function loadAddonFile(path)
    local chunk, err = loadfile(path)
    if not chunk then error(err, 2) end
    chunk("GatherTimes", GT)
end

loadAddonFile(root .. "Core\\Data.lua")
loadAddonFile(root .. "Core\\Util.lua")
loadAddonFile(root .. "Core\\Compat.lua")
loadAddonFile(root .. "Core\\Config.lua")
loadAddonFile(root .. "Gathering\\Spawns.lua")
loadAddonFile(root .. "Gathering\\Skills.lua")
loadAddonFile(root .. "Gathering\\Groups.lua")
loadAddonFile(root .. "Gathering\\Learn.lua")
loadAddonFile(root .. "Navigation\\Route.lua")
loadAddonFile(root .. "Navigation\\RouteLine.lua")
loadAddonFile(root .. "Gathering\\Timers.lua")
loadAddonFile(root .. "Gathering\\Detect.lua")
loadAddonFile(root .. "Gathering\\Loot.lua")
loadAddonFile(root .. "Gathering\\Import.lua")
loadAddonFile(root .. "Locales\\Locales.lua")

test("realm name falls back to normalized name when the display name is blank", function()
    local oldRealm, oldNormalized = _G.GetRealmName, _G.GetNormalizedRealmName
    _G.GetRealmName = function() return "" end
    _G.GetNormalizedRealmName = function() return "ForeverRealm" end
    local ok, err = pcall(function()
        assertTrue(GT.RealmName() == "ForeverRealm")
    end)
    _G.GetRealmName, _G.GetNormalizedRealmName = oldRealm, oldNormalized
    if not ok then error(err) end
end)

test("realm name falls back to player info when realm APIs are blank", function()
    local oldRealm, oldNormalized = _G.GetRealmName, _G.GetNormalizedRealmName
    local oldGUID, oldPlayerInfo = _G.UnitGUID, _G.GetPlayerInfoByGUID
    _G.GetRealmName = function() return "" end
    _G.GetNormalizedRealmName = function() return "" end
    _G.UnitGUID = function(unit) return unit == "player" and "Player-1-ABC" end
    _G.GetPlayerInfoByGUID = function()
        return "Warrior", "WARRIOR", "Human", "Human", 2, "Tester", "ForeverRealm"
    end
    local ok, err = pcall(function()
        assertTrue(GT.RealmName() == "ForeverRealm")
    end)
    _G.GetRealmName, _G.GetNormalizedRealmName = oldRealm, oldNormalized
    _G.UnitGUID, _G.GetPlayerInfoByGUID = oldGUID, oldPlayerInfo
    if not ok then error(err) end
end)

test("server label stays visible on Forever when realm APIs are unavailable", function()
    local oldRealm, oldNormalized = _G.GetRealmName, _G.GetNormalizedRealmName
    local oldGUID, oldPlayerInfo = _G.UnitGUID, _G.GetPlayerInfoByGUID
    local oldFlavor = GT.flavor
    _G.GetRealmName = function() return "" end
    _G.GetNormalizedRealmName = function() return "" end
    _G.UnitGUID = function() return nil end
    _G.GetPlayerInfoByGUID = nil
    GT.flavor = "forever"
    local ok, err = pcall(function()
        assertTrue(GT.ServerLabel() == "WoW Forever")
    end)
    _G.GetRealmName, _G.GetNormalizedRealmName = oldRealm, oldNormalized
    _G.UnitGUID, _G.GetPlayerInfoByGUID = oldGUID, oldPlayerInfo
    GT.flavor = oldFlavor
    if not ok then error(err) end
end)


test("finite numbers reject NaN and infinity", function()
    assertTrue(not GT.IsFiniteNumber(0/0))
    assertTrue(not GT.IsFiniteNumber(math.huge))
    assertTrue(GT.IsFiniteNumber(42))
end)

test("skill zone recommendations filter skill, cap, profession, and rank known spots", function()
    local oldSpawns, oldMapInfo = GT.spawns, C_Map.GetMapInfo
    local zones = { [1] = "Confirmed Zone", [2] = "Imported Zone", [3] = "Mining Zone" }
    GT.spawns = {}
    for _, key in ipairs(GT.order) do GT.spawns[key] = {} end
    GT.spawns.peacebloom = {
        { mapID = 1, hits = 6 },
        { mapID = 1, hits = 6 },
        { mapID = 2, hits = 0, imported = true },
    }
    GT.spawns.copperore = { { mapID = 3, hits = 1 } }
    C_Map.GetMapInfo = function(mapID) return { name = zones[mapID] } end

    local ok, err = pcall(function()
        assertTrue(#GT.SkillZoneRecommendations("Skinning", 50) == 0, "unsupported professions should have no results")
        assertTrue(#GT.SkillZoneRecommendations("Herbalism", nil) == 0, "an unlearned skill should have no results")
        assertTrue(#GT.SkillZoneRecommendations("Herbalism", 75, 75) == 0, "a capped skill should have no results")
        assertTrue(#GT.SkillZoneRecommendations("Herbalism", 100) == 0, "grey nodes should be excluded at the band boundary")
        assertTrue(#GT.SkillZoneRecommendations("Herbalism", 99) == 2, "nodes should remain eligible below the grey boundary")

        local ranked = GT.SkillZoneRecommendations("Herbalism", 20, nil, 5)
        assertTrue(ranked[1].name == "Confirmed Zone" and ranked[1].spots == 2 and ranked[1].confirmed == 2,
            "confirmed known spots should rank ahead of a single unverified import")
        assertTrue(ranked[2].name == "Imported Zone" and ranked[2].confirmed == 0,
            "imported locations should be counted as unverified, not confirmed")
        local mining = GT.SkillZoneRecommendations("Mining", 1)
        assertTrue(#mining == 1 and mining[1].name == "Mining Zone",
            "Mining recommendations should use ore locations")
    end)

    GT.spawns, C_Map.GetMapInfo = oldSpawns, oldMapInfo
    if not ok then error(err) end
end)

test("main item multi-selection filters displayed item types", function()
    local ui = GatherTimesDB._ui
    local cfg = GT.cfg()
    local oldItems, oldItem, oldEnabled = ui.mainItems, ui.mainItem, cfg.enabled
    local ok, err = pcall(function()
        cfg.enabled = {}
        ui.mainItems = { peacebloom = true, copperore = true }
        ui.mainItem = "all"
        assertTrue(GT.IsShown("peacebloom") and GT.IsShown("copperore"))
        assertTrue(not GT.IsShown("tinore"))
        assertTrue(GT.ViewMode() == "checked")

        ui.mainItems = { peacebloom = true }
        assertTrue(GT.IsShown("peacebloom") and not GT.IsShown("copperore"))
        assertTrue(GT.ViewMode() == "item")

        cfg.enabled.peacebloom = false
        assertTrue(not GT.IsShown("peacebloom"))
        ui.mainItems = {}
        assertTrue(GT.ViewMode() == "checked" and not GT.IsShown("peacebloom"))
    end)
    ui.mainItems, ui.mainItem, cfg.enabled = oldItems, oldItem, oldEnabled
    if not ok then error(err) end
end)

test("Round5 rejects malformed values", function()
    assertTrue(GT.Round5(0.123456) == 0.12346)
    assertTrue(GT.Round5("bad") == nil)
end)

test("spawn counter is normalized", function()
    GatherTimesDB._spawnNext = "broken"
    GatherTimesDB._spawns = {
        peacebloom = {
            { sid = 40, mapID = 85, x = 0.4, y = 0.4, hits = 0, imported = true },
            { sid = 41, mapID = 85, x = 0.5, y = 0.5, hits = 0 },
        },
    }
    GatherTimesDB.peacebloom = {}
    for _, key in ipairs(GT.order) do
        GatherTimesDB[key] = GatherTimesDB[key] or {}
        GatherTimesDB._spawns[key] = GatherTimesDB._spawns[key] or {}
    end
    GT.SanitizeDB()
    assertTrue(GatherTimesDB._spawnNext >= 1)
    assertTrue(GatherTimesDB._spawnNext == math.floor(GatherTimesDB._spawnNext))
    assertTrue(GT.spawns.peacebloom[1].hits == 0 and GT.spawns.peacebloom[1].imported,
        "unvisited imported spots should remain unverified after sanitizing saved data")
    assertTrue(GT.spawns.peacebloom[2].hits == 1,
        "learned spots should retain at least one observation")
end)

test("malformed session entries are cleaned", function()
    GatherTimesDB._session = {
        ["Tester-Test Realm"] = {
            counts = { peacebloom = "3", copperore = -4, unknown = 9 },
            other = { ["123"] = 2, [0] = 4, other = "bad" },
            elapsed = "bad",
        },
        broken = "bad",
    }
    GT.SanitizeDB()
    local session = GatherTimesDB._session["Tester-Test Realm"]
    assertTrue(session ~= nil)
    assertTrue(session.counts.peacebloom == 3)
    assertTrue(session.counts.copperore == nil)
    assertTrue(session.counts.unknown == nil)
    assertTrue(session.other[123] == 2)
    assertTrue(session.elapsed == nil)
    assertTrue(GatherTimesDB._session.broken == nil)
end)

test("non-finite learned samples are removed", function()
    GatherTimesDB._cfg.learn = {
        peacebloom = { 120, 0/0, math.huge, -math.huge, 240, 300 },
    }
    GatherTimesDB._cfg.learnZone = {
        peacebloom = { [85] = { 120, 0/0, math.huge, 240, 300 } },
    }
    GT.SanitizeDB()
    local learned = GatherTimesDB._cfg.learn.peacebloom
    local zone = GatherTimesDB._cfg.learnZone.peacebloom[85]
    assertTrue(#learned == 3 and learned[1] == 120 and learned[2] == 240 and learned[3] == 300)
    assertTrue(#zone == 3 and GT.LearnedSeconds("peacebloom") == 240)
end)

test("malformed group overrides and cache entries are removed", function()
    local key = "peacebloom:85"
    GatherTimesDB._cfg.groupCounts = {
        [key] = "broken",
        ["peacebloom:86"] = 2.5,
        ["peacebloom:87"] = 2,
    }
    GatherTimesDB._cfg.groupStore = {
        [key] = { ssig = "5:0", of = "broken", n = 1 },
        ["peacebloom:86"] = { ssig = "5:0", of = {}, n = "broken" },
        ["peacebloom:87"] = { ssig = "5:0", of = { [1] = 1 }, n = 1 },
    }
    GatherTimesDB._spawns = {
        peacebloom = { { sid = 1, mapID = 85, x = 0.5, y = 0.5 } },
    }
    GatherTimesDB._spawnNext = 2
    GT.SanitizeDB()
    assertTrue(GatherTimesDB._cfg.groupCounts[key] == nil)
    assertTrue(GatherTimesDB._cfg.groupCounts["peacebloom:86"] == nil)
    assertTrue(GatherTimesDB._cfg.groupCounts["peacebloom:87"] == 2)
    assertTrue(GatherTimesDB._cfg.groupStore[key] == nil)
    assertTrue(GatherTimesDB._cfg.groupStore["peacebloom:86"] == nil)
    assertTrue(GatherTimesDB._cfg.groupStore["peacebloom:87"] ~= nil)
    local ok, groups = pcall(GT.ComputeGroups, "peacebloom", 85)
    assertTrue(ok and groups and #groups.groups == 1)
end)

test("auction price cache keeps only the eight most recently used realms", function()
    local oldPrices = GatherTimesDB.ahPrices
    local cache = {}
    for i = 1, 10 do
        cache["Realm " .. i] = { t = i, lastFullScan = i, p = {}, names = {} }
    end
    cache["Realm 1"].lastFullScan = 20
    GatherTimesDB.ahPrices = cache
    local ok, err = pcall(GT.SanitizeDB)
    local sanitized = GatherTimesDB.ahPrices
    GatherTimesDB.ahPrices = oldPrices
    assertTrue(ok, tostring(err))
    local count = 0
    for _ in pairs(sanitized) do count = count + 1 end
    assertTrue(count == 8, "the cache should have a fixed realm limit")
    assertTrue(sanitized["Realm 1"] and sanitized["Realm 10"], "the most recently scanned realms should remain")
    assertTrue(not sanitized["Realm 2"] and not sanitized["Realm 3"], "older realm snapshots should be pruned")
end)

test("route invalidation refreshes the automatic waypoint", function()
    local updates = 0
    local oldUpdate = GT.UI.UpdateTomTom
    GT.UI.UpdateTomTom = function() updates = updates + 1 end
    GT.routeTarget = { key = "peacebloom", mapID = 85, x = 0.5, y = 0.5 }
    assertTrue(GT.InvalidateRoute("test") == false)
    assertTrue(GT.routeTarget == nil and updates == 1)
    GT.UI.UpdateTomTom = oldUpdate
end)

test("timer upsert removes duplicate entries", function()
    GatherTimesDB.peacebloom = {
        { mapID = 85, x = 0.5, y = 0.5, sid = 1, time = 900, realm = "Test Realm" },
        { mapID = 85, x = 0.501, y = 0.501, sid = 2, time = 901, realm = "Test Realm" },
    }
    GT.RemoveTextTimer = function() end
    local sp = { sid = 1, mapID = 85, x = 0.5, y = 0.5 }
    local node = GT.UpsertTimer("peacebloom", sp, { time = 1000, qty = 1 })
    assertTrue(node ~= nil)
    assertTrue(#GatherTimesDB.peacebloom == 1)
end)

test("timer changes invalidate group and pin caches", function()
    local invalidations = 0
    GT.InvalidateSpawnPins = function() invalidations = invalidations + 1 end
    GT.groupTimersDirty = false
    GT.UpsertTimer("peacebloom", { sid = 3, mapID = 85, x = 0.7, y = 0.7 }, { time = 1000 })
    assertTrue(GT.groupTimersDirty)
    assertTrue(invalidations == 1)
    GT.InvalidateSpawnPins = nil
end)

test("spawn confidence distinguishes unvisited, learning and confirmed spots", function()
    local confidence, visits = GT.SpawnConfidence({ imported = true, hits = 1 })
    assertTrue(confidence == "unverified" and visits == 0)
    confidence, visits = GT.SpawnConfidence({ hits = 2 })
    assertTrue(confidence == "learning" and visits == 2)
    confidence, visits = GT.SpawnConfidence({ hits = 4, lootTime = 100 })
    assertTrue(confidence == "established" and visits == 4)
    confidence, visits = GT.SpawnConfidence({ hits = 6, lootTime = 100 })
    assertTrue(confidence == "confirmed" and visits == 6)
end)

test("gather attempts capture the soft-interact GameObject position", function()
    local oldGUID, oldGetTime, oldMap = _G.UnitGUID, _G.GetTime, C_Map
    local now = 100
    _G.GetTime = function() return now end
    _G.UnitGUID = function(unit)
        assertTrue(unit == "softinteract")
        return "GameObject-0-1-2-3"
    end
    C_Map = {
        GetBestMapForUnit = function(unit)
            assertTrue(unit == "player")
            return 85
        end,
        GetPlayerMapPosition = function(mapID, unit)
            assertTrue(mapID == 85 and unit == "softinteract")
            return { GetXY = function() return 0.41, 0.42 end }
        end,
    }
    local ok, err = pcall(function()
        GT.NoteGatherCast(2366)
        local mapID, x, y = GT.GetGatherTargetPosition()
        assertTrue(mapID == 85 and x == 0.41 and y == 0.42)
        now = now + 16
        assertTrue(GT.GetGatherTargetPosition() == nil)
        _G.UnitGUID = function() return "Creature-0-1-2-3" end
        GT.NoteGatherCast(2366)
        assertTrue(GT.GetGatherTargetPosition() == nil)
    end)
    GT.ResetLootContext()
    _G.UnitGUID, _G.GetTime, C_Map = oldGUID, oldGetTime, oldMap
    assertTrue(ok, tostring(err))
end)

test("GatherTimes applies Everywhere soft targeting and restores the prior arc", function()
    local oldGet, oldSet = _G.GetCVar, _G.SetCVar
    local cfg = GT.cfg()
    local oldSaved = cfg.softTargetArcOriginal
    local arc = "0"
    _G.GetCVar = function(name)
        assertTrue(name == "SoftTargetInteractArc")
        return arc
    end
    _G.SetCVar = function(name, value)
        assertTrue(name == "SoftTargetInteractArc")
        arc = tostring(value)
    end
    cfg.softTargetArcOriginal = nil
    local ok, err = pcall(function()
        assertTrue(GT.ApplySoftTargetArc() and arc == "2")
        assertTrue(cfg.softTargetArcOriginal == "0")
        GT.RestoreSoftTargetArc()
        assertTrue(arc == "0" and cfg.softTargetArcOriginal == nil)
    end)
    _G.GetCVar, _G.SetCVar = oldGet, oldSet
    cfg.softTargetArcOriginal = oldSaved
    assertTrue(ok, tostring(err))
end)

test("soft-interact notifications report herb and ore targets once", function()
    local oldGUID, oldName = _G.UnitGUID, _G.UnitName
    local oldUnitDistanceSquared = _G.UnitDistanceSquared
    local oldUnitPosition = _G.UnitPosition
    local oldCursor, oldUIParent = _G.SetUnitCursorTexture, _G.UIParent
    local oldAlert, oldIcon, oldColor = GT.ShowSoftIndicator, GT.NodeIcon, GT.Col
    local oldMap, oldDistance, oldDistanceXY = C_Map, GT.GetDistance, GT.GetDistanceXY
    local oldSoftUIDs, oldLearnedSpawn = GatherTimesDB._softUIDs, GT.spawnBySid.learnedTest
    local cfg, oldNotice = GT.cfg(), GT.cfg().softTargetNotice
    local guid, name, cursor = "GameObject-0-1-2-3", "Golden Sansam", "Interface\\Cursor\\UnableGatherHerbs"
    local lines, probe, distance = {}, {}, 12.4
    function probe:Hide() end
    function probe:GetTexture() return cursor end
    _G.UnitGUID = function() return guid end
    _G.UnitName = function() return name end
    _G.SetUnitCursorTexture = function() return true end
    _G.UIParent = { CreateTexture = function() return probe end }
    C_Map = {
        GetBestMapForUnit = function() return 85 end,
        GetPlayerMapPosition = function()
            return { GetXY = function() return 0.41, 0.42 end }
        end,
    }
    GT.GetDistance = function() return distance end
    GT.ShowSoftIndicator = function(key, title, _, _, _, distance, estimated)
        lines[#lines + 1] = { title, nil, nil, nil, "icon:" .. key, distance, estimated }
    end
    GT.NodeIcon = function(key) return "icon:" .. key end
    GT.Col = function() return { 1, 0.5, 0.25 } end
    cfg.softTargetNotice = true
    local oldEnabled = {}
    for _, k in ipairs({ "goldensansam", "copperore", "mageroyal", "silverleaf", "peacebloom" }) do
        oldEnabled[k] = cfg.enabled[k]
        cfg.enabled[k] = true
    end
    GT.ResetLootContext()
    local ok, err = pcall(function()
        GT.NoteSoftInteractChanged()
        assertTrue(#lines == 1 and lines[1][1] == "Golden Sansam"
            and lines[1][5] == "icon:goldensansam" and lines[1][6] == 12.4 and not lines[1][7])
        GT.NoteSoftInteractChanged()
        assertTrue(#lines == 1)
        guid, name, cursor = "GameObject-0-1-2-4", "Copper Vein", "Interface\\Cursor\\Mine"
        distance = 8.6
        GT.NoteSoftInteractChanged()
        assertTrue(#lines == 2 and lines[2][1] == "Copper Ore"
            and lines[2][5] == "icon:copperore" and lines[2][6] == 8.6 and not lines[2][7])
        cfg.softTargetNotice = false
        guid, name, cursor = "GameObject-0-1-2-5", "Mageroyal", "Interface\\Cursor\\GatherHerbs"
        GT.NoteSoftInteractChanged()
        assertTrue(#lines == 2)
        cfg.softTargetNotice = true
        GT.RefreshSoftTargetNotice()
        assertTrue(#lines == 3 and lines[3][1] == "Mageroyal")
        _G.UnitDistanceSquared = function() return 15 * 15 end
        GatherTimesDB._softUIDs = { ["6"] = "learnedTest" }
        GT.spawnBySid.learnedTest = { mapID = 85, x = 0.41, y = 0.42 }
        GT.GetDistanceXY = function() return 3 end
        guid, name, cursor = "GameObject-0-1-2-6", "Silverleaf", "Interface\\Cursor\\GatherHerbs"
        GT.NoteSoftInteractChanged()
        assertTrue(#lines == 4 and lines[4][6] == 15 and not lines[4][7])
        _G.UnitDistanceSquared = function() return 0 end
        _G.UnitPosition = function(unit)
            if unit == "player" then return 100, 200, 0, 85 end
            return 109, 212, 0, 85
        end
        guid, name, cursor = "GameObject-0-1-2-7", "Peacebloom", "Interface\\Cursor\\GatherHerbs"
        GT.NoteSoftInteractChanged()
        assertTrue(#lines == 5 and lines[5][6] == 15 and not lines[5][7])

        _G.UnitDistanceSquared, _G.UnitPosition = nil, nil
        C_Map = { GetBestMapForUnit = function() return 85 end }
        GatherTimesDB._softUIDs["8"] = "learnedTest"
        guid, name, cursor = "GameObject-0-1-2-8", "Mageroyal", "Interface\\Cursor\\GatherHerbs"
        GT.NoteSoftInteractChanged()
        assertTrue(#lines == 6 and lines[6][6] == 3 and lines[6][7],
            "a target-specific learned location should be marked as estimated")
    end)
    GT.ResetLootContext()
    _G.UnitGUID, _G.UnitName = oldGUID, oldName
    _G.UnitDistanceSquared = oldUnitDistanceSquared
    _G.UnitPosition = oldUnitPosition
    _G.SetUnitCursorTexture, _G.UIParent = oldCursor, oldUIParent
    GT.ShowSoftIndicator, GT.NodeIcon, GT.Col = oldAlert, oldIcon, oldColor
    C_Map, GT.GetDistance = oldMap, oldDistance
    GT.GetDistanceXY = oldDistanceXY
    GatherTimesDB._softUIDs, GT.spawnBySid.learnedTest = oldSoftUIDs, oldLearnedSpawn
    cfg.softTargetNotice = oldNotice
    for k, v in pairs(oldEnabled) do cfg.enabled[k] = v end
    assertTrue(ok, tostring(err))
end)

test("soft-target cursor reads retry briefly when temporarily unavailable", function()
    local oldGUID, oldName, oldParent = _G.UnitGUID, _G.UnitName, UIParent
    local oldCursor, oldTimer = _G.SetUnitCursorTexture, C_Timer
    local oldAlert = GT.ShowSoftIndicator
    local cfg = GT.cfg()
    local oldNotice, oldEnabled = cfg.softTargetNotice, cfg.enabled.mageroyal
    local guid, callbacks, shown = "GameObject-0-1-2-8", {}, 0
    local readable = false
    _G.UnitGUID = function() return guid end
    _G.UnitName = function() return "Mageroyal" end
    _G.SetUnitCursorTexture = function() return readable end
    UIParent = { CreateTexture = function()
        return {
            Hide = function() end,
            GetTexture = function() return "Interface\\Cursor\\GatherHerbs" end,
        }
    end }
    C_Timer = { After = function(delay, fn)
        assertTrue(delay == 0.15)
        callbacks[#callbacks + 1] = fn
    end }
    GT.ShowSoftIndicator = function() shown = shown + 1 end
    cfg.softTargetNotice, cfg.enabled.mageroyal = true, true
    local ok, err = pcall(function()
        GT.NoteSoftInteractChanged()
        assertTrue(shown == 0 and #callbacks == 1, "failed cursor read should schedule a retry")
        readable = true
        callbacks[1]()
        assertTrue(shown == 1, "retry should show the alert after cursor data becomes available")
    end)
    GT.ResetLootContext()
    _G.UnitGUID, _G.UnitName = oldGUID, oldName
    UIParent = oldParent
    _G.SetUnitCursorTexture, C_Timer = oldCursor, oldTimer
    GT.ShowSoftIndicator = oldAlert
    cfg.softTargetNotice, cfg.enabled.mageroyal = oldNotice, oldEnabled
    assertTrue(ok, tostring(err))
end)

test("soft-target indicator updates distance and validates range samples", function()
    local oldCreateFrame, oldParent, oldTimer = CreateFrame, UIParent, C_Timer
    local oldGUID, oldSquared, oldGetTime, oldMap = UnitGUID, UnitDistanceSquared, GetTime, C_Map
    local oldColor, oldIcon, oldDistanceXY = GT.Col, GT.NodeIcon, GT.GetDistanceXY
    local oldNodeSpawns, oldSpawnsOnMap = GT.spawns.goldensansam, GT.SpawnsOnMap
    local cfg = GT.cfg()
    local oldPulse, oldNotice = cfg.softTargetPulse, cfg.softTargetNotice
    local oldSamples, oldSampleVersion = GatherTimesDB._softRangeSamples, GatherTimesDB._softRangeSampleVersion
    local oldSoftUIDs, oldLearned = GatherTimesDB._softUIDs, GT.spawnBySid.learned
    local frames, ticker = {}, nil
    local now, mapID, distance = 100, 85, 10
    local guid = "GameObject-0-1-2-9"
    local function Region()
        local r = {}
        function r:ClearAllPoints() end
        function r:SetSize() end
        function r:SetHeight() end
        function r:SetWidth() end
        function r:SetPoint() end
        function r:SetTexture() end
        function r:SetTexCoord() end
        function r:SetVertexColor(_, _, _, alpha) self.alpha = alpha end
        function r:SetText(value) self.text = value end
        function r:SetTextColor() end
        function r:SetJustifyH() end
        function r:Hide() self.shown = false end
        function r:Show() self.shown = true end
        return r
    end
    local function MakeFrame()
        local f = { scripts = {}, shown = false, scale = 1 }
        function f:SetFrameStrata() end
        function f:SetSize() end
        function f:SetClampedToScreen() end
        function f:EnableMouse() end
        function f:EnableMouseWheel() end
        function f:RegisterForDrag() end
        function f:SetScript(name, fn) self.scripts[name] = fn end
        function f:SetPoint() end
        function f:ClearAllPoints() end
        function f:SetScale(value) self.scale = value end
        function f:GetScale() return self.scale end
        function f:CreateTexture() return Region() end
        function f:CreateFontString() return Region() end
        function f:Hide() self.shown = false end
        function f:Show() self.shown = true end
        function f:IsShown() return self.shown end
        frames[#frames + 1] = f
        return f
    end
    CreateFrame = function() return MakeFrame() end
    UIParent = {
        GetEffectiveScale = function() return 1 end,
        GetWidth = function() return 1920 end,
        GetHeight = function() return 1080 end,
        CreateTexture = function() return Region() end,
    }
    C_Timer = {
        NewTicker = function(seconds, fn)
            ticker = { seconds = seconds, tick = fn, cancelled = false }
            function ticker:Cancel() self.cancelled = true end
            return ticker
        end,
    }
    UnitGUID = function() return guid end
    UnitDistanceSquared = function() return distance * distance end
    GetTime = function() return now end
    C_Map = { GetBestMapForUnit = function() return mapID end }
    GT.Col = function() return { 1, 0.5, 0.25 } end
    GT.NodeIcon = function() return "icon" end
    cfg.softTargetPulse, cfg.softTargetNotice = true, true
    GatherTimesDB._softRangeSamples, GatherTimesDB._softRangeSampleVersion = {}, 2
    local ok, err = pcall(function()
        GT.ShowSoftIndicator("goldensansam", "Golden Sansam", nil, guid, "9", distance, false)
        local frame = frames[#frames]
        assertTrue(frame and frame.sub.text == "nearby  10 yd")
        now, distance = now + 0.5, 7.6
        ticker.tick()
        assertTrue(frame.sub.text == "nearby  8 yd", "distance should refresh for the same target")

        cfg.softTargetPulse = false
        frame.scripts.OnUpdate(frame)
        assertTrue(frame.halo.pieces[1].alpha == 0 and frame.border.pieces[1].alpha == 0.75,
            "disabled pulse should leave a steady border and no halo")

        local function LoseAtRange(value)
            distance = value
            GT.ShowSoftIndicator("goldensansam", "Golden Sansam", nil, guid, "9", value, false)
            now = now + 2
            ticker.tick()
            GT.HideSoftIndicator("range")
        end
        LoseAtRange(10)
        LoseAtRange(12)
        LoseAtRange(14)
        assertTrue(GT.SoftRangeEstimate(85) == 12, "range estimate should use the map-specific median")
        assertTrue(GT.SoftRangeEstimate(86) == nil, "range estimate should not leak across maps")

        local before = #GatherTimesDB._softRangeSamples[85]
        GT.ShowSoftIndicator("goldensansam", "Golden Sansam", nil, guid, "9", 8, true)
        now = now + 2
        distance = 8
        UnitDistanceSquared = nil
        GatherTimesDB._softUIDs = { ["9"] = "learned" }
        GT.spawnBySid.learned = { mapID = 85, x = 0.2, y = 0.2 }
        GT.GetDistanceXY = function() return 8 end
        ticker.tick()
        GT.HideSoftIndicator("range")
        assertTrue(#GatherTimesDB._softRangeSamples[85] == before,
            "estimated distances should not contribute to range samples")

        UnitDistanceSquared = function() return 8 * 8 end
        GT.ShowSoftIndicator("goldensansam", "Golden Sansam", nil, guid, "9", 8, false)
        now = now + 2
        ticker.tick()
        mapID = 86
        GT.HideSoftIndicator("range")
        mapID = 85
        assertTrue(#GatherTimesDB._softRangeSamples[85] == before,
            "a map change should not contribute a range sample")

        UnitDistanceSquared = nil
        local fallbackDistance = 18
        GT.GetDistanceXY = function() return fallbackDistance end
        GT.spawns.goldensansam = { { mapID = 85, x = 0.2, y = 0.2 } }
        GT.SpawnsOnMap = function(key, requestedMap)
            assertTrue(key == "goldensansam" and requestedMap == mapID)
            return GT.spawns.goldensansam
        end
        GT.ShowSoftIndicator("goldensansam", "Golden Sansam", nil, guid, "unknown", nil, nil)
        frame = frames[#frames]
        now = now + 2
        ticker.tick()
        assertTrue(frame.sub.text == "nearby  ~18 yd",
            "a nearest-spawn fallback should be visibly approximate")
        GT.HideSoftIndicator("range")
        assertTrue(#GatherTimesDB._softRangeSamples[85] == before,
            "approximate nearest-spawn distances should not train range")

        fallbackDistance = 45
        GT.ShowSoftIndicator("goldensansam", "Golden Sansam", nil, guid, "unknown", nil, nil)
        now = now + 0.5
        ticker.tick()
        assertTrue(frame.sub.text == "nearby  distance unavailable",
            "very distant spawns should not be used as estimates")
        GT.spawns.goldensansam = nil
        GT.ShowSoftIndicator("goldensansam", "Golden Sansam", nil, guid, "unknown", nil, nil)
        now = now + 0.5
        ticker.tick()
        assertTrue(frame.sub.text == "nearby  distance unavailable",
            "unavailable distance should not invent a value without known spawns")
    end)
    GT.HideSoftIndicator()
    CreateFrame, UIParent, C_Timer = oldCreateFrame, oldParent, oldTimer
    UnitGUID, UnitDistanceSquared, GetTime, C_Map = oldGUID, oldSquared, oldGetTime, oldMap
    GT.Col, GT.NodeIcon = oldColor, oldIcon
    GT.GetDistanceXY = oldDistanceXY
    GT.spawns.goldensansam, GT.SpawnsOnMap = oldNodeSpawns, oldSpawnsOnMap
    cfg.softTargetPulse, cfg.softTargetNotice = oldPulse, oldNotice
    GatherTimesDB._softRangeSamples, GatherTimesDB._softRangeSampleVersion = oldSamples, oldSampleVersion
    GatherTimesDB._softUIDs, GT.spawnBySid.learned = oldSoftUIDs, oldLearned
    assertTrue(ok, tostring(err))
end)

test("route confirmed-only option excludes low-confidence timer spots", function()
    local key = "peacebloom"
    local cfg = GT.cfg()
    local fields = { "groupMode", "routeConfirmedOnly", "routeOnlyReady", "routeItem", "routeDrawMap",
        "routeAutoArrow", "routeRange", "routeMaxNodes", "routeLowStock", "routeTimeWindow", "speed", "zoneOnly" }
    local oldCfg = {}
    for _, field in ipairs(fields) do oldCfg[field] = cfg[field] end
    local oldTimers, oldMap, oldDistance, oldEnabled = GatherTimesDB[key], C_Map, GT.GetDistance, GT.IsEnabled
    local oldPrint, oldClearTomTom, oldTarget = GT.cprint, GT.UI.ClearTomTom, GT.routeTarget
    local ids = { 901001, 901002, 901003 }
    local oldSpawns = {}
    for _, sid in ipairs(ids) do oldSpawns[sid] = GT.spawnBySid[sid] end
    local ok, err = pcall(function()
        local spots = {
            { sid = ids[1], mapID = 85, x = 0.4, y = 0.4, hits = 6, lootTime = 900 },
            { sid = ids[2], mapID = 85, x = 0.5, y = 0.5, hits = 2, lootTime = 900 },
            { sid = ids[3], mapID = 85, x = 0.6, y = 0.6, hits = 7, lootTime = 900 },
        }
        for i, sp in ipairs(spots) do
            GT.spawnBySid[sp.sid] = sp
            spots[i] = { sid = sp.sid, mapID = 85, x = sp.x, y = sp.y, time = 900, _left = 0 }
        end
        GatherTimesDB[key] = spots
        C_Map = { GetBestMapForUnit = function() return 85 end }
        GT.GetDistance = function() return 20 end
        GT.IsEnabled = function() return true end
        GT.cprint = function() end
        GT.UI.ClearTomTom = function() end
        cfg.groupMode, cfg.routeConfirmedOnly, cfg.routeOnlyReady = false, true, true
        cfg.routeItem, cfg.routeDrawMap, cfg.routeAutoArrow = key, false, false
        cfg.routeRange, cfg.routeMaxNodes, cfg.routeLowStock = 500, 10, false
        cfg.routeTimeWindow, cfg.speed, cfg.zoneOnly = 600, 11, true

        GT.UI.RouteOptimizer:Plan()
        local guidance = GT.RouteOptimizerGuidance()
        assertTrue(guidance and guidance.total == 2,
            "confirmed-only route should omit the learning spot")
        cfg.routeConfirmedOnly = false
        GT.UI.RouteOptimizer:Plan()
        guidance = GT.RouteOptimizerGuidance()
        assertTrue(guidance and guidance.total == 3,
            "turning off the filter should restore all eligible spots")
        GT.UI.RouteOptimizer:Clear()
    end)
    for _, field in ipairs(fields) do cfg[field] = oldCfg[field] end
    GatherTimesDB[key], C_Map, GT.GetDistance, GT.IsEnabled = oldTimers, oldMap, oldDistance, oldEnabled
    GT.cprint, GT.UI.ClearTomTom, GT.routeTarget = oldPrint, oldClearTomTom, oldTarget
    for _, sid in ipairs(ids) do GT.spawnBySid[sid] = oldSpawns[sid] end
    assertTrue(ok, tostring(err))
end)

test("route line loop visits every stop once, merges close spots and does not cross itself", function()
    local points = {}
    for _, p in ipairs({ { 0, 0 }, { 500, 500 }, { 500, 0 }, { 0, 500 }, { 5, 5 } }) do
        points[#points + 1] = { x = p[1] / 1000, y = p[2] / 1000, wx = p[1], wy = p[2] }
    end
    local loop = GT.RouteLine.BuildLoop(points)
    assertTrue(#loop == 4, "the two spots 7 yd apart are one stop")
    local total = 0
    for i = 1, #loop do
        local a, b = loop[i], loop[i % #loop + 1]
        total = total + math.sqrt((a.wx - b.wx) ^ 2 + (a.wy - b.wy) ^ 2)
    end
    assertTrue(total < 2010, "loop should follow the square, got " .. total)
end)

test("route line work can yield in bounded chunks", function()
    local points = {}
    for i = 1, 600 do
        points[i] = { x = i / 600, y = 0.5, wx = i * 40, wy = 0 }
    end
    local work, resumes, result = 0, 0, nil
    local co = coroutine.create(function()
        return GT.RouteLine.BuildLoop(points, function()
            work = work + 1
            if work == 25 then work = 0; coroutine.yield() end
        end)
    end)
    repeat
        local ok, value = coroutine.resume(co)
        assertTrue(ok, tostring(value))
        if coroutine.status(co) == "dead" then result = value end
        resumes = resumes + 1
    until coroutine.status(co) == "dead"
    assertTrue(resumes > 2 and result and #result > 1, "long route work should yield and then finish")
end)

test("route line combines known spots from multiple selected resources", function()
    local cfg = GT.cfg()
    local first, second = GT.order[1], GT.order[2]
    local oldRouteItem, oldDraw, oldAuto = cfg.routeItem, cfg.routeDrawMap, cfg.routeAutoLine
    local oldHBD, oldSpawnsOnMap = GT.HBD, GT.SpawnsOnMap
    local oldGatherMate, oldFindSpawn, oldGetTime = GT.GatherMateSpots, GT.FindSpawn, GetTime
    local oldRequested, oldHidden = GT.RouteLine.autoRequested, GT.RouteLine.hidden
    local ok, err = pcall(function()
        cfg.routeItem, cfg.routeDrawMap, cfg.routeAutoLine = { [first] = true, [second] = true }, true, true
        GT.HBD = {
            GetWorldCoordinatesFromZone = function(_, x, y)
                return x * 1000, y * 1000, 1
            end,
        }
        GT.SpawnsOnMap = function(key)
            return key == first
                and { { x = 0.1, y = 0.1 }, { x = 0.2, y = 0.2 } }
                or { { x = 0.7, y = 0.7 }, { x = 0.8, y = 0.8 } }
        end
        GT.GatherMateSpots = function() return {} end
        GT.FindSpawn = function() return nil end
        GetTime = function() return 100 end

        assertTrue(GT.RouteLine.Keys()[1] == first and GT.RouteLine.Keys()[2] == second)
        assertTrue(GT.RouteLine.Key() == nil, "multiple resources do not resolve to one resource")
        GT.RouteLine.Hide()
        GT.RouteLine.Report()
        assertTrue(not GT.RouteLine.PathFor(85), "selecting resources alone should not build a route line")
        assertTrue(not GT.RouteLine.IsCalculating(), "selecting resources alone should not start route calculation")
        GT.RouteLine.Show()
        local path = GT.RouteLine.PathFor(85)
        assertTrue(path and path.spots == 4 and path.closed, "the loop should include both resources' known spots")
    end)
    cfg.routeItem, cfg.routeDrawMap, cfg.routeAutoLine = oldRouteItem, oldDraw, oldAuto
    GT.HBD, GT.SpawnsOnMap = oldHBD, oldSpawnsOnMap
    GT.GatherMateSpots, GT.FindSpawn, GetTime = oldGatherMate, oldFindSpawn, oldGetTime
    GT.RouteLine.autoRequested, GT.RouteLine.hidden = oldRequested, oldHidden
    assertTrue(ok, tostring(err))
end)

test("route resource choices include only nodes present on the current map", function()
    local first, second = GT.order[1], GT.order[2]
    local oldSpawnsOnMap, oldGatherMate = GT.SpawnsOnMap, GT.GatherMateSpots
    local ok, err = pcall(function()
        GT.SpawnsOnMap = function(key)
            return key == first and { { x = 0.1, y = 0.1 } } or {}
        end
        GT.GatherMateSpots = function(key)
            return key == second and { { x = 0.2, y = 0.2 } } or {}
        end
        local keys = GT.RouteLine.KeysOnMap(85)
        assertTrue(#keys == 2 and keys[1] == first and keys[2] == second,
            "the menu should include GatherTimes and GatherMate2 resources on this map")
        assertTrue(#GT.RouteLine.KeysOnMap(nil) == 0, "no zone should produce no specific resource choices")
    end)
    GT.SpawnsOnMap, GT.GatherMateSpots = oldSpawnsOnMap, oldGatherMate
    assertTrue(ok, tostring(err))
end)

test("route resource checkboxes can toggle an individual selection off", function()
    local cfg, key = GT.cfg(), GT.order[1]
    local oldSelection = cfg.routeItem
    cfg.routeItem = { [key] = true }
    local ok, err = pcall(function()
        assertTrue(GT.ToggleRouteResourceSelection(key), "the resource key should be accepted")
        assertTrue(cfg.routeItem[key] ~= true, "clicking a selected resource should remove it")
        GT.ToggleRouteResourceSelection(key)
        assertTrue(cfg.routeItem[key] == true, "clicking it again should select it")
    end)
    cfg.routeItem = oldSelection
    assertTrue(ok, tostring(err))
end)

test("large route lines build incrementally without blocking the caller", function()
    local cfg = GT.cfg()
    local first, second = GT.order[3], GT.order[4]
    local oldRouteItem, oldDraw, oldAuto = cfg.routeItem, cfg.routeDrawMap, cfg.routeAutoLine
    local oldHBD, oldSpawnsOnMap = GT.HBD, GT.SpawnsOnMap
    local oldGatherMate, oldFindSpawn, oldGetTime = GT.GatherMateSpots, GT.FindSpawn, GetTime
    local oldRequested, oldHidden = GT.RouteLine.autoRequested, GT.RouteLine.hidden
    local oldCreateFrame, oldMap, oldPrint = CreateFrame, C_Map, GT.cprint
    local ok, err = pcall(function()
        local function spots(offset)
            local out = {}
            for i = 1, 300 do out[i] = { x = offset + i / 1000, y = 0.5 } end
            return out
        end
        local byKey = { [first] = spots(0), [second] = spots(0.5) }
        cfg.routeItem, cfg.routeDrawMap, cfg.routeAutoLine = { [first] = true, [second] = true }, true, true
        GT.HBD = {
            GetWorldCoordinatesFromZone = function(_, x, y)
                return x * 1000, y * 1000, 1
            end,
        }
        GT.SpawnsOnMap = function(key) return byKey[key] or {} end
        GT.GatherMateSpots = function() return {} end
        GT.FindSpawn = function() return nil end
        GetTime = function() return 30000 end
        CreateFrame = function() end
        C_Map = { GetBestMapForUnit = function() return 85 end }
        local messages = {}
        GT.cprint = function(message) messages[#messages + 1] = message end

        GT.RouteLine.Show()
        GT.RouteLine.Report()
        assertTrue(GT.RouteLine.IsCalculating(), "the progress indicator should be active during route calculation")
        assertTrue(#messages == 0, "route reporting should wait for the background calculation")
        local path
        for _ = 1, 100 do
            path = GT.RouteLine.PathFor(85)
            if path then break end
        end
        assertTrue(path and path.spots == 600, "the route should include every selected resource spot")
        assertTrue(not GT.RouteLine.IsCalculating(), "the progress indicator should stop when the route is ready")
        assertTrue(#messages == 1 and messages[1]:find("600 known spots", 1, true),
            "the deferred route report should complete")
    end)
    cfg.routeItem, cfg.routeDrawMap, cfg.routeAutoLine = oldRouteItem, oldDraw, oldAuto
    GT.HBD, GT.SpawnsOnMap = oldHBD, oldSpawnsOnMap
    GT.GatherMateSpots, GT.FindSpawn, GetTime = oldGatherMate, oldFindSpawn, oldGetTime
    CreateFrame, C_Map, GT.cprint = oldCreateFrame, oldMap, oldPrint
    GT.RouteLine.autoRequested, GT.RouteLine.hidden = oldRequested, oldHidden
    assertTrue(ok, tostring(err))
end)

test("route line reads GatherMate2 nodes of the picked resource, with or without an import", function()
    local oldHerb, oldData, oldMine = GatherMate2HerbDB, GatherMateData2HerbDB, GatherMate2MineDB
    local oldTime, now = GetTime, 5000
    local ok, err = pcall(function()
        GetTime = function() return now end
        -- coord = x * 10000 * 1000000 + y * 10000 * 100 (424 = Gromsblood, 402 = Silverleaf)
        GatherMate2HerbDB = { [1448] = { [1000200000] = 424, [5000600000] = 424, [3000300000] = 402 } }
        GatherMateData2HerbDB = { [1449] = { [2000200000] = 424 } }
        local spots = GT.GatherMateSpots("gromsblood", 1448)
        assertTrue(#spots == 2, "only the Gromsblood nodes of this map")
        assertTrue(spots[1].x == 0.1 and spots[1].y == 0.2, "coordinates decoded")
        GatherMate2HerbDB[1448] = { [9000800000] = 424 }
        now = 5005
        assertTrue(#GT.GatherMateSpots("gromsblood", 1448) == 2, "cached spots should remain valid for the cache window")
        now = 5011
        local refreshed = GT.GatherMateSpots("gromsblood", 1448)
        assertTrue(#refreshed == 1 and refreshed[1].x == 0.9 and refreshed[1].y == 0.8,
            "expired spot data should be refreshed")
        assertTrue(#GT.GatherMateSpots("gromsblood", 1449) == 1, "GatherMate2_Data fills an empty zone")
        GatherMate2HerbDB[1451] = { [1000200000] = 424 }
        GatherMateData2HerbDB[1451] = { [1000200000] = 424, [7000700000] = 424 }
        assertTrue(#GT.GatherMateSpots("gromsblood", 1451) == 2, "own nodes must not hide the data nodes")
        assertTrue(#GT.GatherMateSpots("gromsblood", 1450) == 0)
        assertTrue(#GT.GatherMateSpots("swiftthistle", 1448) == 0, "no GatherMate2 node id")
    end)
    GatherMate2HerbDB, GatherMateData2HerbDB, GatherMate2MineDB, GetTime = oldHerb, oldData, oldMine, oldTime
    assertTrue(ok, tostring(err))
end)

test("route line segments are clipped to the minimap", function()
    local x1, y1, x2, y2 = GT.RouteLine.Clip(-100, 0, 100, 0, 50)
    assertTrue(x1 == -50 and x2 == 50 and y1 == 0 and y2 == 0)
    assertTrue(GT.RouteLine.Clip(-100, 60, 100, 60, 50) == nil)
    assertTrue(GT.RouteLine.Clip(40, 45, 45, 45, 50) == nil)
    assertTrue(GT.RouteLine.Clip(40, 45, 45, 45, 50, true) == 40)
    assertTrue(GT.RouteLine.Clip(-100, 60, 100, 60, 50, true) == nil)
end)

test("soft-interact coordinates refine spawn positions and invalidate cached groups", function()
    local key = "peacebloom"
    local cfg = GT.cfg()
    local oldList, oldSpawns = GatherTimesDB[key], GT.spawns[key]
    local oldSpawn, oldNext, oldRebuild = GT.spawnBySid[500], GatherTimesDB._spawnNext, GT.groupRebuild
    local oldStore, oldGroupMode = cfg.groupStore, cfg.groupMode
    local oldMap, oldLootFromNode, oldFindImported = C_Map, GT.LootFromNode, GT.FindNearestImported
    local oldGatherTarget = GT.GetGatherTargetPosition
    local oldFindSpawn, oldMergeSpawn, oldRegisterLoot = GT.FindSpawn, GT.MergeSpawn, GT.RegisterLoot
    local oldInterval, oldUpsert, oldYield, oldSave = GT.RecordInterval, GT.UpsertTimer, GT.RecordZoneYield, GT.SaveSession
    local oldSessionSpots, oldSessionSpotsForKey, oldLastLoot = GT.sessionGatheredSpots,
        GT.sessionGatheredSpots and GT.sessionGatheredSpots[key], GT.lastLootRec
    local oldCount = GT.stats.counts[key]
    local sp = { sid = 500, mapID = 85, x = 0.5, y = 0.5, hits = 1 }
    local ok, err = pcall(function()
        GatherTimesDB[key] = {}
        GT.spawns[key] = { sp }
        GT.spawnBySid[sp.sid] = sp
        GatherTimesDB._spawnNext = 501
        cfg.groupStore, cfg.groupMode = {}, false
        C_Map = {
            GetBestMapForUnit = function() return 85 end,
            GetPlayerMapPosition = function()
                return { GetXY = function() return 0.6, 0.5 end }
            end,
        }
        GT.GetGatherTargetPosition = function() return 85, 0.8, 0.7 end
        GT.LootFromNode = function() return true end
        GT.FindNearestImported = function() return nil end
        GT.FindSpawn = function() return sp end
        GT.MergeSpawn = function() sp.hits = sp.hits + 1; return sp end
        GT.RegisterLoot = function() end
        GT.RecordInterval = function() end
        GT.UpsertTimer = function() return {} end
        GT.RecordZoneYield = function() end
        GT.SaveSession = function() end
        GT.ResetLootDedup()

        local before = GT.ComputeGroups(key, 85)
        GT.HandleItem("Peacebloom", 2447, "loot", 1)
        assertTrue(cfg.groupStore["peacebloom:85"] == nil)
        local after = GT.ComputeGroups(key, 85)
        assertTrue(sp.x == 0.65 and sp.y == 0.6 and after ~= before)
    end)
    C_Map, GT.LootFromNode, GT.FindNearestImported = oldMap, oldLootFromNode, oldFindImported
    GT.GetGatherTargetPosition = oldGatherTarget
    GT.FindSpawn, GT.MergeSpawn, GT.RegisterLoot = oldFindSpawn, oldMergeSpawn, oldRegisterLoot
    GT.RecordInterval, GT.UpsertTimer, GT.RecordZoneYield, GT.SaveSession = oldInterval, oldUpsert, oldYield, oldSave
    GatherTimesDB[key], GT.spawns[key] = oldList, oldSpawns
    GT.spawnBySid[sp.sid] = oldSpawn
    GatherTimesDB._spawnNext, GT.groupRebuild = oldNext, oldRebuild
    cfg.groupStore, cfg.groupMode = oldStore, oldGroupMode
    GT.sessionGatheredSpots = oldSessionSpots
    if oldSessionSpots then oldSessionSpots[key] = oldSessionSpotsForKey end
    GT.lastLootRec = oldLastLoot
    GT.stats.counts[key] = oldCount
    GT.ResetLootDedup()
    collectgarbage("collect")
    assertTrue(ok, tostring(err))
end)

test("quarantined timer diagnostics omit realm names", function()
    local key = "peacebloom"
    local oldLists, oldDistance, oldEnabled, oldMap, oldReport = {}, GT.GetDistance, GT.IsEnabled, C_Map, GT.ReportError
    for _, nodeKey in ipairs(GT.order) do
        oldLists[nodeKey] = GatherTimesDB[nodeKey]
        GatherTimesDB[nodeKey] = {}
    end
    GT.ClearAllTimers()
    local node = { sid = 501, mapID = 85, x = 0.5, y = 0.5, time = GetServerTime(), realm = "PrivateRealm" }
    local ok, err = pcall(function()
        GatherTimesDB[key] = { node }
        GT.GetDistance = function() error("test quarantine") end
        GT.IsEnabled = function() return true end
        C_Map = { GetBestMapForUnit = function() return 85 end }
        GT.ReportError = function() end
        GT.RefreshTimers()
        local details = table.concat(GT.QuarantinedTimerDetails(), "\n")
        assertTrue(details:find("sid=501", 1, true) ~= nil, details)
        assertTrue(details:find("PrivateRealm", 1, true) == nil)
    end)
    for _, nodeKey in ipairs(GT.order) do GatherTimesDB[nodeKey] = oldLists[nodeKey] end
    GT.GetDistance, GT.IsEnabled, C_Map, GT.ReportError = oldDistance, oldEnabled, oldMap, oldReport
    node = nil
    collectgarbage("collect")
    assertTrue(ok, tostring(err))
end)

test("spot sharing accepts exports across item types", function()
    local oldSpawns = GT.spawns
    local ok, err = pcall(function()
        GT.spawns = {}
        for _, key in ipairs(GT.order) do GT.spawns[key] = {} end
        for i = 1, 3001 do
            local key = i <= 1501 and "peacebloom" or "copperore"
            GT.spawns[key][#GT.spawns[key] + 1] = {
                mapID = 85, x = (i % 1000) / 1000, y = math.floor(i / 1000) / 10,
            }
        end
        loadAddonFile(root .. "..\\GatherTimes_Share\\Share.lua")
        local text, count = GT.ExportSpots()
        local parsed, why = GT.ParseSpotText(text)
        assertTrue(count == 3001 and parsed and #parsed == count, tostring(why))
        GT.spawns.peacebloom = {}
        GT.spawns.copperore = {}
        for i = 1, 25000 do
            GT.spawns.peacebloom[i] = { mapID = 85, x = 1, y = 1 }
        end
        local tooLarge, largeCount = GT.ExportSpots()
        assertTrue(tooLarge == nil and largeCount == 25000)
    end)
    GT.spawns = oldSpawns
    assertTrue(ok, tostring(err))
end)

test("loot chat parser accepts localized-format link quantities", function()
    _G.LOOT_ITEM_SELF = "You receive loot: %s."
    _G.LOOT_ITEM_SELF_MULTIPLE = "You receive loot: %sx%d."
    GT.ResetLootPatterns()
    local name, itemID, qty = GT.ParseLootChat(
        "You receive loot: |cffffffff|Hitem:2447::::::::1:::::::|h[Peacebloom]|h|rx2.",
        nil)
    assertTrue(name == "Peacebloom")
    assertTrue(itemID == 2447)
    assertTrue(qty == 2)
end)

test("non-node gathering items are counted as other loot", function()
    local oldAdd, oldFromNode = GT.AddOtherLoot, GT.LootFromNode
    local recorded
    GT.AddOtherLoot = function(id, qty) recorded = { id, qty } end
    GT.LootFromNode = function() return false end
    GT.HandleItem("Peacebloom", 2447, "chat", 2)
    GT.AddOtherLoot, GT.LootFromNode = oldAdd, oldFromNode
    assertTrue(recorded and recorded[1] == 2447 and recorded[2] == 2)
end)

test("GatherMate2 imports reuse and hide their driver frame", function()
    local oldCreateFrame, oldLibStub, oldMap, oldPrint = CreateFrame, LibStub, C_Map, GT.cprint
    local oldHerb, oldMine = GatherMate2HerbDB, GatherMate2MineDB
    local frames = {}
    local function FakeFrame()
        local frame = { scripts = {}, shown = true }
        function frame:SetScript(name, fn) self.scripts[name] = fn end
        function frame:Show() self.shown = true end
        function frame:Hide() self.shown = false end
        frames[#frames + 1] = frame
        return frame
    end
    local ok, err = pcall(function()
        CreateFrame = FakeFrame
        GT.cprint = function() end
        LibStub = function(name)
            if name == "AceAddon-3.0" then
                return { GetAddon = function() return {} end }
            end
        end
        C_Map = { GetBestMapForUnit = function() return 85 end }
        GatherMate2HerbDB, GatherMate2MineDB = nil, nil
        for _ = 1, 2 do
            GT.ImportGatherMate2("all")
            assertTrue(GT.ImportRunning())
            local step = frames[1] and frames[1].scripts.OnUpdate
            assertTrue(type(step) == "function")
            step(frames[1])
            assertTrue(not GT.ImportRunning() and not frames[1].shown)
        end
        assertTrue(#frames == 1)
    end)
    CreateFrame, LibStub, C_Map = oldCreateFrame, oldLibStub, oldMap
    GT.cprint = oldPrint
    GatherMate2HerbDB, GatherMate2MineDB = oldHerb, oldMine
    assertTrue(ok, tostring(err))
end)

test("client flavor matrix resolves compat APIs", function()
    local profiles = {
        { name = "era", project = 2, main = 1, cata = 2 },
        { name = "tbc", project = 5, main = 1, cata = 2 },
        { name = "cata", project = 4, main = 1, cata = 2 },
        { name = "mists", project = 19, main = 1, cata = 2 },
        { name = "retail", project = 1, main = 1, cata = 2 },
    }
    _G.WOW_PROJECT_MAINLINE = 1
    _G.WOW_PROJECT_CLASSIC = 2
    _G.WOW_PROJECT_BURNING_CRUSADE_CLASSIC = 5
    _G.WOW_PROJECT_CATACLYSM_CLASSIC = 4
    _G.WOW_PROJECT_MISTS_CLASSIC = 19
    _G.WOW_PROJECT_CAMELOT = 99

    for _, profile in ipairs(profiles) do
        _G.WOW_PROJECT_ID = profile.project
        _G.C_Item = nil
        _G.GetItemCount = nil
        _G.GetItemInfo = nil
        _G.GetItemInfoInstant = nil
        loadfile(root .. "Core\\Compat.lua")("GatherTimes", GT)
        if profile.project ~= 1 and profile.project ~= 2
            and profile.project ~= 5 and profile.project ~= 4 and profile.project ~= 19 then
            assertTrue(false, "unknown matrix project")
        end
        assertTrue(GT.flavor ~= nil, profile.name .. " flavor missing")
    end

    _G.C_Item = {
        GetItemCount = function() return 7 end,
        GetItemInfo = function(id) return "Item " .. tostring(id) end,
        GetItemInfoInstant = function(id) return "Instant " .. tostring(id) end,
    }
    _G.GetItemCount = nil
    _G.GetItemInfo = nil
    _G.GetItemInfoInstant = nil
    _G.WOW_PROJECT_ID = 1
    loadfile(root .. "Core\\Compat.lua")("GatherTimes", GT)
    assertTrue(_G.GetItemCount() == 7)
    assertTrue(_G.GetItemInfo(2447) == "Item 2447")
    assertTrue(_G.GetItemInfoInstant(2447) == "Instant 2447")

    _G.C_Spell = { GetSpellName = function(id) return id == 2366 and "Herb Gathering" or nil end }
    assertTrue(_G.C_Spell.GetSpellName(2366) == "Herb Gathering")
end)

test("event driver ticks timers and only enables frame updates when needed", function()
    local oldCreateFrame, oldTimer, oldHUD = CreateFrame, C_Timer, GT.HUD
    local oldReady, oldRefresh = GT.ready, GT.RefreshTimers
    local oldClearFrames, oldStartup, oldSync = GT.ClearFrames, GT.Startup, GT.SyncHUDUpdate
    local frames, ticker
    local active, dragging, timerStep, refreshes, hudUpdates = false, false, 1, 0, 0
    local ok, err = pcall(function()
        frames = {}
        CreateFrame = function()
            local frame = { scripts = {} }
            function frame:RegisterEvent() end
            function frame:RegisterUnitEvent() end
            function frame:SetScript(name, fn) self.scripts[name] = fn end
            frames[#frames + 1] = frame
            return frame
        end
        C_Timer = {
            NewTicker = function(seconds, fn)
                ticker = { seconds = seconds, tick = fn }
                return ticker
            end,
        }
        GT.HUD = {
            IsActive = function() return active end,
            PerfTimerStep = function() return timerStep end,
            OnUpdate = function() hudUpdates = hudUpdates + 1 end,
            Tracking = { IsDragging = function() return dragging end },
        }
        GT.ready = true
        GT.RefreshTimers = function() refreshes = refreshes + 1 end
        loadAddonFile(root .. "Core\\Events.lua")

        assertTrue(ticker and ticker.seconds == 1, "timer loop should use a 1-second ticker")
        local frame = frames[1]
        assertTrue(frame and frame.scripts.OnUpdate == nil, "idle driver should not poll every frame")
        GT.SyncHUDUpdate()
        assertTrue(frame.scripts.OnUpdate == nil)
        active = true
        GT.SyncHUDUpdate()
        assertTrue(type(frame.scripts.OnUpdate) == "function", "active HUD should receive frame updates")
        frame.scripts.OnUpdate(frame, 0.1)
        assertTrue(hudUpdates == 1)
        active, dragging = false, true
        GT.SyncHUDUpdate()
        assertTrue(type(frame.scripts.OnUpdate) == "function", "idle tracking drag should receive frame updates")
        dragging = false
        GT.SyncHUDUpdate()
        assertTrue(frame.scripts.OnUpdate == nil, "driver should stop when no feature needs frame updates")

        timerStep = 2
        ticker.tick()
        assertTrue(refreshes == 0, "lowest HUD performance should defer alternate timer ticks")
        ticker.tick()
        assertTrue(refreshes == 1)
    end)
    CreateFrame, C_Timer, GT.HUD = oldCreateFrame, oldTimer, oldHUD
    GT.ready, GT.RefreshTimers = oldReady, oldRefresh
    GT.ClearFrames, GT.Startup, GT.SyncHUDUpdate = oldClearFrames, oldStartup, oldSync
    assertTrue(ok, tostring(err))
end)

test("random-name module loads when only group-name hiding is enabled", function()
    local oldSlash, oldModules, oldNames = SlashCmdList, GatherTimesDB._ui.modules, GatherTimesHUNDB
    local ok, err = pcall(function()
        SlashCmdList = {}
        GatherTimesDB._ui.modules = {}
        GatherTimesHUNDB = { hideAll = false, groupNames = true }
        loadAddonFile(root .. "Core\\Modules.lua")
        assertTrue(GT.ModuleWanted("names"))
        GatherTimesHUNDB.groupNames = false
        assertTrue(not GT.ModuleWanted("names"))
        GatherTimesHUNDB.hideAll = true
        assertTrue(GT.ModuleWanted("names"))
    end)
    SlashCmdList = oldSlash
    GatherTimesDB._ui.modules = oldModules
    GatherTimesHUNDB = oldNames
    assertTrue(ok, tostring(err))
end)

test("eagle module remains wanted when legacy Eagle Eye mode is enabled", function()
    local oldSlash, oldModules = SlashCmdList, GatherTimesDB._ui.modules
    local oldUnitClass, oldHUD = UnitClass, GT.HUD
    local ok, err = pcall(function()
        SlashCmdList = {}
        GatherTimesDB._ui.modules = {}
        UnitClass = function() return "Hunter", "HUNTER" end
        GT.HUD = { db = { eagleMap = false } }
        loadAddonFile(root .. "Core\\Modules.lua")
        assertTrue(GT.ModuleWanted("eagle"), "remote-view classes must load Eagle support even in legacy mode")
    end)
    SlashCmdList, GatherTimesDB._ui.modules = oldSlash, oldModules
    UnitClass, GT.HUD = oldUnitClass, oldHUD
    assertTrue(ok, tostring(err))
end)

test("hidden XP button still loads when a Hardcore character has a stamped goal", function()
    local oldSlash, oldModules = SlashCmdList, GatherTimesDB._ui.modules
    local oldName, oldRealm, oldCfg = UnitName, GT.RealmName, GT.cfg
    local ok, err = pcall(function()
        SlashCmdList = {}
        GatherTimesDB._ui.modules = {}
        UnitName = function(unit) if unit == "player" then return "Tester" end end
        GT.RealmName = function() return "ForeverRealm-Hardcore" end
        GT.cfg = function()
            return {
                miniShowXP = false,
                xpGoal = { ["Tester-ForeverRealm-Hardcore"] = { hero = { type = "level", value = 40 } } },
            }
        end
        loadAddonFile(root .. "Core\\Modules.lua")
        assertTrue(GT.ModuleWanted("xp"), "saved stamped XP goals must keep the XP module wanted")
    end)
    SlashCmdList, GatherTimesDB._ui.modules = oldSlash, oldModules
    UnitName, GT.RealmName, GT.cfg = oldName, oldRealm, oldCfg
    assertTrue(ok, tostring(err))
end)

test("privacy activation loads random-name module on demand", function()
    local oldCreateFrame, oldBag, oldNames = CreateFrame, _G.GTBagAPI, _G.GatherTimesNameDisguise
    local oldLoadModule, oldPrivacyOn = GT.LoadModule, GT.PrivacyOn
    local oldPrevious = GatherTimesDB.privacyNamesPrev
    local callback, enabled, loads, frame
    local ok, err = pcall(function()
        GatherTimesDB.privacyNamesPrev = nil
        _G.GatherTimesNameDisguise = nil
        CreateFrame = function()
            frame = {}
            function frame:RegisterEvent() end
            function frame:SetScript(name, fn) self[name] = fn end
            return frame
        end
        _G.GTBagAPI = {
            RegisterPrivacyCallback = function(fn) callback = fn end,
            IsPrivacyOn = function() return true end,
        }
        GT.LoadModule = function(key, quiet)
            assertTrue(key == "names" and quiet == true)
            loads = (loads or 0) + 1
            _G.GatherTimesNameDisguise = {
                IsEnabled = function() return enabled == true end,
                SetEnabled = function(value) enabled = value end,
            }
            return true
        end
        loadAddonFile(root .. "Core\\Privacy.lua")
        frame.OnEvent(frame, "PLAYER_LOGIN")
        assertTrue(type(callback) == "function", "privacy callback should be registered")
        assertTrue(loads == 1 and enabled == true, "privacy should load and enable Random Name")
        assertTrue(GatherTimesDB.privacyNamesPrev == 0, "the previous disguise state should be saved")
        callback(false)
        assertTrue(enabled == false and GatherTimesDB.privacyNamesPrev == nil,
            "turning privacy off should restore the prior disguise state")
    end)
    CreateFrame, _G.GTBagAPI, _G.GatherTimesNameDisguise = oldCreateFrame, oldBag, oldNames
    GT.LoadModule, GT.PrivacyOn = oldLoadModule, oldPrivacyOn
    GatherTimesDB.privacyNamesPrev = oldPrevious
    assertTrue(ok, tostring(err))
end)

test("wanted module load failures are recorded once without startup chat", function()
    local oldAddons, oldIsLoaded, oldLoad, oldCfg, oldSlash = C_AddOns, IsAddOnLoaded, LoadAddOn, GT.cfg, SlashCmdList
    local oldModules, oldReport = GatherTimesDB._ui.modules, GT.ReportError
    local reports = {}
    local ok, err = pcall(function()
        C_AddOns = {
            IsAddOnLoaded = function() return false end,
            LoadAddOn = function() return nil, "MISSING" end,
        }
        IsAddOnLoaded, LoadAddOn = nil, nil
        SlashCmdList = {}
        GatherTimesDB._ui.modules = { names = false, notifier = false, whisper = false, tips = false }
        GT.cfg = function() return { miniShowXP = true } end
        GT.ReportError = function(where, detail, quiet)
            reports[#reports + 1] = { where = where, detail = detail, quiet = quiet }
        end
        loadAddonFile(root .. "Core\\Modules.lua")
        GT.LoadWantedModules("early")
        assertTrue(#reports == 1, "the failed wanted module should be reported once")
        assertTrue(reports[1].where == "module xp")
        assertTrue(reports[1].detail:find("MISSING", 1, true) ~= nil)
        assertTrue(reports[1].quiet == true, "startup failure should be recorded without chat spam")
        GT.LoadWantedModules("early")
        assertTrue(#reports == 1, "a failed module must not be retried on every startup pass")
    end)
    C_AddOns, IsAddOnLoaded, LoadAddOn, GT.cfg, SlashCmdList = oldAddons, oldIsLoaded, oldLoad, oldCfg, oldSlash
    GatherTimesDB._ui.modules, GT.ReportError = oldModules, oldReport
    assertTrue(ok, tostring(err))
end)

test("notifier roster ticker follows its enabled setting", function()
    local oldGlobal, oldTimer, oldGuildInfo = _G.GatherTimesAddon, C_Timer, C_GuildInfo
    local oldCfg, oldTicker = GT.cfg, GT.rosterTicker
    local oldStart, oldStop = GT.StartGuildRosterTicker, GT.StopGuildRosterTicker
    local enabled, created, cancelled = false, 0, 0
    local delayed = {}
    local ok, err = pcall(function()
        _G.GatherTimesAddon = GT
        C_GuildInfo = { GuildRoster = function() end }
        C_Timer = {
            After = function(_, fn) delayed[#delayed + 1] = fn end,
            NewTicker = function()
                created = created + 1
                return { Cancel = function() cancelled = cancelled + 1 end }
            end,
        }
        GT.cfg = function() return { guildOnline = enabled } end
        GT.rosterTicker = nil
        loadAddonFile(root .. "..\\GatherTimes_Notifier\\GuildPopup.lua")

        delayed[1]()
        assertTrue(created == 0, "delayed startup must not start a disabled notifier")
        enabled = true
        GT.StartGuildRosterTicker()
        assertTrue(created == 1 and GT.rosterTicker ~= nil)
        enabled = false
        GT.StopGuildRosterTicker()
        assertTrue(cancelled == 1 and GT.rosterTicker == nil)
        GT.StartGuildRosterTicker()
        assertTrue(created == 1, "the ticker must stay stopped while the notifier is disabled")
    end)
    _G.GatherTimesAddon, C_Timer, C_GuildInfo = oldGlobal, oldTimer, oldGuildInfo
    GT.cfg, GT.rosterTicker = oldCfg, oldTicker
    GT.StartGuildRosterTicker, GT.StopGuildRosterTicker = oldStart, oldStop
    assertTrue(ok, tostring(err))
end)

test("quiet error reporting logs without printing", function()
    local oldCprint = GT.cprint
    local before, printed = #GT.errLog, false
    local ok, err = pcall(function()
        GT.cprint = function() printed = true end
        GT.ReportError("test module", "missing", true)
        assertTrue(#GT.errLog == before + 1, "quiet errors should remain in the debug report")
        assertTrue(not printed, "quiet errors should not print to chat")
    end)
    GT.cprint = oldCprint
    assertTrue(ok, tostring(err))
end)

test("configuration panels are built on first open and then reused", function()
    local oldCreateFrame = CreateFrame
    local builds, ok, err = 0
    local fake = {
        main = {},
        frameHeight = 400,
        panelBuilders = {
            Settings = function() builds = builds + 1 end,
            Minimize = function() builds = builds + 1 end,
        },
        buttonFrames = { Settings = {}, Minimize = {} },
    }
    fake.TR = function(text) return text end
    fake.CreateFlatFrame = function()
        local frame = { shown = true }
        function frame:SetPoint() end
        function frame:Hide() self.shown = false end
        function frame:Show() self.shown = true end
        function frame:IsShown() return self.shown end
        return frame
    end
    fake.CreateHeader = function()
        return { title = { SetText = function(self, text) self.text = text end } }
    end
    fake.Font = function()
        local font = { shown = true }
        function font:SetPoint() end
        function font:SetText() end
        function font:Hide() self.shown = false end
        function font:Show() self.shown = true end
        function font:SetWidth() end
        function font:SetJustifyH() end
        return font
    end
    fake.SetButtonActive = function(_, button, active) button.active = active end
    local chunk, loadErr = loadfile(root .. "UI\\Panels.lua")
    assertTrue(chunk ~= nil, loadErr)
    ok, err = pcall(function()
        CreateFrame = function()
            return { SetPoint = function() end }
        end
        chunk("GatherTimes", fake)
        assertTrue(next(fake.panels) == nil, "panels should not be allocated before opening")
        fake:ShowPanel("Settings")
        local settings = fake.panels.Settings
        assertTrue(settings and settings:IsShown() and builds == 1)
        assertTrue(fake.buttonFrames.Settings.active)
        fake:ShowPanel("Settings")
        assertTrue(not settings:IsShown() and builds == 1, "second click should close without rebuilding")
        fake:ShowPanel("Settings")
        assertTrue(settings:IsShown() and builds == 1, "reopening should reuse the panel")
        fake:ShowPanel("Minimize")
        assertTrue(fake.panels.Minimize.header.title.text == "Panel Settings")
        assertTrue(builds == 2)
    end)
    CreateFrame = oldCreateFrame
    assertTrue(ok, tostring(err))
end)

test("locale tables load and audit safely", function()
    local localeFiles = {
        "deDE.lua", "frFR.lua", "itIT.lua", "koKR.lua", "jaJP.lua",
        "ruRU.lua", "zhCN.lua", "ptBR.lua", "esES.lua", "idID.lua", "suID.lua",
    }
    for _, file in ipairs(localeFiles) do
        local ok, err = pcall(loadAddonFile, root .. "Locales\\" .. file)
        assertTrue(ok, file .. ": " .. tostring(err))
    end
    local audit = GT.LocaleAudit()
    assertTrue(type(audit) == "table")
    local coverage = GT.CoverageStats()
    assertTrue(type(coverage) == "table" and #coverage == #GT.LANGS)
    for _, row in ipairs(coverage) do
        assertTrue(row.total > 0 and row.coverage >= 0 and row.coverage <= 100)
    end
end)

test("auction scan search returns matching item names and last-scan prices", function()
    local oldCreateFrame, oldTooltip, oldItemTooltip = CreateFrame, GameTooltip, ItemRefTooltip
    local oldUIParent = UIParent
    local oldProcessor, oldEnum, oldAuctionFrame, oldItemAPI = TooltipDataProcessor, Enum, AuctionFrame, C_Item
    local oldTimer, oldQuery, oldCanQuery = C_Timer, QueryAuctionItems, CanSendAuctionQuery
    local oldAuctionCount, oldAuctionInfo, oldAuctionClose = GetNumAuctionItems, GetAuctionItemInfo, AuctionFrameCloseButton
    local oldProfiler = debugprofilestop
    local oldPrices = GatherTimesDB.ahPrices
    local oldScanPrice, oldScanSearch, oldAddScanPrice = GT.ScanPrice, GT.ScanSearch, GT.AddScanPrice
    local oldPrint = GT.cprint
    local ok, err = pcall(function()
        local frames = {}
        local profile, auctionReads = 0, 0
        CreateFrame = function()
            local frame = { scripts = {} }
            function frame:Hide() self.shown = false end
            function frame:Show() self.shown = true end
            function frame:SetScript(name, fn) self.scripts[name] = fn end
            function frame:RegisterEvent() end
            function frame:SetSize() end
            function frame:SetPoint(...) self.point = { ... } end
            function frame:ClearAllPoints() self.point = nil end
            function frame:SetFrameStrata() end
            function frame:CreateFontString()
                return {
                    SetText = function() end,
                    SetPoint = function() end,
                    ClearAllPoints = function() end,
                    SetJustifyH = function() end,
                }
            end
            function frame:SetText(text) self.text = text end
            function frame:Enable() end
            function frame:Disable() end
            function frame:Show() self.shown = true end
            function frame:Hide() self.shown = false end
            frames[#frames + 1] = frame
            return frame
        end
        GameTooltip = { HookScript = function() end }
        ItemRefTooltip, TooltipDataProcessor, Enum, AuctionFrame = nil, nil, nil, nil
            UIParent = {}
        AuctionFrame = {
                IsShown = function() return true end,
            CreateFontString = function()
                return {
                    SetText = function() end,
                    SetPoint = function() end,
                    SetJustifyH = function() end,
                }
            end,
        }
        AuctionFrameCloseButton = nil
        C_Timer = nil
        CanSendAuctionQuery = function() return true, true end
        QueryAuctionItems = function() end
        GetNumAuctionItems = function() return 125 end
        debugprofilestop = function() return profile end
        GetAuctionItemInfo = function(_, index)
            profile = profile + 0.1
            auctionReads = auctionReads + 1
            if index == 1 then
                return "Wool Cloth", nil, 2, nil, nil, nil, nil, nil, nil, 500,
                    nil, nil, nil, nil, nil, nil, 303, true
            end
            return "Wool Cloth", nil, 1, nil, nil, nil, nil, nil, nil, 200,
                nil, nil, nil, nil, nil, nil, 303, true
        end
        GT.cprint = function() end
        C_Item = { GetItemNameByID = function(id) return id == 303 and "Wool Cloth" end }
        local realm = GT.RealmName()
        GatherTimesDB.ahPrices = {
            [realm] = {
                t = 900,
                p = { [101] = 900, [202] = 250, [303] = 700 },
                names = { [101] = "Linen Cloth", [202] = "Heavy Linen Bandage" },
            },
        }
        for i = 1, 10 do
            GatherTimesDB.ahPrices["Old Realm " .. i] = { t = i, lastFullScan = i, p = {}, names = {} }
        end
        loadAddonFile(root .. "Gathering\\AuctionScan.lua")

        local rows, count = GT.ScanSearch("linen", 1)
        assertTrue(count == 2 and #rows == 1, "the result count should include matches beyond the display limit")
        assertTrue(rows[1].id == 202 and rows[1].name == "Heavy Linen Bandage")
        assertTrue(rows[1].price == 250 and rows[1].t == 900, "rows should carry last-scan unit price and time")

        rows, count = GT.ScanSearch("heavy bandage", 10)
        assertTrue(count == 1 and rows[1].id == 202, "every search word should match the item name")
        rows, count = GT.ScanSearch("wool", 10)
        assertTrue(count == 1 and rows[1].name == "Wool Cloth", "uncached legacy names should use the item API")
        assertTrue(GatherTimesDB.ahPrices[realm].names[303] == "Wool Cloth", "resolved legacy names should be cached")
        rows, count = GT.ScanSearch("  ", 10)
        assertTrue(count == 0 and #rows == 0, "blank searches should not list the whole scan")

        local eventFrame, button
        for _, frame in ipairs(frames) do
            if frame.scripts.OnEvent then eventFrame = frame end
            if frame.scripts.OnClick then button = frame end
        end
        assertTrue(eventFrame, "the auction event frame should be installed")
        eventFrame.scripts.OnEvent(eventFrame, "AUCTION_HOUSE_SHOW")
        assertTrue(button and button.scripts.OnClick, "the GT Scan button should be built")
        button.scripts.OnClick(button)
        eventFrame.scripts.OnEvent(eventFrame, "AUCTION_ITEM_LIST_UPDATE")
        assertTrue(frames[1].scripts.OnUpdate, "auction results should be processed")
        frames[1].scripts.OnUpdate(frames[1])
        assertTrue(auctionReads == 50, "auction work should stop at the time budget instead of running the whole batch")
        local slices = 0
        while frames[1].scripts.OnUpdate and slices < 10 do
            frames[1].scripts.OnUpdate(frames[1])
            slices = slices + 1
        end
        assertTrue(frames[1].scripts.OnUpdate == nil, "the remaining results should finish across later frames")
        local scan = GatherTimesDB.ahPrices[realm]
        assertTrue(scan.names[303] == "Wool Cloth", "full scans should persist item names with prices")
        assertTrue(scan.sellers == nil, "full scans should no longer persist seller names")
        local realmCount = 0
        for _ in pairs(GatherTimesDB.ahPrices) do realmCount = realmCount + 1 end
        assertTrue(realmCount == 8 and not GatherTimesDB.ahPrices["Old Realm 1"],
            "finishing a scan should prune old realm snapshots immediately")
        rows, count = GT.ScanSearch("wool", 10)
        assertTrue(count == 1 and rows[1].price == 200,
            "search should return the cheapest listing's price")
    end)
    CreateFrame, GameTooltip, ItemRefTooltip = oldCreateFrame, oldTooltip, oldItemTooltip
    UIParent = oldUIParent
    TooltipDataProcessor, Enum, AuctionFrame, C_Item = oldProcessor, oldEnum, oldAuctionFrame, oldItemAPI
    C_Timer, QueryAuctionItems, CanSendAuctionQuery = oldTimer, oldQuery, oldCanQuery
    GetNumAuctionItems, GetAuctionItemInfo, AuctionFrameCloseButton = oldAuctionCount, oldAuctionInfo, oldAuctionClose
    debugprofilestop = oldProfiler
    GatherTimesDB.ahPrices = oldPrices
    GT.ScanPrice, GT.ScanSearch, GT.AddScanPrice = oldScanPrice, oldScanSearch, oldAddScanPrice
    GT.cprint = oldPrint
    assertTrue(ok, tostring(err))
end)

test("auction scan button and full scan work with the modern auction house API", function()
    local oldCreateFrame, oldTooltip, oldProcessor, oldEnum = CreateFrame, GameTooltip, TooltipDataProcessor, Enum
    local oldUIParent = UIParent
    local oldAHFrame, oldAuctionFrame, oldClose = AuctionHouseFrame, AuctionFrame, AuctionHouseFrameCloseButton
    local oldAuctionAPI, oldPrices = C_AuctionHouse, GatherTimesDB.ahPrices
    local oldQuery, oldAuctionCount, oldAuctionInfo, oldAuctionLink =
        QueryAuctionItems, GetNumAuctionItems, GetAuctionItemInfo, GetAuctionItemLink
    local oldTimer, oldPrint, oldReport = C_Timer, GT.cprint, GT.ReportError
    local oldScanPrice, oldScanSearch, oldAddScanPrice = GT.ScanPrice, GT.ScanSearch, GT.AddScanPrice
    local ok, err = pcall(function()
        local frames, replicated, ready, reject, cleared = {}, false, false, false, 0
        CreateFrame = function(_, _, parent)
            local frame = { scripts = {}, parent = parent }
            function frame:Hide() self.shown = false end
            function frame:Show() self.shown = true end
            function frame:SetScript(name, fn) self.scripts[name] = fn end
            function frame:RegisterEvent() end
            function frame:SetSize() end
            function frame:SetPoint(...) self.point = { ... } end
            function frame:ClearAllPoints() self.point = nil end
            function frame:SetFrameStrata() end
            function frame:CreateFontString()
                return {
                    SetText = function() end,
                    SetPoint = function() end,
                    ClearAllPoints = function() end,
                    SetJustifyH = function() end,
                }
            end
            function frame:SetText(text) self.text = text end
            function frame:Enable() end
            function frame:Disable() end
            function frame:Show() self.shown = true end
            function frame:Hide() self.shown = false end
            frames[#frames + 1] = frame
            return frame
        end
        GameTooltip = { HookScript = function() end }
        UIParent = {}
        TooltipDataProcessor, Enum = nil, nil
        AuctionFrame, AuctionFrameCloseButton, AuctionHouseFrameCloseButton, AuctionHouseFrame = nil, nil, nil, nil
        local auctionHouseFrame = {
            IsShown = function() return true end,
            CreateFontString = function()
                return {
                    SetText = function() end,
                    SetPoint = function() end,
                    SetJustifyH = function() end,
                }
            end,
        }
        C_Timer = nil
        QueryAuctionItems, GetNumAuctionItems, GetAuctionItemInfo, GetAuctionItemLink = nil, nil, nil, nil
        C_AuctionHouse = {
            IsThrottledMessageSystemReady = function() return ready end,
            ClearBrowseResults = function() cleared = cleared + 1 end,
            ReplicateItems = function()
                if reject then return false end
                replicated = true
            end,
            GetNumReplicateItems = function() return 2 end,
            GetReplicateItemInfo = function(index)
                if index == 0 then
                    return "Runecloth", nil, 2, nil, nil, nil, nil, nil, nil, 40000,
                        nil, nil, nil, nil, nil, nil, 300
                end
                return "Runecloth", nil, 1, nil, nil, nil, nil, nil, nil, 15000,
                    nil, nil, nil, nil, nil, nil, 300
            end,
            GetReplicateItemLink = function() return "|Hitem:300::::::::|h[Runecloth]|h" end,
        }
        GatherTimesDB.ahPrices = {}
        GT.cprint = function() end
        GT.ReportError = function() end
        loadAddonFile(root .. "Gathering\\AuctionScan.lua")
        local eventFrame
        for _, frame in ipairs(frames) do
            if frame.scripts.OnEvent then eventFrame = frame end
        end
        assertTrue(eventFrame, "the auction event frame should be installed")
        AuctionHouseFrame = auctionHouseFrame
        eventFrame.scripts.OnEvent(eventFrame, "ADDON_LOADED", "Blizzard_AuctionHouse")
        local button
        for _, frame in ipairs(frames) do
            if frame.scripts.OnClick then button = frame end
        end
        assertTrue(button and button.scripts.OnClick, "the GT Scan button should be built")
        assertTrue(button.parent == UIParent, "the button should remain visible independently of AH frame parenting")
        assertTrue(button.point and button.point[2] == AuctionHouseFrame,
            "the button should anchor to the late-loaded auction house")
        button.scripts.OnClick(button)
        assertTrue(not replicated, "a busy auction-house throttle should prevent a request")
        assertTrue(not GatherTimesDB.ahPrices[GT.RealmName()],
            "a throttled request must not consume the saved scan cooldown")
        ready = true
        reject = true
        button.scripts.OnClick(button)
        assertTrue(not GatherTimesDB.ahPrices[GT.RealmName()],
            "a rejected request must not consume the saved scan cooldown")
        reject = false
        button.scripts.OnClick(button)
        assertTrue(replicated, "the modern full-scan API should be requested")
        eventFrame.scripts.OnEvent(eventFrame, "REPLICATE_ITEM_LIST_UPDATE")
        assertTrue(frames[1].scripts.OnUpdate, "replicated results should be processed")
        frames[1].scripts.OnUpdate(frames[1])
        local scan = GatherTimesDB.ahPrices[GT.RealmName()]
        assertTrue(scan and scan.p[300] == 15000, "the cheapest replicated unit price should be saved")
        assertTrue(scan.names[300] == "Runecloth", "replicated item names should be saved")
        eventFrame.scripts.OnEvent(eventFrame, "AUCTION_HOUSE_CLOSED")
        assertTrue(cleared >= 1, "auction browse result caches should be cleared when the scan stops")
    end)
    CreateFrame, GameTooltip, TooltipDataProcessor, Enum = oldCreateFrame, oldTooltip, oldProcessor, oldEnum
    UIParent = oldUIParent
    AuctionHouseFrame, AuctionFrame, AuctionHouseFrameCloseButton = oldAHFrame, oldAuctionFrame, oldClose
    C_AuctionHouse, GatherTimesDB.ahPrices = oldAuctionAPI, oldPrices
    QueryAuctionItems, GetNumAuctionItems = oldQuery, oldAuctionCount
    GetAuctionItemInfo, GetAuctionItemLink = oldAuctionInfo, oldAuctionLink
    C_Timer, GT.cprint, GT.ReportError = oldTimer, oldPrint, oldReport
    GT.ScanPrice, GT.ScanSearch, GT.AddScanPrice = oldScanPrice, oldScanSearch, oldAddScanPrice
    assertTrue(ok, tostring(err))
end)

test("Mini XP uses the session rate until a full rolling window is available", function()
    local oldCreateFrame, oldTimer, oldGetTime, oldTime = CreateFrame, C_Timer, GetTime, time
    local oldUnitXP, oldUnitXPMax, oldUnitLevel = UnitXP, UnitXPMax, UnitLevel
    local oldMaxLevel, oldAtMax, oldUnitName = GetMaxPlayerLevel, IsPlayerAtEffectiveMaxLevel, UnitName
    local oldRealm, oldClass, oldExists, oldDead = GetRealmName, UnitClass, UnitExists, UnitIsDead
    local oldExhaustion, oldZone, oldRealZone = GetXPExhaustion, GetZoneText, GetRealZoneText
    local oldCfg, oldXP, oldBar = GT.cfg, GT.MiniXP, GT.bar
    local oldAddon = _G.GatherTimesAddon
    local ok, err = pcall(function()
        local now, frames = 1000, {}
        CreateFrame = function()
            local f = { scripts = {} }
            function f:RegisterEvent() end
            function f:SetScript(name, fn) self.scripts[name] = fn end
            frames[#frames + 1] = f
            return f
        end
        C_Timer = {
            After = function() end,
            NewTicker = function() return {} end,
        }
        GetTime = function() return now end
        time = function() return 1000 end
        UnitXP = function() return 500 end
        UnitXPMax = function() return 1000 end
        UnitLevel = function() return 10 end
        GetMaxPlayerLevel = function() return 60 end
        IsPlayerAtEffectiveMaxLevel = function() return false end
        UnitName = function(unit) return unit == "player" and "Tester" end
        GetRealmName = function() return "Test Realm" end
        UnitClass = function() return "Mage", "MAGE" end
        UnitExists = function() return false end
        UnitIsDead = function() return false end
        GetXPExhaustion = function() return 0 end
        GetZoneText = function() return "Test Zone" end
        GetRealZoneText = function() return "Test Zone" end
        _G.GatherTimesAddon = GT
        GT.cfg = function()
            return {
                miniXPIdle = false, miniXPRate = true, miniXPHero = false,
                miniXPRested = false, miniXPGold = false, miniXPPet = false,
                miniXPLevelIn = false,
                xpLive = {
                    ["Tester-Test Realm"] = { t = 1000, dur = 3600, xp = 36000 },
                },
            }
        end
        GT.bar = nil
        loadAddonFile(root .. "..\\GatherTimes_XP\\MiniXP.lua")
        assertTrue(frames[1] and frames[1].scripts.OnEvent, "Mini XP should install its event frame")
        frames[1].scripts.OnEvent(frames[1], "PLAYER_ENTERING_WORLD")
        now = 1040
        local line = GT.MiniXP.LineText()
        assertTrue(line:find("35.6k XP/hr", 1, true) ~= nil,
            "a restored session should not report zero before the rolling window is established: " .. line)
    end)
    CreateFrame, C_Timer, GetTime, time = oldCreateFrame, oldTimer, oldGetTime, oldTime
    UnitXP, UnitXPMax, UnitLevel = oldUnitXP, oldUnitXPMax, oldUnitLevel
    GetMaxPlayerLevel, IsPlayerAtEffectiveMaxLevel, UnitName = oldMaxLevel, oldAtMax, oldUnitName
    GetRealmName, UnitClass, UnitExists, UnitIsDead = oldRealm, oldClass, oldExists, oldDead
    GetXPExhaustion, GetZoneText, GetRealZoneText = oldExhaustion, oldZone, oldRealZone
    GT.cfg, GT.MiniXP, GT.bar = oldCfg, oldXP, oldBar
    _G.GatherTimesAddon = oldAddon
    assertTrue(ok, tostring(err))
end)

test("unit tooltip timer stops tracking when another tooltip replaces the unit", function()
    local oldCreateFrame, oldTooltip, oldUIParent, oldWorldFrame = CreateFrame, GameTooltip, UIParent, WorldFrame
    local oldUnitGUID, oldGetTime, oldCfg = UnitGUID, GetTime, GT.cfg
    local oldModuleEnabled = GT.ModuleEnabled
    local oldSlash, oldCommands = SLASH_GTTIPS1, SlashCmdList
    local oldAddon = _G.GatherTimesAddon
    local ok, err = pcall(function()
        local now, watcher, unitHandler, owner, unit, shown, mouseoverGuid = 1000
        local moduleEnabled = true
        UIParent, WorldFrame = {}, {}
        local itemOwner = {}
        CreateFrame = function()
            watcher = { scripts = {} }
            function watcher:SetScript(name, fn) self.scripts[name] = fn end
            function watcher:Hide() self.shown = false end
            function watcher:Show() self.shown = true end
            return watcher
        end
        GameTooltip = { hooks = {} }
        function GameTooltip:HookScript(name, fn) self.hooks[name] = fn end
        function GameTooltip:GetOwner() return owner end
        function GameTooltip:GetUnit() return "Creature", unit end
        function GameTooltip:IsShown() return shown end
        function GameTooltip:Hide()
            shown = false
            if self.hooks.OnHide then self.hooks.OnHide() end
        end
        UnitGUID = function(token)
            assertTrue(type(token) == "string", "UnitGUID must receive a unit token")
            if token == "mouseover" then return mouseoverGuid end
            return token == "target" and "unit-guid" or nil
        end
        GetTime = function() return now end
        GT.cfg = function() return { tipSecs = 1 } end
        GT.ModuleEnabled = function(key) return key ~= "tips" or moduleEnabled end
        _G.GatherTimesAddon = GT
        SlashCmdList = {}
        loadAddonFile(root .. "..\\GTTips\\GTTips.lua")
        unit = "mouseover"
        owner, shown = WorldFrame, true
        unitHandler = GameTooltip.hooks.OnTooltipSetUnit
        assertTrue(type(unitHandler) == "function" and watcher.scripts.OnUpdate)
        unitHandler(GameTooltip)
        moduleEnabled = false
        watcher.scripts.OnUpdate(watcher, 0.1)
        assertTrue(shown and not watcher.shown, "disabling the module must stop an active watcher without hiding the tooltip")
        moduleEnabled = true

        owner, unit = itemOwner, nil
        watcher.scripts.OnUpdate(watcher, 0.1)
        now = 1002
        watcher.scripts.OnUpdate(watcher, 0.1)
        assertTrue(shown, "the timer must not hide a different tooltip")

        owner, unit, shown, mouseoverGuid = WorldFrame, "mouseover", true, "unit-guid"
        now = 2000
        unitHandler(GameTooltip)
        unit, mouseoverGuid = nil, nil
        watcher.scripts.OnUpdate(watcher, 0.1)
        now = 2000.9
        watcher.scripts.OnUpdate(watcher, 0.1)
        assertTrue(shown, "the unit tooltip should stay visible for its configured delay")
        now = 2001.1
        watcher.scripts.OnUpdate(watcher, 0.1)
        assertTrue(not shown, "the unit tooltip should hide after its configured delay")
    end)
    CreateFrame, GameTooltip, UIParent, WorldFrame = oldCreateFrame, oldTooltip, oldUIParent, oldWorldFrame
    UnitGUID, GetTime, GT.cfg = oldUnitGUID, oldGetTime, oldCfg
    GT.ModuleEnabled = oldModuleEnabled
    SLASH_GTTIPS1, SlashCmdList = oldSlash, oldCommands
    _G.GatherTimesAddon = oldAddon
    assertTrue(ok, tostring(err))
end)

test("Eagle view fallback is cleared when entering the world", function()
    local oldHUD, oldAddon, oldClass = GT.HUD, _G.GatherTimesAddon, UnitClass
    local oldChannel, oldTime, oldTimer, oldAuras = UnitChannelInfo, GetTime, C_Timer, C_UnitAuras
    local ok, err = pcall(function()
        local now = 1000
        GT.HUD = {
            S = { active = false },
            I = {},
            db = {},
            EAGLE_SIZE_STEPS = { 1, 1.5, 0.65 },
            Clamp = function(value, min, max) return math.max(min, math.min(max, value)) end,
            CheckAutoGather = function() end,
            Tracking = { Refresh = function() end },
        }
        _G.GatherTimesAddon = GT
        UnitClass = function() return "Hunter", "HUNTER" end
        UnitChannelInfo = function() return nil end
        GetTime = function() return now end
        C_UnitAuras = nil
        C_Timer = { After = function() end }
        loadAddonFile(root .. "..\\GatherTimes_Eagle\\HUDEagle.lua")
        GT.HUD.EagleCheck = function() end
        loadAddonFile(root .. "HUD\\HUDLifecycle.lua")
        GT.HUD.EagleCast(6197)
        assertTrue(GT.HUD.EagleEyeActive(), "the cast fallback should recognize a remote view")
        GT.HUD.OnEvent("PLAYER_ENTERING_WORLD", false, false)
        assertTrue(not GT.HUD.EagleEyeActive(),
            "a loading-screen transition must not leave the remote-view fallback active")
    end)
    GT.HUD, _G.GatherTimesAddon = oldHUD, oldAddon
    UnitClass, UnitChannelInfo, GetTime, C_Timer, C_UnitAuras = oldClass, oldChannel, oldTime, oldTimer, oldAuras
    assertTrue(ok, tostring(err))
end)

test("ready-node circles remain visible inside the HUD ring", function()
    local oldHUD, oldCreateFrame, oldCol, oldDistance = GT.HUD, CreateFrame, GT.Col, GT.GetDistance
    local oldIsShown, oldIsEnabled = GT.IsShown, GT.IsEnabled
    local ok, err = pcall(function()
        local active = true
        local driver = { scripts = {} }
        function driver:SetScript(name, fn) self.scripts[name] = fn end
        CreateFrame = function() return driver end
        GT.HUD = {
            db = { nodeDots = false, ringUnit = "yd", ringYd = 100 },
            IsActive = function() return active end,
            PerfLevel = function() return 0 end,
            TrackedKinds = function() return {} end,
        }
        GT.Col = function() return { 0, 1, 0 } end
        GT.GetDistance = function() return 5 end
        loadAddonFile(root .. "HUD\\HUDPins.lua")

        local frame = { textures = {} }
        function frame:CreateTexture()
            local tex = { points = {} }
            function tex:SetTexture(texture) self.texture = texture end
            function tex:SetSize(width, height) self.width, self.height = width, height end
            function tex:SetAlpha(alpha) self.alpha = alpha end
            function tex:SetPoint(...) self.points[#self.points + 1] = { ... } end
            function tex:SetVertexColor(r, g, b, a) self.color = { r, g, b, a } end
            function tex:SetDrawLayer(layer, sublevel) self.layer, self.sublevel = layer, sublevel end
            function tex:Show() self.shown = true end
            function tex:Hide() self.shown = false end
            self.textures[#self.textures + 1] = tex
            return tex
        end
        local ring = GT.HUD.NodeDotCreate(frame)
        assertTrue(ring.points[1][1] == "CENTER" and ring.points[1][2] == frame
            and ring.points[1][3] == "CENTER" and ring.points[1][4] == 0 and ring.points[1][5] == 0,
            "pulse ring should use the pin-frame center")
        GT.HUD.SetPulseDebug(true)
        GT.HUD.NodeDotSet(frame, true, {}, "peacebloom")
        local marker = frame._gtPulseDebug
        assertTrue(marker and marker.horizontal.shown and marker.vertical.shown,
            "debug crosshair should be visible for an active pin even when pulses are disabled")
        for _, tex in ipairs({ marker.horizontal, marker.vertical }) do
            local point = tex.points[1]
            assertTrue(point[1] == "CENTER" and point[2] == frame and point[3] == "CENTER"
                and point[4] == 0 and point[5] == 0,
                "debug crosshair should share the pulse pin-center anchor")
        end
        driver.scripts.OnUpdate(driver, 0.05)
        assertTrue(ring.shown and ring.width > 0 and ring.alpha > 0,
            "ready nodes should keep a static circle when pulses are disabled")
        local staticSize, staticAlpha = ring.width, ring.alpha
        driver.scripts.OnUpdate(driver, 0.05)
        assertTrue(ring.width == staticSize and ring.alpha == staticAlpha,
            "the disabled pulse should not animate the static circle")
        active = false
        GT.HUD.RefreshPulseDebug()
        driver.scripts.OnUpdate(driver, 0.05)
        assertTrue(not marker.horizontal.shown and not marker.vertical.shown,
            "debug crosshairs should hide while the HUD is inactive")
        assertTrue(not ring.shown, "the static circle should hide while the HUD is inactive")
        active = true
        GT.HUD.RefreshPulseDebug()
        driver.scripts.OnUpdate(driver, 0.05)
        assertTrue(marker.horizontal.shown and marker.vertical.shown,
            "debug crosshairs should return when the HUD is active")
        assertTrue(ring.shown, "the static circle should return with the active HUD")
        GT.HUD.db.nodeDots = true
        driver.scripts.OnUpdate(driver, 0.1)
        assertTrue(ring.shown and ring.alpha ~= staticAlpha, "enabling the option should animate the ready-node pulse")
        GT.HUD.db.nodeDots = false
        driver.scripts.OnUpdate(driver, 0.05)
        assertTrue(ring.shown and ring.width == staticSize and ring.alpha == staticAlpha,
            "disabling the option should restore the static circle")
        GT.HUD.db.nodeDotShow = false
        driver.scripts.OnUpdate(driver, 0.05)
        assertTrue(not ring.shown, "hiding ready-node circles should hide the static marker")
        GT.HUD.db.nodeDotShow = true
        driver.scripts.OnUpdate(driver, 0.05)
        assertTrue(ring.shown, "ready-node circles should return when shown again")
        GT.IsShown = function() return false end
        GT.IsEnabled = function() return true end
        GT.HUD.db.nodeDotsAll = false
        driver.scripts.OnUpdate(driver, 0.3)
        assertTrue(not ring.shown, "the default marker scope should follow the current selection")
        GT.HUD.db.nodeDotsAll = true
        driver.scripts.OnUpdate(driver, 0.05)
        assertTrue(ring.shown, "the all-items scope should include enabled items outside the selection")
        GT.HUD.SetPulseDebug(false)
        assertTrue(not marker.horizontal.shown and not marker.vertical.shown,
            "debug crosshairs should hide when disabled")
        GT.HUD.SetPulseDebug(true)
        GT.HUD.NodeDotSet(frame, false)
        assertTrue(not marker.horizontal.shown and not marker.vertical.shown,
            "debug crosshairs should hide when the node is no longer ready")
    end)
    GT.HUD, CreateFrame, GT.Col, GT.GetDistance = oldHUD, oldCreateFrame, oldCol, oldDistance
    GT.IsShown, GT.IsEnabled = oldIsShown, oldIsEnabled
    assertTrue(ok, tostring(err))
end)

test("skill routes filter skill-ups and normal routes support multiple resources", function()
    local herbs, ores = {}, {}
    for _, k in ipairs(GT.order) do
        local def = GT.nodes[k]
        if def.kind == "herb" then herbs[#herbs + 1] = k elseif def.kind == "ore" then ores[#ores + 1] = k end
    end
    assertTrue(#herbs >= 2 and #ores >= 1, "need two herbs and one ore to test the skill route")
    local hGreen, hGrey, oOrange = herbs[1], herbs[2], ores[1]
    local bands = { [hGreen] = "green", [hGrey] = "grey", [oOrange] = "orange" }
    local cfg = GT.cfg()
    local fields = { "routeConfirmedOnly", "routeOnlyReady", "routeItem", "routeDrawMap", "routeAutoArrow",
        "routeRange", "routeMaxNodes", "routeLowStock", "routeTimeWindow", "speed", "groupMode" }
    local oldCfg = {}
    for _, field in ipairs(fields) do oldCfg[field] = cfg[field] end
    local keys = { hGreen, hGrey, oOrange }
    local oldTimers = {}
    for _, k in ipairs(keys) do oldTimers[k] = GatherTimesDB[k] end
    local oldMap, oldDistance, oldEnabled, oldColor = C_Map, GT.GetDistance, GT.IsEnabled, GT.SkillColor
    local oldPrint, oldClearTomTom = GT.cprint, GT.UI.ClearTomTom
    local ok, err = pcall(function()
        local function spot(key, sid, x, y)
            return { sid = sid, mapID = 85, x = x, y = y, time = 900, _left = 0 }
        end
        GatherTimesDB[hGreen] = { spot(hGreen, 902001, 0.4, 0.4), spot(hGreen, 902002, 0.5, 0.5) }
        GatherTimesDB[hGrey] = { spot(hGrey, 902003, 0.6, 0.6) }
        GatherTimesDB[oOrange] = { spot(oOrange, 902004, 0.7, 0.7), spot(oOrange, 902005, 0.8, 0.8) }
        C_Map = { GetBestMapForUnit = function() return 85 end }
        GT.GetDistance = function() return 20 end
        GT.IsEnabled = function() return true end
        GT.SkillColor = function(key) return 0, 1, 0, bands[key] or "unknown" end
        GT.cprint = function() end
        GT.UI.ClearTomTom = function() end
        cfg.routeConfirmedOnly, cfg.routeOnlyReady = false, true
        cfg.routeItem, cfg.routeDrawMap, cfg.routeAutoArrow = "all", false, false
        cfg.routeRange, cfg.routeMaxNodes, cfg.routeLowStock = 500, 10, false
        cfg.routeTimeWindow, cfg.speed, cfg.groupMode = 600, 11, false

        -- Herbalism: the green herb spots only; the grey herb and the ore are left out
        GT.UI.RouteOptimizer:Plan({ skillProfession = "Herbalism" })
        local guidance = GT.RouteOptimizerGuidance()
        assertTrue(guidance and guidance.total == 2, "herbalism skill route should keep the two green spots only")

        -- Mining: only the orange ore spots
        GT.UI.RouteOptimizer:Plan({ skillProfession = "Mining" })
        guidance = GT.RouteOptimizerGuidance()
        assertTrue(guidance and guidance.total == 2, "mining skill route should keep the two orange ore spots only")

        -- a normal route can combine selected resources and omit other resources
        cfg.routeItem = { [hGreen] = true, [oOrange] = true }
        GT.UI.RouteOptimizer:Plan()
        guidance = GT.RouteOptimizerGuidance()
        assertTrue(guidance and guidance.total == 4, "a multi-resource route should include only its selected items")
        GT.UI.RouteOptimizer:Clear()
    end)
    for _, field in ipairs(fields) do cfg[field] = oldCfg[field] end
    for _, k in ipairs(keys) do GatherTimesDB[k] = oldTimers[k] end
    C_Map, GT.GetDistance, GT.IsEnabled, GT.SkillColor = oldMap, oldDistance, oldEnabled, oldColor
    GT.cprint, GT.UI.ClearTomTom = oldPrint, oldClearTomTom
    assertTrue(ok, tostring(err))
end)

if failures > 0 then
    os.exit(1)
else
    io.write("All GatherTimes tests passed\n")
end

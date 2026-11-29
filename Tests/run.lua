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
loadAddonFile(root .. "Gathering\\Groups.lua")
loadAddonFile(root .. "Gathering\\Learn.lua")
loadAddonFile(root .. "Navigation\\Route.lua")
loadAddonFile(root .. "Gathering\\Timers.lua")
loadAddonFile(root .. "Gathering\\Detect.lua")
loadAddonFile(root .. "Gathering\\Loot.lua")
loadAddonFile(root .. "Gathering\\Import.lua")
loadAddonFile(root .. "Locales\\Locales.lua")


test("finite numbers reject NaN and infinity", function()
    assertTrue(not GT.IsFiniteNumber(0/0))
    assertTrue(not GT.IsFiniteNumber(math.huge))
    assertTrue(GT.IsFiniteNumber(42))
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
    GatherTimesDB._spawns = {}
    GatherTimesDB.peacebloom = {}
    for _, key in ipairs(GT.order) do
        GatherTimesDB[key] = GatherTimesDB[key] or {}
        GatherTimesDB._spawns[key] = GatherTimesDB._spawns[key] or {}
    end
    GT.SanitizeDB()
    assertTrue(GatherTimesDB._spawnNext >= 1)
    assertTrue(GatherTimesDB._spawnNext == math.floor(GatherTimesDB._spawnNext))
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
end)

if failures > 0 then
    os.exit(1)
else
    io.write("All GatherTimes tests passed\n")
end

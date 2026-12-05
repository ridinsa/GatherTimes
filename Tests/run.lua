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

test("spawn coordinate refinement invalidates cached groups", function()
    local key = "peacebloom"
    local cfg = GT.cfg()
    local oldList, oldSpawns = GatherTimesDB[key], GT.spawns[key]
    local oldSpawn, oldNext, oldRebuild = GT.spawnBySid[500], GatherTimesDB._spawnNext, GT.groupRebuild
    local oldStore, oldGroupMode = cfg.groupStore, cfg.groupMode
    local oldMap, oldLootFromNode, oldFindImported = C_Map, GT.LootFromNode, GT.FindNearestImported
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
        assertTrue(sp.x == 0.55 and after ~= before)
    end)
    C_Map, GT.LootFromNode, GT.FindNearestImported = oldMap, oldLootFromNode, oldFindImported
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

if failures > 0 then
    os.exit(1)
else
    io.write("All GatherTimes tests passed\n")
end

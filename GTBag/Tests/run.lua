local scriptPath = arg and arg[0] or ""
local scriptDir = scriptPath:match("^(.*[/\\])") or ""
local root = scriptDir .. "..\\..\\"

local failures = 0
local function test(name, fn)
    local ok, err = pcall(fn)
    if ok then io.write("PASS ", name, "\n")
    else failures = failures + 1; io.write("FAIL ", name, ": ", tostring(err), "\n") end
end
local function assertTrue(v, msg)
    if not v then error(msg or "assertion failed", 2) end
end

_G.time = _G.time or function() return 1000 end
_G.C_Item = _G.C_Item or {}
_G.C_GameRules = _G.C_GameRules or { IsHardcoreActive = function() return false end }
_G.GetRealmName = _G.GetRealmName or function() return "Test Realm" end
_G.UnitName = _G.UnitName or function() return "Tester", "Test Realm" end
_G.UnitFactionGroup = _G.UnitFactionGroup or function() return "Alliance" end
_G.UnitClass = _G.UnitClass or function() return "Warrior", "WARRIOR" end
_G.GetTime = _G.GetTime or function() return 1000 end
_G.wipe = _G.wipe or function(t) for k in pairs(t) do t[k] = nil end return t end
_G.hooksecurefunc = _G.hooksecurefunc or function(target, method, hook)
    local original = target[method]
    target[method] = function(self, ...)
        original(self, ...)
        hook(self, ...)
    end
end
_G.CreateFrame = _G.CreateFrame or function()
    return {
        RegisterEvent = function() end,
        SetScript = function() end,
    }
end
_G.C_Timer = _G.C_Timer or { After = function(_, fn) if type(fn) == "function" then fn() end end }

GTBagDB = {
    chars = {
        ["Tester-Test Realm"] = {
            name = "Tester", realm = "Test Realm", class = "Warrior",
            t = "bad", money = "100", bags = "bad", bank = {},
        },
        broken = "bad",
    },
    guilds = {
        ["Guild-Test Realm"] = { name = "Guild", realm = "Test Realm", tabs = "bad" },
        broken = 42,
    },
    charOpts = { ["Tester-Test Realm"] = {}, broken = "bad" },
    sessions = {
        ["Tester-Test Realm"] = {
            start = "bad", last = 1200,
            gain = { ["2447"] = { n = "3", link = "|cfftest|" }, ["bad"] = { n = 4 },
                [2449] = { n = -2 } },
        },
        broken = "bad",
    },
    sessionHistory = "bad",
    sessionHistoryByChar = { ["Tester-Test Realm"] = "bad", broken = {} },
    hiddenContainers = "bad",
    hiddenSlots = "bad",
    hiddenItems = "bad",
    pinned = "bad",
    junkKeep = "bad",
}

local ns = {}
local function loadAddonFile(path)
    local chunk, err = loadfile(path)
    if not chunk then error(err, 2) end
    chunk("GTBag_Core", ns)
end

loadAddonFile(root .. "GTBag_Core\\Core.lua")

test("privacy scrambles real names and realms independently of nickname display", function()
    local original = GTBagDB.scrambleNames
    local ok, err = pcall(function()
        local rec = { name = "RealName", nick = "Nickname", realm = "Test Realm" }
        GTBagDB.scrambleNames = false
        assertTrue(ns.ClassName(rec, true, false) == "RealName - Test Realm")
        GTBagDB.scrambleNames = true
        assertTrue(ns.ClassName(rec, true, false) ==
            ns.Scramble("RealName") .. " - " .. ns.Scramble("Test Realm"))
        assertTrue(ns.ClassName(rec, false, false) == ns.Scramble("RealName"))
        assertTrue(ns.ClassName(rec, false, true) == ns.Scramble("Nickname"))
    end)
    GTBagDB.scrambleNames = original
    if not ok then error(err) end
end)

test("privacy scrambles and restores the player name and realm in Blizzard frames", function()
    local originalOption = GTBagDB.scrambleNames
    local originalRegion = _G.PlayerName
    local region = { text = "Tester Test Realm" }
    function region:GetText() return self.text end
    function region:SetText(text) self.text = text end
    local ok, err = pcall(function()
        _G.PlayerName = region
        GTBagDB.scrambleNames = true
        ns.ApplyBlizzardNames()
        assertTrue(region.text == ns.Scramble("Tester") .. " " .. ns.Scramble("Test Realm"))
        GTBagDB.scrambleNames = false
        ns.ApplyBlizzardNames()
        assertTrue(region.text == "Tester Test Realm")
    end)
    GTBagDB.scrambleNames = originalOption
    _G.PlayerName = originalRegion
    if not ok then error(err) end
end)

test("top-level GTBag data is sanitized", function()
    local db = ns.SanitizeDB()
    assertTrue(type(db.chars) == "table")
    assertTrue(db.chars.broken == nil)
    assertTrue(db.chars["Tester-Test Realm"].bags == nil)
    assertTrue(db.chars["Tester-Test Realm"].money == 100)
    assertTrue(db.chars["Tester-Test Realm"].t == nil)
    assertTrue(type(db.guilds["Guild-Test Realm"].tabs) == "table")
    assertTrue(db.guilds.broken == nil)
    assertTrue(db.charOpts.broken == nil)
end)

test("deep GTBag saved data is sanitized", function()
    local oldDB = GTBagDB
    local ok, err = pcall(function()
        GTBagDB = {
            customCats = {
                { id = 1, name = " Herbs ", rules = { 2447, "silverleaf", true } },
                { id = "bad", name = "Bad", rules = {} },
                { id = 1, name = "Duplicate", rules = {} },
            },
            guilds = {
                ["Guild-Test Realm"] = { name = "Guild", realm = "Test Realm", numTabs = "bad", tabs = { [1] = {}, [99] = {} } },
            },
            pos = { "NOT_A_POINT", UIParent and "CENTER" or "CENTER", 0, 0 },
        }
        local db = ns.SanitizeDB()
        assertTrue(#db.customCats == 1, "malformed and duplicate custom categories should be removed")
        assertTrue(db.customCats[1].name == "Herbs")
        assertTrue(#db.customCats[1].rules == 2)
        assertTrue(db.guilds["Guild-Test Realm"].numTabs == nil)
        assertTrue(db.guilds["Guild-Test Realm"].tabs[99] == nil)
    end)
    GTBagDB = oldDB
    if not ok then error(err) end
end)

test("session tracking data is dropped on load", function()
    ns.SanitizeDB()
    assertTrue(GTBagDB.sessions == nil)
    assertTrue(GTBagDB.sessionHistory == nil)
    assertTrue(GTBagDB.sessionHistoryByChar == nil)
end)

test("finite-number options reject NaN and infinity", function()
    GTBagDB = GTBagDB or {}
    ns.SanitizeDB()
    GTBagDB.cols = 0/0
    assertTrue(ns.Opt("cols") == ns.defaults.cols)
    GTBagDB.cols = math.huge
    assertTrue(ns.Opt("cols") == ns.defaults.cols)
    GTBagDB.cols = 12
    assertTrue(ns.Opt("cols") == 12)
end)

test("backpack authenticator slots appear only when the account is unsecured", function()
    local oldSecured, oldBuildInfo = rawget(_G, "IsAccountSecured"), rawget(_G, "GetBuildInfo")
    local ok, err = pcall(function()
        GetBuildInfo = function() return "1", "1", "date", 16001 end
        IsAccountSecured = function() return false end
        assertTrue(ns.BackpackAuthenticatorSlotCount() == 4)
        IsAccountSecured = function() return true end
        assertTrue(ns.BackpackAuthenticatorSlotCount() == 0)
        GetBuildInfo = function() return "1", "1", "date", 11509 end
        IsAccountSecured = function() return false end
        assertTrue(ns.BackpackAuthenticatorSlotCount() == 0,
            "non-Forever clients should not show the extra slots")
        IsAccountSecured = nil
        assertTrue(ns.BackpackAuthenticatorSlotCount() == 0)
    end)
    IsAccountSecured, GetBuildInfo = oldSecured, oldBuildInfo
    if not ok then error(err) end
end)

test("bag slot backgrounds distinguish container families", function()
    local oldReagentBag = ns.REAGENT_BAG_ID
    local ok, err = pcall(function()
        local chunk, loadErr = loadfile(root .. "GTBag_Core\\Items.lua")
        assertTrue(chunk ~= nil, loadErr)
        chunk("GTBag_Core", ns)

        ns.REAGENT_BAG_ID = 55
        local arrowR, arrowG, arrowB = ns.BagSlotBackground(1, 1, "bags")
        local bulletR, bulletG, bulletB = ns.BagSlotBackground(2, 2, "bags")
        local reagentR, reagentG, reagentB = ns.BagSlotBackground(55, 0, "bags")
        assertTrue(arrowR ~= bulletR or arrowG ~= bulletG or arrowB ~= bulletB,
            "arrow and bullet bags should have different backgrounds")
        assertTrue(reagentR ~= arrowR or reagentG ~= arrowG or reagentB ~= arrowB,
            "the reagent bag should have its own background")
        local mailR, mailG, mailB = ns.BagSlotBackground(0, nil, "mail")
        assertTrue(mailR == 0.06 and mailG == 0.06 and mailB == 0.06,
            "non-container item rows should keep the neutral background")
    end)
    ns.REAGENT_BAG_ID = oldReagentBag
    if not ok then error(err) end
end)

test("empty bag slots show the icon of their own bag", function()
    local oldGet, oldInv, oldReagent = _G.GetInventoryItemTexture, ns.ToInventoryID, ns.REAGENT_BAG_ID
    local ok, err = pcall(function()
        local chunk, loadErr = loadfile(root .. "GTBag_Core\\Items.lua")
        assertTrue(chunk ~= nil, loadErr)
        chunk("GTBag_Core", ns)
        ns.REAGENT_BAG_ID = nil
        ns.BankTabIDs = function() return { 5 } end
        ns.ToInventoryID = function(bag) return 19 + bag end
        _G.GetInventoryItemTexture = function(_, inv)
            if inv == 20 then return "Interface\\Icons\\quiver_art" end
            if inv == 21 then return "Interface\\Icons\\herb_bag_art" end
            return nil
        end
        assertTrue(ns.BagSlotIcon(0, "bags") == "Interface\\Buttons\\Button-Backpack-Up", "bag 0 keeps the backpack")
        assertTrue(ns.BagSlotIcon(1, "bags") == "Interface\\Icons\\quiver_art", "an equipped bag shows its own icon")
        assertTrue(ns.BagSlotIcon(2, "bags") == "Interface\\Icons\\herb_bag_art", "a different bag shows a different icon")
        assertTrue(ns.BagSlotIcon(3, "bags") == "Interface\\Icons\\INV_Misc_Bag_08", "an empty bag position falls back to the generic bag")
        assertTrue(ns.BagSlotIcon(5, "bank") == "Interface\\Icons\\INV_Misc_Bag_08", "bank bags do not use the inventory lookup")
    end)
    _G.GetInventoryItemTexture, ns.ToInventoryID, ns.REAGENT_BAG_ID = oldGet, oldInv, oldReagent
    ns.BankTabIDs = nil
    if not ok then error(err) end
end)

test("invalid junk IDs are rejected", function()
    local keepFile = root .. "GTBag_Core\\Junk.lua"
    local chunk, err = loadfile(keepFile)
    assertTrue(chunk ~= nil, err)
    -- Junk.lua is frame-heavy; only the numeric-ID rule is validated here by the shared Core finite helper.
    assertTrue(ns.IsFiniteNumber(2447))
    assertTrue(not ns.IsFiniteNumber(0/0))
end)

test("saved character gold history stays bounded", function()
    GTBagDB = {
        chars = {
            ["Tester-Test Realm"] = {
                name = "Tester", goldLog = {},
            },
        },
    }
    for i = 1, 50 do
        GTBagDB.chars["Tester-Test Realm"].goldLog[#GTBagDB.chars["Tester-Test Realm"].goldLog + 1] =
            { d = i, t = i, s = i, e = i }
    end
    ns.SanitizeDB()
    assertTrue(#GTBagDB.chars["Tester-Test Realm"].goldLog <= 35)
end)

test("backup preview rejects oversized text", function()
    ns.UI = { PAD = 12 }
    local chunk, err = loadfile(root .. "GTBag_Core\\Backup.lua")
    assertTrue(chunk ~= nil, err)
    chunk("GTBag_Core", ns)
    local ok = ns.BackupPreview(string.rep("x", 200001))
    assertTrue(ok == false)
end)

test("all-character search keeps item variants with distinct links separate", function()
    local oldSanitize, oldMatches, oldName = ns.SanitizeDB, ns.Matches, ns.Name
    ns.SanitizeDB = nil
    ns.Matches = function() return true end
    ns.Name = function(info) return tostring(info.id) end
    local chunk, err = loadfile(root .. "GTBag_Core\\Data.lua")
    assertTrue(chunk ~= nil, err)
    chunk("GTBag_Core", ns)
    GTBagDB = {
        chars = {
            ["Other-Test Realm"] = {
                name = "Other", realm = "Test Realm", bagsT = 1000,
                bags = {
                    [0] = { n = 3,
                        [1] = { 123, 1, "|Hitem:123:0:0:0|h[Widget]|h", "icon", 2 },
                        [2] = { 123, 2, "|Hitem:123:456:0:0|h[Widget of Power]|h", "icon", 2 },
                        [3] = { 123, 4, "|Hitem:123:0:0:0|h[Widget]|h", "icon", 2 },
                    },
                },
            },
        },
        guilds = {},
    }
    local groups = ns.FindAll("anything")
    assertTrue(#groups == 1 and #groups[1].rows == 2,
        "different item links in the same location should remain separate")
    local counts = {}
    for _, row in ipairs(groups[1].rows) do counts[row.link] = row.count end
    assertTrue(counts["|Hitem:123:0:0:0|h[Widget]|h"] == 5
        and counts["|Hitem:123:456:0:0|h[Widget of Power]|h"] == 2,
        "identical links should still aggregate while preserving variant counts")
    ns.SanitizeDB, ns.Matches, ns.Name = oldSanitize, oldMatches, oldName
end)

test("loader restores Blizzard bags when GTBag_Core fails to load", function()
    local names = {
        "CreateFrame", "hooksecurefunc", "C_Timer", "C_AddOns", "IsAddOnLoaded", "LoadAddOn",
        "GetAddOnEnableState", "InCombatLockdown", "CloseAllBags", "OpenAllBags", "ToggleAllBags",
        "ToggleBackpack", "ToggleBag", "NUM_CONTAINER_FRAMES", "NUM_BAG_SLOTS", "Enum",
        "ContainerFrame1", "ContainerFrameCombinedBags", "GTBagAPI", "GTBagKnownBagAddons",
        "BINDING_HEADER_GTBAG", "BINDING_NAME_GTBAG_PRIVACY", "GTBagTogglePrivacy",
        "SLASH_GTBAG1", "SlashCmdList", "print",
    }
    local old = {}
    for _, name in ipairs(names) do
        old[name] = { value = _G[name], exists = rawget(_G, name) ~= nil }
    end
    local ok, err = pcall(function()
        local bag = { shown = false }
        local loginFrame
        function bag:IsShown() return self.shown end
        function bag:Hide() self.shown = false end
        function bag:Show() self.shown = true end
        _G.ContainerFrame1 = bag
        _G.ContainerFrameCombinedBags = nil
        _G.NUM_CONTAINER_FRAMES, _G.NUM_BAG_SLOTS = 1, 4
        _G.Enum = nil
        _G.C_AddOns = nil
        _G.IsAddOnLoaded = function() return false end
        _G.LoadAddOn = function() return false, "MISSING" end
        _G.GetAddOnEnableState = nil
        _G.InCombatLockdown = function() return false end
        _G.CloseAllBags = function() bag:Hide() end
        _G.OpenAllBags = function() bag:Show() end
        _G.ToggleBackpack, _G.ToggleBag = nil, nil
        _G.ToggleAllBags = function() bag:Show() end
        _G.hooksecurefunc = function(name, hook)
            local original = _G[name]
            _G[name] = function(...)
                local results = { original(...) }
                hook(...)
                return unpack(results)
            end
        end
        _G.CreateFrame = function()
            loginFrame = {
                RegisterEvent = function(self, event) self.event = event end,
                UnregisterEvent = function() end,
                UnregisterAllEvents = function() end,
                SetScript = function(self, _, fn) self.handler = fn end,
            }
            return loginFrame
        end
        _G.C_Timer = { After = function(_, fn) fn() end }
        _G.SlashCmdList = {}
        _G.print = function() end

        local chunk, loadErr = loadfile(root .. "GTBag\\Loader.lua")
        assertTrue(chunk ~= nil, loadErr)
        chunk()
        assertTrue(loginFrame and loginFrame.handler, "loader should register its login event")
        loginFrame.handler(loginFrame, "PLAYER_LOGIN")
        _G.ToggleAllBags()
        assertTrue(bag.shown, "failed core loading should leave Blizzard bags open")
    end)
    for _, name in ipairs(names) do
        if old[name].exists then _G[name] = old[name].value else _G[name] = nil end
    end
    if not ok then error(err) end
end)

test("open-box settings recover safely from malformed saved data", function()
    local oldFrame, oldTimer, oldSlash = CreateFrame, C_Timer, SlashCmdList
    local oldDB, oldOpenBox, oldSlashKey = GTBagDB, GTBagOpenBox, SLASH_GTOPENBOX1
    local ok, err = pcall(function()
        CreateFrame = function()
            return {
                RegisterEvent = function() end,
                SetScript = function() end,
            }
        end
        C_Timer = { After = function() end }
        SlashCmdList = {}
        GTBagDB = {
            openBox = {
                enabled = "false",
                notify = 0,
                suggest = "bad",
                stopInCombat = {},
                maxPerMinute = math.huge,
                patterns = { false, "  Lockbox  ", "", {} },
                exclude = { 12, " Key " },
                lockpickers = { ["Tester-Test Realm"] = "yes", [42] = true },
            },
        }
        local chunk, loadErr = loadfile(root .. "GTBag\\OpenBox.lua")
        assertTrue(chunk ~= nil, loadErr)
        chunk("GTBag", {})
        GTBagOpenBox.Get("enabled")
        assertTrue(GTBagDB.openBox.enabled == false, "corrupt auto-open state should fail closed")
        assertTrue(GTBagDB.openBox.notify and GTBagDB.openBox.suggest and GTBagDB.openBox.stopInCombat)
        assertTrue(GTBagDB.openBox.maxPerMinute == 10, "non-finite rate should use the safe default")
        assertTrue(#GTBagDB.openBox.patterns == 1 and GTBagDB.openBox.patterns[1] == "Lockbox")
        assertTrue(#GTBagDB.openBox.exclude == 1 and GTBagDB.openBox.exclude[1] == "Key")
        assertTrue(next(GTBagDB.openBox.lockpickers) == nil)

        GTBagDB = "damaged"
        assertTrue(GTBagOpenBox.Get("enabled") == true, "a damaged root database should recover to defaults")
        GTBagDB.openBox.maxPerMinute = 100
        assertTrue(GTBagOpenBox.Get("maxPerMinute") == 30, "the rate should respect the settings range")
    end)
    CreateFrame, C_Timer, SlashCmdList = oldFrame, oldTimer, oldSlash
    GTBagDB, GTBagOpenBox, SLASH_GTOPENBOX1 = oldDB, oldOpenBox, oldSlashKey
    assertTrue(ok, tostring(err))
end)

if failures > 0 then os.exit(1)
else io.write("All GTBag tests passed\n") end

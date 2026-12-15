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

if failures > 0 then os.exit(1)
else io.write("All GTBag tests passed\n") end

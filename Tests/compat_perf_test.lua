-- Tests for Core/CompatCheck.lua and Core/Perf.lua. Run from the Tests folder with: lua compat_perf_test.lua
-- They need only standard Lua; game functions are replaced by small fakes.
local scriptDir = (arg and arg[0] and arg[0]:match("^(.*)[/\\][^/\\]*$")) or "."
local root = os.getenv("GT_ROOT") or (scriptDir .. "/..")
local failures, passes = 0, 0
local function test(name, fn)
    local ok, err = pcall(fn)
    if ok then passes = passes + 1; print("PASS " .. name)
    else failures = failures + 1; print("FAIL " .. name .. ": " .. tostring(err)) end
end
local function eq(a, b, msg) if a ~= b then error((msg or "") .. " expected " .. tostring(b) .. " got " .. tostring(a), 2) end end
local function has(list, value)
    for _, v in ipairs(list) do if v == value then return true end end
    return false
end

local function loadModule(file, GT)
    local chunk, err = loadfile(root .. "/Core/" .. file)
    assert(chunk, err)
    chunk("GatherTimes", GT)
end

-- a fake client that has every required and optional name
local function FullEnv(CompatCheck)
    local env = {}
    local function add(alternatives)
        local first = alternatives[1]
        local ns, key = first:match("^([%w_]+)%.([%w_]+)$")
        if ns then
            env[ns] = env[ns] or {}
            env[ns][key] = function() end
        else
            env[first] = function() end
        end
    end
    for _, e in ipairs(CompatCheck.REQUIRED_APIS) do add(e) end
    for _, e in ipairs(CompatCheck.OPTIONAL_APIS) do add(e) end
    return env
end

test("compat: a client with every name reports nothing missing", function()
    local GT = {}
    loadModule("CompatCheck.lua", GT)
    local CC = GT.CompatCheck
    local r = CC.Scan(FullEnv(CC), function() return true end)
    eq(#r.missingRequired, 0); eq(#r.missingOptional, 0)
    eq(r.requiredProblems, 0); eq(r.optionalProblems, 0)
    eq(r.eventsChecked, true)
    local lines = CC.Lines(r, "retail")
    eq(lines[2], "Everything GatherTimes uses is present.")
end)

test("compat: a missing required API is reported by name", function()
    local GT = {}
    loadModule("CompatCheck.lua", GT)
    local CC = GT.CompatCheck
    local env = FullEnv(CC)
    env.C_Timer.NewTicker = nil
    local r = CC.Scan(env, nil)
    eq(has(r.missingRequired, "C_Timer.NewTicker"), true)
    eq(r.requiredProblems, 1)
    eq(r.eventsChecked, false)
end)

test("compat: legacy map globals do not satisfy the required C_Map namespace", function()
    local GT = {}
    loadModule("CompatCheck.lua", GT)
    local CC = GT.CompatCheck
    local env = FullEnv(CC)
    env.C_Map = nil
    env.GetBestMapForUnit = function() end
    env.GetPlayerMapPosition = function() end
    local r = CC.Scan(env, nil)
    eq(has(r.missingRequired, "C_Map.GetBestMapForUnit"), true)
    eq(has(r.missingRequired, "C_Map.GetPlayerMapPosition"), true)
end)

test("compat: a name with alternatives is satisfied by the older global", function()
    local GT = {}
    loadModule("CompatCheck.lua", GT)
    local CC = GT.CompatCheck
    local env = FullEnv(CC)
    env.C_Item = nil
    env.GetItemInfo = function() end
    local r = CC.Scan(env, nil)
    eq(has(r.missingRequired, "C_Item.GetItemInfo or GetItemInfo"), false)
end)

test("compat: a name with no alternative present is reported with all of them", function()
    local GT = {}
    loadModule("CompatCheck.lua", GT)
    local CC = GT.CompatCheck
    local env = FullEnv(CC)
    env.C_Item = nil
    env.GetItemInfo = nil
    local r = CC.Scan(env, nil)
    eq(has(r.missingRequired, "C_Item.GetItemInfo or GetItemInfo"), true)
end)

test("compat: events rejected by the client are split into required and optional", function()
    local GT = {}
    loadModule("CompatCheck.lua", GT)
    local CC = GT.CompatCheck
    local rejected = { UI_ERROR_MESSAGE = true, AUCTION_HOUSE_SHOW = true }
    local r = CC.Scan(FullEnv(CC), function(ev) return not rejected[ev] end)
    eq(has(r.rejectedRequired, "UI_ERROR_MESSAGE"), true)
    eq(has(r.rejectedOptional, "AUCTION_HOUSE_SHOW"), true)
    eq(r.requiredProblems, 1)
    eq(r.optionalProblems, 1)
    local lines = CC.Lines(r, "era")
    eq(has(lines, "  event not accepted (required): UI_ERROR_MESSAGE"), true)
end)

test("compat: the count covers every entry in both lists when events are checked", function()
    local GT = {}
    loadModule("CompatCheck.lua", GT)
    local CC = GT.CompatCheck
    local r = CC.Scan({}, function() return true end)
    local expected = #CC.REQUIRED_APIS + #CC.OPTIONAL_APIS + #CC.REQUIRED_EVENTS + #CC.OPTIONAL_EVENTS
    eq(r.checked, expected)
end)

test("compat: loading the module on a bare Lua state does not raise", function()
    local GT = {}
    loadModule("CompatCheck.lua", GT)
    assert(GT.compat, "GT.compat should be set at load")
    assert(GT.compat.requiredProblems > 0, "a bare state lacks the game APIs")
end)

test("perf: collect reads memory and CPU only for loaded add-ons", function()
    local GT = {}
    loadModule("Perf.lua", GT)
    local P = GT.Perf
    local api = {
        loaded = function(name) return name == "GatherTimes" or name == "GTTips" end,
        memory = function(name) return name == "GatherTimes" and 120.5 or 40 end,
        cpu = function(name) return name == "GatherTimes" and 12.25 or 0.5 end,
        cpuOn = true,
    }
    local rows = P.Collect(api, { "GatherTimes", "GTTips", "GatherTimes_XP" })
    eq(#rows, 3)
    eq(rows[1].loaded, true); eq(rows[1].memKB, 120.5); eq(rows[1].cpuMs, 12.25)
    eq(rows[3].loaded, false); eq(rows[3].memKB, nil)
end)

test("perf: lines show totals and count not-loaded add-ons", function()
    local GT = {}
    loadModule("Perf.lua", GT)
    local P = GT.Perf
    local rows = {
        { name = "GatherTimes", loaded = true, memKB = 100, cpuMs = 10 },
        { name = "GTTips", loaded = true, memKB = 50, cpuMs = 2 },
        { name = "GatherTimes_XP", loaded = false },
    }
    local lines = P.Lines(rows, true)
    eq(lines[1], "Total: 150 KB, 12 ms CPU since login")
    eq(has(lines, "  1 add-on(s) not loaded (not counted)."), true)
    eq(has(lines, "  GatherTimes: 100 KB, CPU 10 ms"), true)
end)

test("perf: with the CPU counter off the lines say so and how to turn it on", function()
    local GT = {}
    loadModule("Perf.lua", GT)
    local P = GT.Perf
    local lines = P.Lines({ { name = "GatherTimes", loaded = true, memKB = 80 } }, false)
    eq(lines[1], "Total: 80 KB")
    eq(has(lines, "  GatherTimes: 80 KB, CPU counter off"), true)
    eq(lines[#lines], "CPU is not counted. Type /gt perf on, then /reload.")
end)

test("perf: CPU counter on but no values gives the reload hint", function()
    local GT = {}
    loadModule("Perf.lua", GT)
    local P = GT.Perf
    local lines = P.Lines({ { name = "GatherTimes", loaded = true, memKB = 80 } }, true)
    eq(lines[#lines], "The CPU counter is on but gave no values yet. Type /reload once, then /gt perf again.")
end)

print(string.format("\n%d passed, %d failed", passes, failures))
os.exit(failures == 0 and 0 or 1)

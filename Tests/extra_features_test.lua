-- Tests for Core/ExtraFeatures.lua. Run from the Tests folder: lua extra_features_test.lua
local scriptDir = (arg and arg[0] and arg[0]:match("^(.*)[/\\][^/\\]*$")) or "."
local root = os.getenv("GT_ROOT") or (scriptDir .. "/..")
local failures, passes = 0, 0
local function test(name, fn)
    local ok, err = pcall(fn)
    if ok then passes = passes + 1; print("PASS " .. name)
    else failures = failures + 1; print("FAIL " .. name .. ": " .. tostring(err)) end
end
local function eq(a, b, msg) if a ~= b then error((msg or "") .. " expected " .. tostring(b) .. " got " .. tostring(a), 2) end end

local function Load()
    local GT = {}
    local chunk, err = loadfile(root .. "/Core/ExtraFeatures.lua")
    assert(chunk, err)
    chunk("GatherTimes", GT)
    return GT.Extra
end

-- fake api: state table of on/loaded flags; set records calls
local function FakeApi(state)
    local calls = {}
    return {
        on = function(key) return state.on[key] == true end,
        loaded = function(key) return state.loaded[key] == true end,
        set = function(key, on) calls[#calls + 1] = key .. "=" .. tostring(on); state.on[key] = on; return true end,
    }, calls
end

test("rows: seven add-ons in the designed order", function()
    local E = Load()
    local keys = {}
    for _, r in ipairs(E.ROWS) do keys[#keys + 1] = r.key end
    eq(table.concat(keys, ","), "xp,tips,share,names,whisper,notifier,eagle")
end)

test("status: on shows On and no note", function()
    local E = Load()
    local api = FakeApi({ on = { tips = true }, loaded = { tips = true } })
    local st = E.Status("tips", api)
    eq(st.on, true); eq(st.label, "On"); eq(st.note, nil)
end)

test("status: off while loaded, for a reload feature, says it applies after reload", function()
    local E = Load()
    local api = FakeApi({ on = {}, loaded = { xp = true } })
    local st = E.Status("xp", api)
    eq(st.label, "Off"); eq(st.note, "Applies after /reload")
end)

test("status: off and not loaded has no reload note", function()
    local E = Load()
    local api = FakeApi({ on = {}, loaded = {} })
    eq(E.Status("eagle", api).note, nil)
end)

test("status: whisper never needs a reload, even when loaded", function()
    local E = Load()
    local api = FakeApi({ on = {}, loaded = { whisper = true } })
    eq(E.Status("whisper", api).note, nil)
end)

test("set: writes through the api and reports success", function()
    local E = Load()
    local api, calls = FakeApi({ on = {}, loaded = {} })
    eq(E.Set("share", true, api), true)
    eq(calls[1], "share=true")
    eq(E.IsOn("share", api), true)
end)

test("set: an unknown key is refused and nothing is written", function()
    local E = Load()
    local api, calls = FakeApi({ on = {}, loaded = {} })
    eq(E.Set("nope", true, api), false)
    eq(#calls, 0)
end)

test("describe: every row, in order, with its state", function()
    local E = Load()
    local api = FakeApi({ on = { tips = true, notifier = false }, loaded = { xp = true } })
    local rows = E.Describe(api)
    eq(#rows, 7)
    eq(rows[1].key, "xp"); eq(rows[1].note, "Applies after /reload")
    eq(rows[2].key, "tips"); eq(rows[2].on, true)
end)

print(string.format("\n%d passed, %d failed", passes, failures))
os.exit(failures == 0 and 0 or 1)

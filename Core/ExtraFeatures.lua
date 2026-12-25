-- ExtraFeatures.lua : the rows of Settings > Extras, one per optional add-on, in the order a gatherer needs them.
-- It keeps no state of its own. It reads and writes the switches that already exist (GT.ModuleEnabled and
-- GT.SetModuleEnabled, cfg().whisperSound, cfg().guildOnline), so the Look and Tools tabs and /gt module keep working.
local _, GT = ...

local Extra = {}
GT.Extra = Extra

-- reload = true: switching the feature off takes effect after /reload (the module folder keeps running until then).
Extra.ROWS = {
    { key = "xp",       title = "XP line on the bar",            desc = "Hero XP to next level and session goal",            reload = true  },
    { key = "tips",     title = "Tooltip stays on units",        desc = "Mob and NPC tooltip hides after a delay",           reload = true  },
    { key = "share",    title = "Share spots",                   desc = "Export and import your spots as text",              reload = true  },
    { key = "names",    title = "Hide names on screen",          desc = "For streaming. Hides your character and pet names", reload = true  },
    { key = "whisper",  title = "Whisper sound",                 desc = "Plays a sound when you get a whisper. Sound is chosen in Look", reload = false },
    { key = "notifier", title = "Friend and guild online alerts", desc = "Pop-up and sound when someone signs on or off",  reload = true  },
    { key = "eagle",    title = "Eagle Eye map",                 desc = "Shows a map during Eagle Eye and similar spells",   reload = true  },
}

-- The live api, built on the add-on's own functions.
local function Live()
    return {
        on = function(key)
            if key == "whisper" then return GT.WhisperSoundName() ~= "Off" end
            if key == "notifier" then
                local c = GT.cfg and GT.cfg()
                return (c and c.guildOnline == true) or false
            end
            return GT.ModuleEnabled(key) and true or false
        end,
        loaded = function(key) return GT.ModuleLoaded(key) and true or false end,
        set = function(key, on)
            if key == "whisper" then
                local c = GT.cfg and GT.cfg()
                if c then
                    if not on then
                        c.whisperSound = "Off"
                    elseif GT.WhisperSoundName() == "Off" then
                        c.whisperSound = "Game default"
                    end
                end
                if on and GT.LoadModule then GT.LoadModule("whisper", true) end
                return true
            elseif key == "notifier" then
                local c = GT.cfg and GT.cfg()
                if c then c.guildOnline = on and true or false end
                if on then
                    if GT.LoadModule and GT.LoadModule("notifier", true) and GT.StartGuildRosterTicker then
                        GT.StartGuildRosterTicker()
                    end
                elseif GT.StopGuildRosterTicker then
                    GT.StopGuildRosterTicker()
                end
                return true
            end
            return GT.SetModuleEnabled(key, on) and true or false
        end,
    }
end

local function RowFor(key)
    for _, row in ipairs(Extra.ROWS) do
        if row.key == key then return row end
    end
    return nil
end

-- Pure: the state of one row. A row that is off, with its folder still loaded and a reload-dependent feature,
-- says so, because the change does not finish until /reload.
function Extra.Status(key, api)
    api = api or Live()
    local row = RowFor(key)
    local on = api.on(key) and true or false
    local note = nil
    if not on and row and row.reload and api.loaded(key) then note = "Applies after /reload" end
    return { on = on, label = on and "On" or "Off", note = note }
end

function Extra.IsOn(key, api)
    return Extra.Status(key, api).on
end

-- Pure: turns a row on or off. Returns true when the change was accepted.
function Extra.Set(key, on, api)
    api = api or Live()
    if not RowFor(key) then return false end
    return api.set(key, on and true or false) and true or false
end

-- Pure: the status of every row, in display order.
function Extra.Describe(api)
    local out = {}
    for _, row in ipairs(Extra.ROWS) do
        local st = Extra.Status(row.key, api)
        out[#out + 1] = { key = row.key, title = row.title, desc = row.desc, on = st.on, label = st.label, note = st.note }
    end
    return out
end

Extra.Live = Live

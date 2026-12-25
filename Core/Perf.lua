-- Perf.lua : /gt perf shows how much memory and CPU the GatherTimes add-ons use, from the client's own counters.
-- Memory is always available. CPU needs the scriptProfile CVar set to 1 (/gt perf on, then /reload). The CPU counter
-- starts at login and keeps growing until /reload, so compare readings from the same session. The counter itself
-- costs a little while it is on, so turn it off after measuring.
-- /gt profile (Gathering\Timers.lua) is different: it times one loop inside the addon. This reports whole add-ons.
local _, GT = ...

local Perf = {}
GT.Perf = Perf

Perf.ADDONS = {
    "GatherTimes", "GatherTimes_Share", "GatherTimes_Notifier", "GatherTimes_XP",
    "GatherTimes_Names", "GatherTimes_Whisper", "GatherTimes_Eagle", "GTTips",
}

local function T(text)
    return (GT.TR and GT.TR(text)) or text
end

local function Call(fn, ...)
    if not fn then return nil end
    local ok, value = pcall(fn, ...)
    if ok then return value end
    return nil
end

-- Pure: builds one row per add-on from an api table, so the logic can be tested without the game.
-- api: loaded(name) -> bool, memory(name) -> KB or nil, cpu(name) -> ms or nil, cpuOn (bool),
-- updateMemory() and updateCpu() (optional, refresh the counters first).
function Perf.Collect(api, names)
    names = names or Perf.ADDONS
    if api.updateMemory then Call(api.updateMemory) end
    if api.cpuOn and api.updateCpu then Call(api.updateCpu) end
    local rows = {}
    for _, name in ipairs(names) do
        local row = { name = name, loaded = api.loaded(name) and true or false }
        if row.loaded then
            row.memKB = api.memory and api.memory(name) or nil
            if api.cpuOn and api.cpu then row.cpuMs = api.cpu(name) or nil end
        end
        rows[#rows + 1] = row
    end
    return rows
end

-- Pure: the text lines for a list of rows.
function Perf.Lines(rows, cpuOn)
    local out, totalKB, totalMs, notLoaded, cpuSeen = {}, 0, 0, 0, false
    for _, row in ipairs(rows) do
        if not row.loaded then
            notLoaded = notLoaded + 1
        else
            local mem = "memory n/a"
            if row.memKB then
                mem = string.format("%.0f KB", row.memKB)
                totalKB = totalKB + row.memKB
            end
            local cpu
            if not cpuOn then
                cpu = "CPU counter off"
            elseif row.cpuMs then
                cpu = string.format("CPU %.0f ms", row.cpuMs)
                totalMs = totalMs + row.cpuMs
                cpuSeen = true
            else
                cpu = "CPU n/a"
            end
            out[#out + 1] = string.format("  %s: %s, %s", row.name, mem, cpu)
        end
    end
    local total = string.format("Total: %.0f KB", totalKB)
    if cpuOn and cpuSeen then
        total = total .. string.format(", %.0f ms CPU since login", totalMs)
    end
    table.insert(out, 1, total)
    if notLoaded > 0 then
        out[#out + 1] = string.format("  %d add-on(s) not loaded (not counted).", notLoaded)
    end
    if not cpuOn then
        out[#out + 1] = "CPU is not counted. Type /gt perf on, then /reload."
    elseif not cpuSeen then
        out[#out + 1] = "The CPU counter is on but gave no values yet. Type /reload once, then /gt perf again."
    end
    return out
end

-- Live api, built from the client's functions. Every call is guarded, because some clients lack some of them.
function Perf.LiveApi()
    local ca = _G.C_AddOns
    local isLoaded = (ca and ca.IsAddOnLoaded) or _G.IsAddOnLoaded
    local getMemory = (ca and ca.GetAddOnMemoryUsage) or _G.GetAddOnMemoryUsage
    local getCVar = (_G.C_CVar and _G.C_CVar.GetCVar) or _G.GetCVar
    return {
        loaded = function(name)
            if isLoaded then return Call(isLoaded, name) and true or false end
            return true
        end,
        memory = function(name)
            local v = Call(getMemory, name)
            return type(v) == "number" and v or nil
        end,
        cpu = function(name)
            local v = Call(_G.GetAddOnCPUUsage, name)
            return type(v) == "number" and v or nil
        end,
        cpuOn = Call(getCVar, "scriptProfile") == "1",
        updateMemory = _G.UpdateAddOnMemoryUsage,
        updateCpu = _G.UpdateAddOnCPUUsage,
    }
end

function Perf.Slash(rest)
    local action = (rest or ""):lower():match("^%s*(%S*)") or ""
    if action == "on" or action == "off" then
        local setCVar = (_G.C_CVar and _G.C_CVar.SetCVar) or _G.SetCVar
        local ok = setCVar and pcall(setCVar, "scriptProfile", action == "on" and "1" or "0")
        if not ok then
            GT.cprint(T("This game client would not change the CPU counter."))
        elseif action == "on" then
            GT.cprint(T("CPU counter on. Type /reload for the CPU numbers to start. It costs a little while on."))
        else
            GT.cprint(T("CPU counter off. Type /reload to finish turning it off."))
        end
        return
    end
    local api = Perf.LiveApi()
    for _, line in ipairs(Perf.Lines(Perf.Collect(api, Perf.ADDONS), api.cpuOn)) do
        GT.cprint(line)
    end
end

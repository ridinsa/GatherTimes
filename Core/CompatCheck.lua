-- CompatCheck.lua : checks once, at load, that the game client has the APIs and events GatherTimes uses.
-- The check changes nothing. The result is kept in GT.compat and printed by /gt compat. A missing REQUIRED item also
-- gets one chat line a few seconds after load, because the core timers or loot detection depend on it.
-- Each entry is a list of alternative names: the entry is satisfied when any one of them exists.
local _, GT = ...

local CompatCheck = {}
GT.CompatCheck = CompatCheck

CompatCheck.REQUIRED_APIS = {
    { "C_Timer.After" }, { "C_Timer.NewTicker" }, { "C_Timer.NewTimer" },
    { "CreateFrame" }, { "GetTime" }, { "UnitGUID" },
    { "C_Map.GetBestMapForUnit", "GetBestMapForUnit" },
    { "C_Map.GetPlayerMapPosition", "GetPlayerMapPosition" },
    { "C_Map.GetMapInfo", "GetMapInfo" },
    { "C_Spell.GetSpellName", "GetSpellInfo" },
    { "C_Item.GetItemInfo", "GetItemInfo" },
}

CompatCheck.OPTIONAL_APIS = {
    { "C_AddOns.IsAddOnLoaded", "IsAddOnLoaded" },
    { "C_AddOns.GetAddOnMemoryUsage", "GetAddOnMemoryUsage" },
    { "GetAddOnCPUUsage" }, { "UpdateAddOnCPUUsage" },
    { "C_CVar.GetCVar", "GetCVar" }, { "C_CVar.SetCVar", "SetCVar" },
    { "C_Minimap.GetViewRadius" },
    { "C_Container.GetContainerNumSlots", "GetContainerNumSlots" },
    { "C_ChatInfo.SendAddonMessage", "SendAddonMessage" },
    { "C_GuildInfo.GuildRoster", "GuildRoster" },
    { "C_BattleNet.GetFriendAccountInfo", "BNGetFriendInfo" },
    { "C_AuctionHouse.GetBrowseResults" },
    { "C_VoiceChat.SpeakText" }, { "C_TTSSettings.GetVoiceOptionID" },
    { "C_GameRules.IsHardcoreActive" },
    { "C_Texture.GetAtlasInfo" },
}

CompatCheck.REQUIRED_EVENTS = {
    "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "LOOT_OPENED", "LOOT_CLOSED",
    "CHAT_MSG_LOOT", "UI_ERROR_MESSAGE",
}

CompatCheck.OPTIONAL_EVENTS = {
    "CHAT_MSG_MONEY", "CHAT_MSG_SYSTEM", "PLAYER_LOGOUT", "UNIT_HEALTH", "UPDATE_MOUSEOVER_UNIT",
    "PLAYER_TARGET_CHANGED", "ZONE_CHANGED_NEW_AREA", "DISPLAY_SIZE_CHANGED", "PLAYER_REGEN_ENABLED",
    "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED",
}

-- "Namespace.Name" looks inside a table; a plain name looks at the global.
local function Exists(env, name)
    local ns, key = name:match("^([%w_]+)%.([%w_]+)$")
    if ns then
        local t = env[ns]
        return type(t) == "table" and t[key] ~= nil
    end
    return env[name] ~= nil
end

local function Satisfied(env, alternatives)
    for _, name in ipairs(alternatives) do
        if Exists(env, name) then return true end
    end
    return false
end

local function Label(alternatives)
    return table.concat(alternatives, " or ")
end

-- Pure check. env: the table to look in (the global table in the game). probe(eventName) -> true when the client
-- accepts the event name; when probe is nil the events are not checked.
function CompatCheck.Scan(env, probe, lists)
    env = env or _G
    lists = lists or CompatCheck
    local r = {
        missingRequired = {}, missingOptional = {},
        rejectedRequired = {}, rejectedOptional = {},
        eventsChecked = probe ~= nil,
    }
    local count = 0
    for _, entry in ipairs(lists.REQUIRED_APIS) do
        count = count + 1
        if not Satisfied(env, entry) then r.missingRequired[#r.missingRequired + 1] = Label(entry) end
    end
    for _, entry in ipairs(lists.OPTIONAL_APIS) do
        count = count + 1
        if not Satisfied(env, entry) then r.missingOptional[#r.missingOptional + 1] = Label(entry) end
    end
    if probe then
        for _, ev in ipairs(lists.REQUIRED_EVENTS) do
            count = count + 1
            if not probe(ev) then r.rejectedRequired[#r.rejectedRequired + 1] = ev end
        end
        for _, ev in ipairs(lists.OPTIONAL_EVENTS) do
            count = count + 1
            if not probe(ev) then r.rejectedOptional[#r.rejectedOptional + 1] = ev end
        end
    end
    r.checked = count
    r.requiredProblems = #r.missingRequired + #r.rejectedRequired
    r.optionalProblems = #r.missingOptional + #r.rejectedOptional
    return r
end

-- Lines to print for a scan result.
function CompatCheck.Lines(r, flavor)
    local out = {}
    out[#out + 1] = string.format("Client check (%s): %d APIs and events checked.", flavor or "unknown", r.checked)
    if r.requiredProblems == 0 and r.optionalProblems == 0 then
        out[#out + 1] = "Everything GatherTimes uses is present."
        return out
    end
    for _, n in ipairs(r.missingRequired) do out[#out + 1] = "  missing (required): " .. n end
    for _, n in ipairs(r.rejectedRequired) do out[#out + 1] = "  event not accepted (required): " .. n end
    for _, n in ipairs(r.missingOptional) do out[#out + 1] = "  missing (optional, that feature is reduced): " .. n end
    for _, n in ipairs(r.rejectedOptional) do out[#out + 1] = "  event not accepted (optional): " .. n end
    return out
end

-- In the game, RegisterEvent throws for an event name the client does not know. The probe frame is never shown.
local probeFrame
local function ProbeEvent(name)
    if not CreateFrame then return true end
    probeFrame = probeFrame or CreateFrame("Frame")
    local ok = pcall(probeFrame.RegisterEvent, probeFrame, name)
    if ok then pcall(probeFrame.UnregisterEvent, probeFrame, name) end
    return ok
end

CompatCheck.result = CompatCheck.Scan(_G, ProbeEvent)
GT.compat = CompatCheck.result

function GT.CompatReport()
    local r = GT.compat or CompatCheck.result
    for _, line in ipairs(CompatCheck.Lines(r, GT.flavor)) do
        if GT.cprint then GT.cprint(line) end
    end
end

-- one line at login, only when something the core needs is missing
if C_Timer and C_Timer.After then
    C_Timer.After(8, function()
        local r = GT.compat
        if r and r.requiredProblems > 0 and GT.cprint then
            GT.cprint("GatherTimes: this game client lacks something the core needs. Type /gt compat for details.")
        end
    end)
end

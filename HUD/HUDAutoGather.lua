-- HUDAutoGather.lua : switches the HUD on while a gathering tracking spell is active, off again afterwards.
-- Part of the HUD module (see HUD.lua for the file layout).
local _, GT = ...
local HUD = GT.HUD

---------------------------------------------------------------------------
-- Auto-enable while a gathering tracking spell is active
---------------------------------------------------------------------------

local GATHER_SPELLS = { 2383, 2580, 2481 }   -- Find Herbs, Find Minerals, Find Treasure
local gatherNames

local function GetGatherNames()
    if gatherNames then return gatherNames end
    gatherNames = {}
    for _, id in ipairs(GATHER_SPELLS) do
        local name
        if GetSpellInfo then name = GetSpellInfo(id)
        elseif C_Spell and C_Spell.GetSpellName then name = C_Spell.GetSpellName(id) end
        if name then gatherNames[name] = true end
    end
    return gatherNames
end

local function SpellIcon(id)
    if _G.GetSpellTexture then
        local ok, t = pcall(_G.GetSpellTexture, id)
        if ok and t then return t end
    end
    if _G.C_Spell and _G.C_Spell.GetSpellTexture then
        local ok, t = pcall(_G.C_Spell.GetSpellTexture, id)
        if ok and t then return t end
    end
end

local function GatheringTrackingActive()
    -- clients that list tracking types
    if GetNumTrackingTypes and GetTrackingInfo then
        local n = GetNumTrackingTypes()
        if type(n) == "number" and n > 0 then
            local names = GetGatherNames()
            for i = 1, n do
                local name, _, isActive = GetTrackingInfo(i)
                if isActive and names[name] then return true end
            end
            return false
        end
    end
    -- Classic Era: no type list, only the icon of the active tracking. Compare it with the gathering spells' icons.
    local tex = _G.GetTrackingTexture and _G.GetTrackingTexture()
    if not tex then return false end
    for _, id in ipairs(GATHER_SPELLS) do
        local icon = SpellIcon(id)
        if icon and (tostring(icon):lower() == tostring(tex):lower()
            or (HUD.SameTexture and HUD.SameTexture(tex, icon))) then return true end   -- a path and a file ID match too
    end
    return false
end

-- Which resource kinds the game is tracking right now: { herb = true, ore = true } (either, both or neither).
-- The tracked kinds draw their yellow blips on the minimap, so the HUD uses this to pulse those nodes.
local TRACK_SPELL = { herb = 2383, ore = 2580 }   -- Find Herbs, Find Minerals

local function SpellName(id)
    if GetSpellInfo then return (GetSpellInfo(id)) end
    if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
end

function HUD.TrackedKinds(out)
    out = out or {}
    for k in pairs(out) do out[k] = nil end
    if GetNumTrackingTypes and GetTrackingInfo then
        local n = GetNumTrackingTypes()
        if type(n) == "number" and n > 0 then
            for i = 1, n do
                local name, _, isActive = GetTrackingInfo(i)
                if isActive then
                    for kind, id in pairs(TRACK_SPELL) do
                        if name and name == SpellName(id) then out[kind] = true end
                    end
                end
            end
            return out
        end
    end
    -- Classic Era: only the icon of the active tracking is known
    local tex = _G.GetTrackingTexture and _G.GetTrackingTexture()
    if tex then
        for kind, id in pairs(TRACK_SPELL) do
            local icon = SpellIcon(id)
            if icon and (tostring(icon):lower() == tostring(tex):lower()
                or (HUD.SameTexture and HUD.SameTexture(tex, icon))) then out[kind] = true end
        end
    end
    return out
end

function HUD.CheckAutoGather()
    if not HUD.db then return end
    -- Resting areas cover capital cities, towns and inns. Keep the HUD off there,
    -- even when auto-gather is disabled or gathering tracking remains active.
    if HUD.db.autoOffCity and IsResting and IsResting() then
        if HUD.IsActive() then HUD.SetEnabled(false, true) end
        return
    end
    if not HUD.db.autoGather then return end
    if HUD.EagleSuspended and HUD.EagleSuspended() then return end   -- Eagle Eye: the HUD comes back when it ends
    local ok, gathering = pcall(GatheringTrackingActive)
    if not ok then return end
    if not gathering then HUD.ClearAutoSuppress() end
    if gathering and not HUD.IsActive() then
        if HUD.AutoSuppressed() then return end
        HUD.SetEnabled(true, true)
    elseif not gathering and HUD.IsActive() and HUD.WasAutoEnabled() then
        HUD.SetEnabled(false, true)
    end
end

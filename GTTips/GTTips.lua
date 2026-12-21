-- GTTips : the game's unit tooltip (mouse over a mob, NPC or player) stays while the cursor is on the unit, and hides
-- after the time set in Settings > General ("Unit tooltip hides after"), counted from the moment the cursor leaves it.
-- A load-on-demand module of GatherTimes (Core\Modules.lua, key "tips").  Switch: /gt module tips on | off.
-- Command:  /gttips          show the setting
--           /gttips 2        set it to 2 seconds (0 to 60; the same value as the slider)
local GT = _G.GatherTimesAddon
if not GT then return end

local CHECK_EVERY = 0.1
local shownGuid                 -- the unit the tooltip is showing, by GUID
local leftAt                    -- when the cursor stopped being on that unit (nil while it is on it)
local acc = 0

local function Seconds()
    local c = GT.cfg and GT.cfg()
    return (c and tonumber(c.tipSecs)) or 1
end

-- polls while a world unit tooltip is up
local watcher = CreateFrame("Frame")
watcher:Hide()
watcher:SetScript("OnUpdate", function(self, elapsed)
    if not GT.ModuleEnabled("tips") then
        shownGuid, leftAt, acc = nil, nil, 0
        self:Hide()
        return
    end
    acc = acc + elapsed
    if acc < CHECK_EVERY then return end
    acc = 0
    if not GameTooltip:IsShown() or not shownGuid then
        self:Hide()
        return
    end
    local owner = GameTooltip:GetOwner()
    if owner ~= UIParent and owner ~= WorldFrame then -- another tooltip took over
        shownGuid, leftAt = nil, nil
        self:Hide()
        return
    end
    local _, unit = GameTooltip:GetUnit()
    -- a "mouseover" token stops resolving once the cursor leaves the unit (UnitGUID -> nil):
    -- that is the departure to count down from, not a different unit
    local guid = unit and UnitGUID(unit)
    if guid and guid ~= shownGuid then           -- the token now points at another unit
        shownGuid, leftAt = nil, nil
        self:Hide()
        return
    end
    -- the cursor is still on the unit: keep the tooltip
    if UnitGUID("mouseover") == shownGuid then
        leftAt = nil
        return
    end
    leftAt = leftAt or GetTime()
    if GetTime() - leftAt >= Seconds() then
        GameTooltip:Hide()
    end
end)

-- The game's mouse-over tooltip is owned by the world (UIParent / WorldFrame); tooltips that other parts of GatherTimes
-- put on a unit (the HUD markers) have their own owner and are left alone.
local function OnUnitTooltip(tt)
    if not GT.ModuleEnabled("tips") then return end
    local owner = tt:GetOwner()
    if owner ~= UIParent and owner ~= WorldFrame then return end
    local _, unit = tt:GetUnit()
    local guid = unit and UnitGUID(unit)
    if not guid then return end
    shownGuid = guid
    leftAt = nil
    watcher:Show()
end

local hooked, hookError = pcall(GameTooltip.HookScript, GameTooltip, "OnTooltipSetUnit", OnUnitTooltip)
if not hooked then
    local dataType = Enum and Enum.TooltipDataType and Enum.TooltipDataType.Unit
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and dataType then
        local ok, err = pcall(TooltipDataProcessor.AddTooltipPostCall, dataType, OnUnitTooltip)
        if not ok then
            if GT.ReportError then GT.ReportError("unit tooltip timer hook", err) end
            return
        end
    else
        if GT.ReportError then GT.ReportError("unit tooltip timer hook", hookError) end
        return
    end
end

GameTooltip:HookScript("OnHide", function()
    shownGuid, leftAt, acc = nil, nil, 0
    watcher:Hide()
end)

SLASH_GTTIPS1 = "/gttips"
SlashCmdList["GTTIPS"] = function(msg)
    msg = (msg or ""):match("^%s*(.-)%s*$")
    local n = tonumber(msg)
    if n then
        local c = GT.cfg()
        c.tipSecs = math.max(0, math.min(60, math.floor(n)))
        GT.cprint(GT.TRF("Unit tooltip hides %d seconds after the cursor leaves the unit.", c.tipSecs))
    else
        GT.cprint(GT.TRF("Unit tooltip hides %d seconds after the cursor leaves the unit (%s).",
            Seconds(), GT.TR(GT.ModuleEnabled("tips") and "on" or "off")))
    end
end

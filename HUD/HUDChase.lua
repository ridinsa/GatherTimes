-- HUDChase.lua : "mobs on you" readout. While the HUD is on and you are in combat, lists the enemies that are
-- targeting you (chasing / hitting you) with how far away they are, in yards. Part of the HUD module (see HUD.lua).
--
-- Distance source, best first:
--   1. exact yards from HereBeDragons, when WoW gives this unit's coordinates (it does for you and your group;
--      for enemy units it usually does not);
--   2. a range estimate from range checks that work on any enemy: interact distances (about 10 / 11 / 28 yd) and the
--      range of your own harmful spells. The result is a bracket such as "< 10 yd", "10-28 yd" or "> 28 yd".
-- Enemy units are found through their nameplates, so enemy nameplates have to be on (V key by default).
local _, GT = ...
local HUD = GT.HUD
local S = HUD.S
local HBD = GT.HBD

local MAX_LINES     = 5
local MAX_NAMEPLATES = 40
local MELEE_YD      = 5          -- a melee ability reports range 0: treat it as 5 yd
local MAX_CHECK_YD  = 60         -- spells reaching further than this are not used as range checks
local FRAME_W       = 260

local PLATE, PLATE_TARGET = {}, {}
for i = 1, MAX_NAMEPLATES do
    PLATE[i] = "nameplate" .. i
    PLATE_TARGET[i] = "nameplate" .. i .. "target"
end

local frame, text
local lastText = ""
local checks, checksDirty, retryAt = {}, true, nil
local seen, rows = {}, {}
local known = {}                 -- [guid] = row: enemies seen on you, kept for GRACE seconds after they drop out
local GRACE = 1.2                -- a nameplate can vanish for a moment (out of view, behind a tree): do not blink

local function Round(v) return math.floor(v + 0.5) end

---------------------------------------------------------------------------
-- Range checks
---------------------------------------------------------------------------

-- Interact distances (CheckInteractDistance index -> yards)
local INTERACT = { { 9.9, 3 }, { 11.11, 2 }, { 28, 4 } }

local function BuildChecks()
    checksDirty, retryAt = false, nil
    local byRange = {}
    if type(CheckInteractDistance) == "function" then
        for _, c in ipairs(INTERACT) do
            byRange[c[1]] = { r = c[1], interact = c[2] }
        end
    end
    -- harmful spells from the spellbook: each one tells whether the unit is inside its range.
    -- Spells with a minimum range are skipped (too close would read as "out of range").
    if type(GetNumSpellTabs) == "function" and type(GetSpellTabInfo) == "function"
       and type(GetSpellBookItemName) == "function" and type(GetSpellInfo) == "function"
       and type(IsSpellInRange) == "function" then
        local ok = pcall(function()
            for tab = 1, GetNumSpellTabs() do
                local _, _, offset, count = GetSpellTabInfo(tab)
                for i = (offset or 0) + 1, (offset or 0) + (count or 0) do
                    local name = GetSpellBookItemName(i, "spell")
                    local passive = IsPassiveSpell and IsPassiveSpell(i, "spell")
                    local harmful = name and ((not IsHarmfulSpell) or IsHarmfulSpell(name))
                    if name and harmful and not passive then
                        local _, _, _, _, minR, maxR = GetSpellInfo(name)
                        if (minR or 0) == 0 and maxR then
                            local r = maxR > 0 and maxR or MELEE_YD
                            if r <= MAX_CHECK_YD and not byRange[r] then
                                byRange[r] = { r = r, spell = name }
                            end
                        end
                    end
                end
            end
        end)
        if not ok then retryAt = GetTime() + 3 end   -- the spellbook was not ready: try once more in a moment
    end
    checks = {}
    for _, c in pairs(byRange) do checks[#checks + 1] = c end
    table.sort(checks, function(a, b) return a.r < b.r end)
end

-- Returns lo, hi, any.  Exact distance: lo == hi.  Bracket: lo < distance <= hi (hi nil = farther than lo).
local function Estimate(unit, px, py, pinst)
    if HBD and px and HBD.GetUnitWorldPosition then
        local ok, x, y, inst = pcall(HBD.GetUnitWorldPosition, HBD, unit)
        if ok and x and y and inst == pinst then
            local dx, dy = x - px, y - py
            local d = math.sqrt(dx * dx + dy * dy)
            return d, d, true
        end
    end
    local lo, hi, any = 0, nil, false
    for _, c in ipairs(checks) do
        local inRange
        if c.spell then
            local ok, r = pcall(IsSpellInRange, c.spell, unit)
            if ok and r ~= nil then inRange = (r == 1 or r == true) end
        else
            local ok, r = pcall(CheckInteractDistance, unit, c.interact)
            if ok and r ~= nil then inRange = r and true or false end
        end
        if inRange == true then
            hi, any = c.r, true
            break
        elseif inRange == false then
            lo, any = c.r, true
        end
    end
    return lo, hi, any
end

local function Format(lo, hi, any)
    if not any then return "? yd" end
    if hi and lo == hi then return string.format("%d yd", Round(hi)) end
    if hi then
        if lo <= 0 then return string.format("< %d yd", Round(hi)) end
        return string.format("%d-%d yd", Round(lo), Round(hi))
    end
    return string.format("> %d yd", Round(lo))
end

local function Color(lo, hi)
    local ref = hi or lo
    if ref <= 10 then return "ff4040" end        -- on top of you
    if ref <= 28 then return "ffa020" end        -- closing in
    return "ffff60"
end

---------------------------------------------------------------------------
-- Frame
---------------------------------------------------------------------------

local function EnsureFrame()
    if frame then return end
    frame = CreateFrame("Frame", nil, UIParent)
    frame:SetFrameStrata("HIGH")
    frame:SetSize(FRAME_W, 100)
    frame:EnableMouse(false)
    text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    local font = text:GetFont()
    if font then text:SetFont(font, 15, "OUTLINE") end
    text:SetWidth(FRAME_W)
    text:SetPoint("TOP", frame, "TOP", 0, 0)
    text:SetJustifyH("CENTER")
    text:SetJustifyV("TOP")
    if text.SetWordWrap then text:SetWordWrap(false) end
    frame:Hide()
end

-- The list hangs just under the outer HUD ring (the map is always centred on the screen), plus the player's offset.
-- With no ring it hangs from the bottom edge of the map. The map is often bigger than the screen, so the drop is
-- capped to keep the list clear of the action bars along the bottom of the screen.
local placedX, placedY
function HUD.ChasePlace(force)
    local db = HUD.db
    if not (db and frame) then return end
    local cfg = HUD.Cfg and HUD.Cfg() or db
    local size = (HUD.EffectiveSize and cfg) and HUD.EffectiveSize(cfg) or 0
    local ring = (HUD.Overlay and HUD.Overlay.OuterRingPx and HUD.Overlay.OuterRingPx()) or 0
    local drop = (ring > 0) and (ring + 12) or (size / 2 + 8)
    drop = math.max(90, math.min(drop, (UIParent:GetHeight() or 768) / 2 - 200))
    local x, y = db.chaseOffX or 0, -drop + (db.chaseOffY or 0)
    if not force and x == placedX and y == placedY then return end
    placedX, placedY = x, y
    frame:ClearAllPoints()
    frame:SetPoint("TOP", UIParent, "CENTER", x, y)
end

function HUD.ChaseHide()
    lastText = ""
    if frame then frame:Hide() end
end

---------------------------------------------------------------------------
-- Update (called about every 0.1 s from HUD.OnUpdate while the HUD is on)
---------------------------------------------------------------------------

local function Consider(unit, targetToken, px, py, pinst, now)
    if not UnitExists(unit) or UnitIsDead(unit) or not UnitCanAttack("player", unit) then return end
    -- chasing / hitting you: it targets you, or you are on its threat list
    local chasing = UnitIsUnit(targetToken, "player")
    if not chasing and UnitThreatSituation then
        local ok, t = pcall(UnitThreatSituation, "player", unit)
        chasing = ok and type(t) == "number" and t >= 1
    end
    if not chasing then return end
    local guid = UnitGUID(unit) or unit
    if seen[guid] then return end
    seen[guid] = true
    local ok, lo, hi, any = pcall(Estimate, unit, px, py, pinst)
    if not ok then lo, hi, any = 0, nil, false end
    local row = known[guid]
    if not row then row = { guid = guid }; known[guid] = row end
    row.name = UnitName(unit) or row.name or "?"
    row.t = now
    if any or not row.any then          -- a check that fails for a moment keeps the last good distance
        row.lo, row.hi, row.any = lo, hi, any
        row.key = any and ((hi and (lo + hi) / 2) or (lo + 30)) or 999
    end
end

local function ByDistance(a, b)
    if a.key ~= b.key then return a.key < b.key end
    return tostring(a.guid) < tostring(b.guid)          -- same distance: a fixed order, so the lines do not swap
end

function HUD.ChaseUpdate()
    local db = HUD.db
    if not (db and db.chaseReadout and S.active) or (HUD.Faded and HUD.Faded())
       or not UnitAffectingCombat("player") then
        wipe(known)
        return HUD.ChaseHide()
    end
    EnsureFrame()
    if checksDirty or (retryAt and GetTime() >= retryAt) then BuildChecks() end

    local px, py, pinst
    if HBD and HBD.GetPlayerWorldPosition then
        local ok, x, y, inst = pcall(HBD.GetPlayerWorldPosition, HBD)
        if ok then px, py, pinst = x, y, inst end
    end

    local now = GetTime()
    wipe(seen)
    Consider("target", "targettarget", px, py, pinst, now)
    for i = 1, MAX_NAMEPLATES do Consider(PLATE[i], PLATE_TARGET[i], px, py, pinst, now) end

    wipe(rows)
    for guid, row in pairs(known) do
        if now - row.t > GRACE then known[guid] = nil else rows[#rows + 1] = row end
    end

    if #rows == 0 then return HUD.ChaseHide() end
    table.sort(rows, ByDistance)

    local lines = {}
    for i = 1, math.min(#rows, MAX_LINES) do
        local r = rows[i]
        lines[i] = string.format("|cff%s%s  %s|r", r.any and Color(r.lo, r.hi) or "ffffff", r.name, Format(r.lo, r.hi, r.any))
    end
    if #rows > MAX_LINES then lines[#lines + 1] = string.format("+%d", #rows - MAX_LINES) end
    local out = table.concat(lines, "\n")

    if out ~= lastText then
        lastText = out
        text:SetText(out)
    end
    HUD.ChasePlace()
    if not frame:IsShown() then frame:Show() end
end

-- /gthud chase debug : what the readout can see right now
function HUD.ChaseInfo()
    if checksDirty or (retryAt and GetTime() >= retryAt) then BuildChecks() end
    local out = {}
    local parts = {}
    for _, c in ipairs(checks) do
        parts[#parts + 1] = string.format("%s%s", Round(c.r), c.spell and ("(" .. c.spell .. ")") or "(interact)")
    end
    out[#out + 1] = string.format("range checks: %d  %s", #checks, table.concat(parts, " "))
    local px, py, pinst
    if HBD and HBD.GetPlayerWorldPosition then
        local ok, x, y, inst = pcall(HBD.GetPlayerWorldPosition, HBD)
        if ok then px, py, pinst = x, y, inst end
    end
    if UnitExists("target") and UnitCanAttack("player", "target") then
        local lo, hi, any = Estimate("target", px, py, pinst)
        local okPos, tx = false, nil
        if HBD and HBD.GetUnitWorldPosition then okPos, tx = pcall(HBD.GetUnitWorldPosition, HBD, "target") end
        out[#out + 1] = string.format("target: %s   exact position from WoW: %s", Format(lo, hi, any), (okPos and tx) and "yes" or "no")
    else
        out[#out + 1] = "target: select an enemy to test"
    end
    -- what the nameplates show right now: no nameplates = nothing to list
    local plates, hostile, onMe = 0, 0, 0
    for i = 1, MAX_NAMEPLATES do
        local u = PLATE[i]
        if UnitExists(u) then
            plates = plates + 1
            if UnitCanAttack("player", u) and not UnitIsDead(u) then
                hostile = hostile + 1
                if UnitIsUnit(PLATE_TARGET[i], "player") then onMe = onMe + 1 end
            end
        end
    end
    out[#out + 1] = string.format("nameplates: %d  hostile: %d  targeting you: %d   in combat: %s", plates, hostile, onMe,
        UnitAffectingCombat("player") and "yes" or "no")
    return out
end

-- the range checks depend on the spellbook
local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "SPELLS_CHANGED", "LEARNED_SPELL_IN_TAB" }) do
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function() checksDirty = true end)

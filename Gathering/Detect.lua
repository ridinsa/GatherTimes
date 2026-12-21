-- Detect.lua
local addonName, GT = ...
local UI = GT.UI
local nodes = GT.nodes
local order = GT.order
local visitedSid = GT.visitedSid

-- How a "taken by someone" message is recognised, most reliable first (none of it depends on English):
--   1. the game's own message name for UI_ERROR_MESSAGE's error number (GetGameMessageInfo), e.g. ERR_NO_LOOT
--   2. the client's own text for those same messages (the global string, already in the player's language)
--   3. the old English phrases, kept as a last resort for client builds that word the message differently
local BUSY_IDS = { ERR_CHEST_IN_USE = true, SPELL_FAILED_CHEST_IN_USE = true }       -- "That is already being used."
local GONE_IDS = { ERR_NO_LOOT = true, ERR_LOOT_CANT_LOOT_THAT_NOW = true }          -- "There is no loot." / "You can't loot that item now."
local BUSY_TEXT = { "already using", "someone is using", "someone else is already" }
local GONE_TEXT = { "there is no loot", "can't loot that item right now", "cannot loot that item right now" }
local lastMsgAt = {}

-- ============================================================
-- GATHER ATTEMPTS + LOOT SOURCE
-- ============================================================
-- Loot and "taken by someone" messages only count when they belong to a node:
--   * UNIT_SPELLCAST_SENT with a Herb Gathering / Mining spell marks a gather attempt (GT.NoteGatherCast)
--   * LOOT_OPENED: GetLootSourceInfo tells whether the loot comes from a GameObject (a node) or from a
--     creature / something else (GT.NoteLootOpened); LOOT_CLOSED ends that window (GT.NoteLootClosed)
-- Without this, mob drops of herbs / ore, trades, mail, vendors and an empty corpse ("There is no loot")
-- looked like a node and created fake timers and false "taken" marks.
local TAKEN_RADIUS_YD = 10       -- a "busy / no loot" message only counts for a spot this close (you gather from a few yards)
local GATHER_WINDOW = 15            -- seconds a gather attempt stays valid
local GATHER_SPELLS = {
    [2366] = true, [2368] = true, [3570] = true, [11993] = true, [28695] = true, [50300] = true, [74519] = true,  -- Herb Gathering
    [2575] = true, [2576] = true, [3564] = true, [10248] = true, [29354] = true, [50310] = true, [74517] = true,  -- Mining
}
local gatherNames                   -- the spell names (client language), filled on first use
local function GatherNames()
    if gatherNames then return gatherNames end
    gatherNames = {}
    for _, id in ipairs({ 2366, 2575 }) do
        local n
        if C_Spell and C_Spell.GetSpellName then n = C_Spell.GetSpellName(id)
        elseif GetSpellInfo then n = GetSpellInfo(id) end
        if type(n) == "string" then gatherNames[n] = true end
    end
    return gatherNames
end

local lastGatherAt = 0
local lastGatherTarget
local SOFT_INTERACT_UNIT = "softinteract"
local SOFT_DISTANCE_ESTIMATE_MAX = 40
local lastSoftTargetGUID
local softCursorProbe
local softCursorLookup
local softArcWarning
local softKindWarning
local softKindRetryGUID, softKindRetryCount
local lastGatherUID                 -- spawn UID of the node being gathered, read when the cast starts

local function CurrentSoftTargetArc()
    local get = (C_CVar and C_CVar.GetCVar) or GetCVar
    if not get then return nil end
    local ok, value = pcall(get, "SoftTargetInteractArc")
    if ok and value ~= nil then return tostring(value) end
end

local function SetSoftTargetArc(value)
    local set = (C_CVar and C_CVar.SetCVar) or SetCVar
    if not set then return false end
    local ok, err = pcall(set, "SoftTargetInteractArc", value)
    if not ok then
        GT.ReportError("soft-target direction", err)
        return false
    end
    return CurrentSoftTargetArc() == value
end

function GT.ApplySoftTargetArc()
    local cfg = GT.cfg()
    local current = CurrentSoftTargetArc()
    if not (cfg and current) then return false end
    if type(cfg.softTargetArcOriginal) ~= "string" then
        cfg.softTargetArcOriginal = current
    elseif current ~= "2" then
        cfg.softTargetArcOriginal = current
    end
    if current == "2" then softArcWarning = nil; return true end
    if SetSoftTargetArc("2") then
        softArcWarning = nil
        return true
    end
    if not softArcWarning then
        GT.cprint("Could not set SoftTargetInteractArc to 2; soft targeting will use the client's current direction.")
        softArcWarning = true
    end
    return false
end

function GT.RestoreSoftTargetArc()
    local cfg = GT.cfg()
    local original = cfg and cfg.softTargetArcOriginal
    if type(original) ~= "string" then return end
    if CurrentSoftTargetArc() == "2" and not SetSoftTargetArc(original) then
        GT.ReportError("soft-target direction restore", "CVar did not accept its previous value")
        return
    end
    cfg.softTargetArcOriginal = nil
end

local function SoftCursorFiles()
    if softCursorLookup then return softCursorLookup end
    softCursorLookup = {}
    if not GetFileIDFromPath then return softCursorLookup end
    for _, entry in ipairs({ { "GatherHerbs", "herb" }, { "Mine", "ore" } }) do
        for _, prefix in ipairs({ "", "Unable" }) do
            for _, suffix in ipairs({ "", ".blp" }) do
                local ok, id = pcall(GetFileIDFromPath, "Interface\\Cursor\\" .. prefix .. entry[1] .. suffix)
                if ok and type(id) == "number" then softCursorLookup[id] = entry[2] end
            end
        end
    end
    return softCursorLookup
end

-- returns kind, unsupported: unsupported = true when this client cannot read the soft-interact cursor at all
local function ReadSoftTargetKind()
    if not (SetUnitCursorTexture and UIParent and UIParent.CreateTexture) then return nil, true end
    if not softCursorProbe then
        local ok, probe = pcall(UIParent.CreateTexture, UIParent, nil, "BACKGROUND")
        if not ok or not probe then return nil, true end
        softCursorProbe = probe
        softCursorProbe:Hide()
    end
    local ok, read = pcall(SetUnitCursorTexture, softCursorProbe, SOFT_INTERACT_UNIT, nil, true, false)
    if not ok then return nil, true end
    if not read then return nil, false end
    local textureOK, texture = pcall(softCursorProbe.GetTexture, softCursorProbe)
    local atlasOK, atlas = false, nil
    if softCursorProbe.GetAtlas then atlasOK, atlas = pcall(softCursorProbe.GetAtlas, softCursorProbe) end
    if textureOK and type(texture) == "number" then
        local kind = SoftCursorFiles()[texture]
        if kind then return kind end
    end
    local cursor = atlasOK and type(atlas) == "string" and atlas or textureOK and type(texture) == "string" and texture
    if type(cursor) ~= "string" then return nil end
    cursor = cursor:lower()
    if cursor:find("gather", 1, true) then return "herb" end
    if cursor:find("mine", 1, true) then return "ore" end
end

local function ReadSoftTargetPosition()
    if not (UnitGUID and C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then return nil end
    local ok, guid = pcall(UnitGUID, SOFT_INTERACT_UNIT)
    if not ok or type(guid) ~= "string" or not guid:find("^GameObject%-") then return nil end
    local mapOK, mapID = pcall(C_Map.GetBestMapForUnit, "player")
    if not mapOK or not mapID then return nil end
    local posOK, pos = pcall(C_Map.GetPlayerMapPosition, mapID, SOFT_INTERACT_UNIT)
    if not posOK or not pos or not pos.GetXY then return nil end
    local xyOK, x, y = pcall(pos.GetXY, pos)
    if not xyOK or not GT.IsFiniteNumber(x) or not GT.IsFiniteNumber(y)
        or x < 0 or x > 1 or y < 0 or y > 1 then
        return nil
    end
    return { mapID = mapID, x = x, y = y, t = GetTime() }
end

-- returns distance in yards, and true when it is an estimate rather than a measurement
local function NearestKnownSpawnDistance(key)
    if not (key and GT.spawns and GT.spawns[key] and GT.SpawnsOnMap and GT.GetDistanceXY
        and C_Map and C_Map.GetBestMapForUnit) then return nil end
    local ok, mapID = pcall(C_Map.GetBestMapForUnit, "player")
    if not ok or not mapID then return nil end
    local best
    local spawns = GT.SpawnsOnMap(key, mapID)
    if type(spawns) ~= "table" then return nil end
    for _, sp in ipairs(spawns) do
        local distance = GT.GetDistanceXY(mapID, sp.x, sp.y)
        if GT.IsFiniteNumber(distance) and distance > 0.5
            and distance < SOFT_DISTANCE_ESTIMATE_MAX and (not best or distance < best) then
            best = distance
        end
    end
    return best
end

local function ReadSoftTargetDistance(key, uid)
    -- Each source is tried in turn; with /gt debug on, the result of every step is printed so a missing
    -- distance can be traced to the API that returned nothing.
    if UnitDistanceSquared then
        local ok, squared = pcall(UnitDistanceSquared, "player", SOFT_INTERACT_UNIT)
        GT.dprint("soft distance: UnitDistanceSquared ok=", tostring(ok), "value=", tostring(squared))
        if ok and GT.IsFiniteNumber(squared) and squared > 0.25 then return math.sqrt(squared) end
    else
        GT.dprint("soft distance: UnitDistanceSquared is not available on this client")
    end
    if UnitPosition then
        local playerOK, playerY, playerX, _, playerInstance = pcall(UnitPosition, "player")
        local targetOK, targetY, targetX, _, targetInstance = pcall(UnitPosition, SOFT_INTERACT_UNIT)
        GT.dprint("soft distance: UnitPosition player ok=", tostring(playerOK), "target ok=", tostring(targetOK),
            "target x=", tostring(targetX), "y=", tostring(targetY),
            "instance player=", tostring(playerInstance), "target=", tostring(targetInstance))
        if playerOK and targetOK and playerInstance ~= nil and playerInstance == targetInstance
            and GT.IsFiniteNumber(playerX) and GT.IsFiniteNumber(playerY)
            and GT.IsFiniteNumber(targetX) and GT.IsFiniteNumber(targetY) then
            local dx, dy = playerX - targetX, playerY - targetY
            local distance = math.sqrt(dx * dx + dy * dy)
            if distance > 0.5 then return distance end
        end
    end
    local position = ReadSoftTargetPosition()
    GT.dprint("soft distance: map position ", position and "found" or "not available")
    local distance = position and GT.GetDistance(position)
    if GT.IsFiniteNumber(distance) and distance > 0.5 then return distance end
    -- Prefer an object-specific learned location. The nearest matching node is a weaker estimate, so only use
    -- it as a marked approximation in the fallback below.
    local sid = uid and GatherTimesDB and GatherTimesDB._softUIDs and GatherTimesDB._softUIDs[uid]
    local learned = sid and GT.spawnBySid and GT.spawnBySid[sid]
    if learned and C_Map and C_Map.GetBestMapForUnit then
        local okM, mapID = pcall(C_Map.GetBestMapForUnit, "player")
        if okM and mapID and mapID == learned.mapID then
            local d = GT.GetDistanceXY(mapID, learned.x, learned.y)
            if GT.IsFiniteNumber(d) and d > 0.5 then return d, true end
        end
    end
    local nearby = NearestKnownSpawnDistance(key)
    GT.dprint("soft distance: estimate from nearby known spawn ", nearby and "found" or "not available")
    if nearby then return nearby, true end
    GT.dprint("soft distance: no source returned a distance")
end

local function SoftTargetNodeKey(kind, name)
    if type(name) ~= "string" then return nil end
    local lower = name:lower()
    for _, key in ipairs(order) do
        local def = nodes[key]
        if def.kind == kind then
            for _, candidate in ipairs({ def.label, def.match, def.gm }) do
                if type(candidate) == "string" then
                    local c = candidate:lower()
                    if lower == c or lower:find(c, 1, true) then return key end
                end
            end
            local itemName
            if C_Item and C_Item.GetItemNameByID then
                local ok, value = pcall(C_Item.GetItemNameByID, def.id)
                if ok and type(value) == "string" then itemName = value end
            elseif GetItemInfo then
                local ok, value = pcall(GetItemInfo, def.id)
                if ok and type(value) == "string" then itemName = value end
            end
            if itemName and lower == itemName:lower() then return key end
        end
    end
end

local function SoftTargetItemName(key, targetName)
    local def = nodes[key]
    if C_Item and C_Item.GetItemNameByID then
        local ok, name = pcall(C_Item.GetItemNameByID, def.id)
        if ok and type(name) == "string" and name ~= "" then return name end
    elseif GetItemInfo then
        local ok, name = pcall(GetItemInfo, def.id)
        if ok and type(name) == "string" and name ~= "" then return name end
    end
    return def.label or targetName
end

-- spell = the spell id (or name on very old clients) from UNIT_SPELLCAST_SENT
function GT.NoteGatherCast(spell)
    if (type(spell) == "number" and GATHER_SPELLS[spell]) or (type(spell) == "string" and GatherNames()[spell]) then
        lastGatherAt = GetTime()
        local okG, guidG = pcall(UnitGUID, SOFT_INTERACT_UNIT)
        lastGatherUID = (okG and type(guidG) == "string" and guidG:find("^GameObject%-")) and guidG:match("%-(%x+)$") or nil
        lastGatherTarget = ReadSoftTargetPosition()
        if GT.debugLoot then
            if lastGatherTarget then
                GT.dprint("soft-interact position:", lastGatherTarget.mapID, lastGatherTarget.x, lastGatherTarget.y)
            else
                GT.dprint("soft-interact GameObject position unavailable; using player position")
            end
        end
    end
end
-- Called when loot has matched a spawn: remember which object UID the gather targeted, so a later soft-target
-- on that same object can use this spawn's position instead of the nearest known spawn.
function GT.LearnSoftSpawn(sp)
    if not (lastGatherUID and sp and sp.sid and GT.GatherAttemptRecent() and GatherTimesDB) then return end
    GatherTimesDB._softUIDs = GatherTimesDB._softUIDs or {}
    GatherTimesDB._softUIDs[lastGatherUID] = sp.sid
    GT.dprint("soft target learned: object", lastGatherUID, "is spawn #", sp.sid)
    lastGatherUID = nil
end
function GT.GatherAttemptRecent(window)
    return lastGatherAt > 0 and (GetTime() - lastGatherAt) <= (window or GATHER_WINDOW)
end

function GT.GetGatherTargetPosition()
    local target = lastGatherTarget
    if not target or (GetTime() - target.t) > GATHER_WINDOW then return nil end
    return target.mapID, target.x, target.y
end

-- Persistent indicator in the centre of the screen while a ticked herb or ore is the soft-interact target.
-- It stays while the target is the same object.  It hides when the target changes or is cleared (the game clears
-- it when you leave soft-target range), when the node is looted, or when the alert is switched off.  A ticker
-- also checks the target every half second, so a missed event still hides it.
local softIndicator, softTicker
local softUnlocked = false

-- Saved position (offset from screen centre) and scale live in the config, so they survive reloads.
local function SoftLayout()
    local c = GT.cfg()
    c.softIndicator = c.softIndicator or {}
    return c.softIndicator
end

local function ApplySoftLayout(f)
    local s = SoftLayout()
    f:ClearAllPoints()
    f:SetPoint("CENTER", UIParent, "CENTER", s.x or 0, s.y or 0)
    f:SetScale(s.scale or 1)
end

-- Rounded outline from GTMouse's confirmation pulse: a 24 px ring texture drawn as nine pieces, so the corners
-- keep their shape at any size.  Layout(pad) moves its outer edge pad px outside the frame; Tint sets colour.
-- built from the real folder name (as HUD.lua does), so the path works however the addon folder is named
local SOFT_RING_TEX = string.format("Interface\\AddOns\\%s\\Masks\\SoftRing.tga", addonName)
local SOFT_CORNER = 8                 -- corner radius in pixels
local SOFT_ROUND_SIZE = 24            -- size of the ring texture

local function SoftRoundedBox(frame, layer)
    local c = SOFT_CORNER
    local k = SOFT_CORNER / SOFT_ROUND_SIZE
    local box = { pieces = {} }
    local function Piece(left, right, top, bottom)
        local tex = frame:CreateTexture(nil, layer)
        tex:SetTexture(SOFT_RING_TEX)
        tex:SetTexCoord(left, right, top, bottom)
        table.insert(box.pieces, tex)
        return tex
    end
    local TL, TR = Piece(0, k, 0, k), Piece(1 - k, 1, 0, k)
    local BL, BR = Piece(0, k, 1 - k, 1), Piece(1 - k, 1, 1 - k, 1)
    local TOP, BOT = Piece(k, 1 - k, 0, k), Piece(k, 1 - k, 1 - k, 1)
    local LEFT, RIGHT = Piece(0, k, k, 1 - k), Piece(1 - k, 1, k, 1 - k)
    local MID = Piece(k, 1 - k, k, 1 - k)

    function box:Layout(pad)
        TL:ClearAllPoints(); TL:SetSize(c, c); TL:SetPoint("TOPLEFT", frame, "TOPLEFT", -pad, pad)
        TR:ClearAllPoints(); TR:SetSize(c, c); TR:SetPoint("TOPRIGHT", frame, "TOPRIGHT", pad, pad)
        BL:ClearAllPoints(); BL:SetSize(c, c); BL:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", -pad, -pad)
        BR:ClearAllPoints(); BR:SetSize(c, c); BR:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", pad, -pad)
        TOP:ClearAllPoints(); TOP:SetHeight(c)
        TOP:SetPoint("TOPLEFT", frame, "TOPLEFT", c - pad, pad)
        TOP:SetPoint("TOPRIGHT", frame, "TOPRIGHT", pad - c, pad)
        BOT:ClearAllPoints(); BOT:SetHeight(c)
        BOT:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", c - pad, -pad)
        BOT:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", pad - c, -pad)
        LEFT:ClearAllPoints(); LEFT:SetWidth(c)
        LEFT:SetPoint("TOPLEFT", frame, "TOPLEFT", -pad, pad - c)
        LEFT:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", -pad, c - pad)
        RIGHT:ClearAllPoints(); RIGHT:SetWidth(c)
        RIGHT:SetPoint("TOPRIGHT", frame, "TOPRIGHT", pad, pad - c)
        RIGHT:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", pad, c - pad)
        MID:ClearAllPoints()
        MID:SetPoint("TOPLEFT", frame, "TOPLEFT", c - pad, pad - c)
        MID:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", pad - c, c - pad)
    end
    function box:Tint(r, g, b, a)
        for _, tex in ipairs(box.pieces) do tex:SetVertexColor(r, g, b, a) end
    end
    box:Layout(0)
    return box
end

-- one colour for the whole notice: the item colour from the Nodes panel (GT.Col), or neutral for the preview
local function SetSoftColor(f, r, g, b)
    f.color = { r, g, b }
    f.title:SetTextColor(r, g, b)
end

-- the pulse (as in GTMouse's confirmation): a halo that sweeps outward once every 0.8 s, and a border that beats
local function PulseSoft(self)
    local now = GetTime()
    local cfg = GT.cfg()
    local color = (self.edge and { 1, 0.6, 0.15 }) or self.color or { 0.75, 0.75, 0.75 }
    if cfg and cfg.softTargetPulse == false then
        self.halo:Tint(color[1], color[2], color[3], 0)
        self.border:Tint(color[1], color[2], color[3], 0.75)
        return
    end
    local sweep = (now * 1.25) % 1
    self.halo:Layout(6 + 14 * sweep)
    self.halo:Tint(color[1], color[2], color[3], 0.85 * (1 - sweep))
    local beat = 0.5 + 0.5 * math.sin(now * 3)
    self.border:Tint(color[1], color[2], color[3], 0.5 + 0.5 * beat)
end

local function SoftIndicatorFrame()
    if softIndicator then return softIndicator end
    local f = CreateFrame("Frame", "GatherTimesSoftTarget", UIParent)
    f:SetFrameStrata("HIGH")
    f:SetSize(340, 64)
    f:SetClampedToScreen(true)
    f:EnableMouse(false)          -- clicks pass through to the game unless the indicator is unlocked
    f:EnableMouseWheel(false)
    f:RegisterForDrag("LeftButton")
    -- Dragging is done by hand, not with StartMoving: that re-anchors the frame and, with a scaled frame,
    -- the saved offset ends up in the wrong units.  Here the offset is always computed in the frame's own units.
    -- All positions are in UI units: the screen centre is half of UIParent's width and height, and the cursor is
    -- divided by UIParent's scale.  The frame's own centre is worked out from the saved offset, so GetCenter is not
    -- used (its units did not match, which threw the frame to the top of the screen).
    local function CursorInUI()
        local scale = UIParent:GetEffectiveScale()
        local mx, my = GetCursorPosition()
        return mx / scale, my / scale
    end
    local function ScreenCentre()
        return UIParent:GetWidth() / 2, UIParent:GetHeight() / 2
    end
    f:SetScript("OnDragStart", function(self)
        if not softUnlocked then return end
        local mx, my = CursorInUI()
        local ux, uy = ScreenCentre()
        local s = SoftLayout()
        local fs = self:GetScale()
        -- the point under the cursor when the drag starts, so the frame does not jump to the cursor
        self.grabX = (ux + (s.x or 0) * fs) - mx
        self.grabY = (uy + (s.y or 0) * fs) - my
        self:SetScript("OnUpdate", function(frame)
            local cx, cy = CursorInUI()
            local ux2, uy2 = ScreenCentre()
            local fs2 = frame:GetScale()
            local sl = SoftLayout()
            sl.x = math.floor(((cx + frame.grabX) - ux2) / fs2 + 0.5)
            sl.y = math.floor(((cy + frame.grabY) - uy2) / fs2 + 0.5)
            ApplySoftLayout(frame)
        end)
    end)
    f:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
        ApplySoftLayout(self)
    end)
    f:SetScript("OnMouseWheel", function(self, delta)
        local s = SoftLayout()
        s.scale = math.max(0.5, math.min(2.5, (s.scale or 1) + delta * 0.1))
        self:SetScale(s.scale)
    end)
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetSize(40, 40)
    f.icon:SetPoint("LEFT", f, "LEFT", 0, 0)
    f.title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    f.title:SetPoint("CENTER", f, "CENTER", 0, 8)
    f.sub = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    f.sub:SetPoint("TOP", f.title, "BOTTOM", 0, -2)
    f.sub:SetJustifyH("CENTER")
    f.hint = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    f.hint:SetPoint("TOP", f, "BOTTOM", 0, -4)
    f.hint:SetText(GT.TR("Drag to move, mouse wheel to resize"))
    f.hint:Hide()
    -- rounded halo and border, transparent in the middle (no background panel)
    f.halo = SoftRoundedBox(f, "BACKGROUND")
    f.border = SoftRoundedBox(f, "BORDER")
    f.halo:Layout(6)
    f.border:Layout(6)
    f:SetScript("OnUpdate", PulseSoft)
    SetSoftColor(f, 0.75, 0.75, 0.75)
    ApplySoftLayout(f)
    f:Hide()
    softIndicator = f
    return f
end

-- While unlocked the frame stays visible as a preview, so it can be placed with no target.
local function ShowPreview(f)
    f.guid = nil
    f.title:SetText(GT.TR("Soft-target indicator"))
    SetSoftColor(f, 0.75, 0.75, 0.75)
    f.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    f.sub:SetText("~0 yd")
    f:Show()
end

-- Learning the real range: keep fresh, measured target-loss distances separate by map.
local SOFT_RANGE_MAX_SAMPLE = SOFT_DISTANCE_ESTIMATE_MAX
local SOFT_RANGE_KEEP = 20
local SOFT_RANGE_SAMPLE_VERSION = 2

local function CurrentSoftMapID()
    if not (C_Map and C_Map.GetBestMapForUnit) then return nil end
    local ok, mapID = pcall(C_Map.GetBestMapForUnit, "player")
    if ok then return mapID end
end

local function SoftRangeSamples()
    if not GatherTimesDB then return nil end
    if GatherTimesDB._softRangeSampleVersion ~= SOFT_RANGE_SAMPLE_VERSION then
        GatherTimesDB._softRangeSamples = {}
        GatherTimesDB._softRangeSampleVersion = SOFT_RANGE_SAMPLE_VERSION
    end
    if type(GatherTimesDB._softRangeSamples) ~= "table" then GatherTimesDB._softRangeSamples = {} end
    return GatherTimesDB._softRangeSamples
end

function GT.SoftRangeEstimate(mapID)
    mapID = mapID or CurrentSoftMapID()
    local all = SoftRangeSamples()
    local s = all and mapID and all[mapID]
    if type(s) ~= "table" or #s < 3 then return nil end
    local sorted = {}
    for i, v in ipairs(s) do sorted[i] = v end
    table.sort(sorted)
    return sorted[math.ceil(#sorted / 2)]
end

local function RecordRangeSample(yards, mapID)
    if not (mapID and GT.IsFiniteNumber(yards) and yards > 0 and yards < SOFT_RANGE_MAX_SAMPLE) then return end
    local all = SoftRangeSamples()
    if not all then return end
    local s = all[mapID]
    if type(s) ~= "table" then s = {}; all[mapID] = s end
    s[#s + 1] = yards
    while #s > SOFT_RANGE_KEEP do table.remove(s, 1) end
    GT.dprint("soft range sample:", yards, "map:", mapID, "estimate:", tostring(GT.SoftRangeEstimate(mapID)))
end

-- reason = "range" when the game cleared the target (you left range); nil for loot or a change of target
function GT.HideSoftIndicator(reason)
    if softTicker then softTicker:Cancel(); softTicker = nil end
    if softIndicator then
        local f = softIndicator
        local now = GetTime()
        if reason == "range" and f.distanceEstimated == false and f.lastDistanceAt
            and now - f.lastDistanceAt <= 1 and f.shownAt and now - f.shownAt >= 1.5
            and f.mapID and f.mapID == CurrentSoftMapID() then
            RecordRangeSample(f.lastYards, f.mapID)
        end
        f.lastYards, f.lastDistanceAt, f.distanceEstimated, f.distanceText, f.edge = nil, nil, nil, nil, nil
        f.shownAt, f.distanceCheckedAt, f.mapID = nil, nil, nil
        if softUnlocked then ShowPreview(softIndicator) else softIndicator.guid = nil; softIndicator:Hide() end
    end
end

-- /gt softmove : unlock to drag the indicator and resize it with the mouse wheel; run again to lock
function GT.SetSoftIndicatorUnlocked(on)
    on = on and true or false
    if on == softUnlocked then return end
    softUnlocked = on
    local f = SoftIndicatorFrame()
    f:EnableMouse(softUnlocked)
    f:EnableMouseWheel(softUnlocked)
    f.hint:SetShown(softUnlocked)
    if softUnlocked then
        if not f.guid then ShowPreview(f) end
        f:Show()
        GT.cprint(GT.TR("Soft-target indicator unlocked: drag it to move, mouse wheel to resize. /gt softmove to lock."))
    else
        GT.HideSoftIndicator()
        GT.cprint(GT.TR("Soft-target indicator locked."))
    end
end

function GT.ToggleSoftIndicatorUnlocked() GT.SetSoftIndicatorUnlocked(not softUnlocked) end
function GT.IsSoftIndicatorUnlocked() return softUnlocked end

-- back to the default place and size (centre of the screen, scale 1)
function GT.ResetSoftIndicatorPosition()
    local s = SoftLayout()
    s.x, s.y, s.scale = nil, nil, nil
    if softIndicator then ApplySoftLayout(softIndicator) end
    GT.cprint(GT.TR("Soft-target indicator reset to the centre of the screen."))
end

local function SetSoftIndicatorDistance(f, distance, estimated, now)
    local yards = distance and math.floor(distance + 0.5) or nil
    local max = GT.SoftRangeEstimate(f.mapID)
    f.edge = (not estimated and distance and max and distance >= max * 0.85) or nil
    f.lastYards = distance
    f.lastDistanceAt = distance and now or nil
    if distance then f.distanceEstimated = estimated and true or false else f.distanceEstimated = nil end
    local text = GT.TR("nearby")
    if yards then
        text = text .. "  " .. GT.TRF(estimated and "~%d yd" or "%d yd", yards)
    else
        text = text .. "  " .. GT.TR("distance unavailable")
    end
    if f.edge then text = text .. "  " .. GT.TR("edge of range") end
    if f.distanceText ~= text then
        f.distanceText = text
        f.sub:SetText(text)
    end
end

local function RefreshSoftIndicator()
    local f = softIndicator
    if not (f and f:IsShown()) then return end
    local ok, guid = pcall(UnitGUID, SOFT_INTERACT_UNIT)
    if not ok then GT.HideSoftIndicator(); return end
    if guid ~= f.guid then GT.HideSoftIndicator((not guid) and "range" or nil); return end
    if f.guid and GetTime() - (f.distanceCheckedAt or 0) >= 0.5 then
        local now = GetTime()
        f.distanceCheckedAt = now
        local distance, estimated = ReadSoftTargetDistance(f.key, f.uid)
        SetSoftIndicatorDistance(f, distance, estimated, now)
    end
end

function GT.ShowSoftIndicator(key, title, sub, guid, uid, distance, estimated)
    local f = SoftIndicatorFrame()
    local color = GT.Col(key)
    f.title:SetText(title)
    SetSoftColor(f, color[1], color[2], color[3])
    f.icon:SetTexture(GT.NodeIcon(key))
    f.guid, f.key, f.uid = guid, key, uid
    f.mapID = CurrentSoftMapID()
    f.shownAt = GetTime()
    f.distanceCheckedAt = f.shownAt
    f.distanceText = nil
    SetSoftIndicatorDistance(f, distance, estimated, f.shownAt)
    f:Show()
    if not softTicker and C_Timer and C_Timer.NewTicker then
        softTicker = C_Timer.NewTicker(0.25, RefreshSoftIndicator)
    end
end

local function ClearSoftKindRetry()
    softKindRetryGUID, softKindRetryCount = nil, nil
end

local function RetrySoftTargetKind(guid)
    if not (C_Timer and C_Timer.After) then return end
    if softKindRetryGUID ~= guid then
        softKindRetryGUID, softKindRetryCount = guid, 0
    end
    if softKindRetryCount >= 3 then
        ClearSoftKindRetry()
        return
    end
    softKindRetryCount = softKindRetryCount + 1
    C_Timer.After(0.15, function()
        if softKindRetryGUID ~= guid or not GT.cfg().softTargetNotice then return end
        local ok, current = pcall(UnitGUID, SOFT_INTERACT_UNIT)
        if ok and current == guid then
            GT.NoteSoftInteractChanged()
        else
            ClearSoftKindRetry()
        end
    end)
end

function GT.NoteSoftInteractChanged()
    if not GT.cfg().softTargetNotice then
        lastSoftTargetGUID = nil
        ClearSoftKindRetry()
        GT.HideSoftIndicator()
        return
    end
    local ok, guid
    if UnitGUID then ok, guid = pcall(UnitGUID, SOFT_INTERACT_UNIT) end
    if not ok or type(guid) ~= "string" or not guid:find("^GameObject%-") then
        GT.dprint("soft interact changed: not a GameObject, guid=", tostring(guid))
        lastSoftTargetGUID = nil
        ClearSoftKindRetry()
        GT.HideSoftIndicator(ok and guid == nil and "range" or nil)
        return
    end
    if guid == lastSoftTargetGUID then return end
    local kind, unsupported = ReadSoftTargetKind()
    GT.dprint("soft interact changed: guid=", guid, "kind=", tostring(kind), "unsupported=", tostring(unsupported))
    if not kind then
        lastSoftTargetGUID = nil
        GT.HideSoftIndicator()
        if not unsupported then RetrySoftTargetKind(guid) else ClearSoftKindRetry() end
        if unsupported and not softKindWarning then
            softKindWarning = true
            GT.cprint(GT.TR("Soft-target alerts are unavailable: this client does not expose the soft-interact cursor."))
        end
        return
    end
    ClearSoftKindRetry()
    lastSoftTargetGUID = guid
    local name
    if UnitName then
        local nameOK, value = pcall(UnitName, SOFT_INTERACT_UNIT)
        if nameOK and type(value) == "string" and value ~= "" then name = value end
    end
    -- only items ticked in the Nodes panel; an unrecognized herb or ore is never shown
    local key = SoftTargetNodeKey(kind, name)
    if not key or not GT.cfg().enabled[key] then
        GT.HideSoftIndicator()
        return
    end
    local itemName = SoftTargetItemName(key, name)
    local uid = guid:match("%-(%x+)$")
    local distance, estimated = ReadSoftTargetDistance(key, uid)
    GT.ShowSoftIndicator(key, itemName, nil, guid, uid, distance, estimated)
end

function GT.RefreshSoftTargetNotice()
    ClearSoftKindRetry()
    lastSoftTargetGUID = nil
    if GT.cfg().softTargetNotice then
        GT.NoteSoftInteractChanged()
    else
        GT.HideSoftIndicator()
    end
end

local lootCtx                       -- { open, closedAt, t, node = true (a node) / false (not a node) / nil (unknown) }
function GT.NoteLootOpened()
    local node
    if GetLootSourceInfo and GetNumLootItems then
        for slot = 1, GetNumLootItems() do
            local info = { GetLootSourceInfo(slot) }
            for i = 1, #info, 2 do
                local guid = info[i]
                if type(guid) == "string" then
                    if guid:find("^GameObject") then node = true
                    elseif node == nil then node = false end
                end
            end
        end
    end
    lootCtx = { open = true, t = GetTime(), node = node }
end
function GT.NoteLootClosed()
    if lootCtx then lootCtx.open = false; lootCtx.closedAt = GetTime() end
end

function GT.ResetLootContext()
    lootCtx = nil
    lastGatherAt = 0
    lastGatherTarget = nil
    lastSoftTargetGUID = nil
    ClearSoftKindRetry()
    if GT.ResetLootDedup then GT.ResetLootDedup() end
end

-- Is this item pickup (a chat line or a loot window slot) the result of gathering a node?
-- 1. a loot window of the last moments with a known source decides on its own (node: yes, anything else: no)
-- 2. otherwise (no source info on this client) a gather attempt of the last few seconds is required
function GT.LootFromNode()
    local c = lootCtx
    local live = c and ((c.open and (GetTime() - c.t) < 120) or (c.closedAt and (GetTime() - c.closedAt) < 2))
    if live and c.node ~= nil then return c.node end
    return GT.GatherAttemptRecent()
end

-- the client-language text of the messages above (global strings without %s / %d placeholders), lower case
local function LocalTexts(ids)
    local out = {}
    for name in pairs(ids) do
        local s = _G[name]
        if type(s) == "string" and s ~= "" and not s:find("%%") then out[#out + 1] = s:lower() end
    end
    return out
end
local BUSY_LOCAL, GONE_LOCAL = LocalTexts(BUSY_IDS), LocalTexts(GONE_IDS)

local function AnyFound(l, list)
    for _, p in ipairs(list) do
        if l:find(p, 1, true) then return true end
    end
    return false
end

-- "busy" (someone is using the node), "gone" (nothing left to loot) or nil
local function Classify(text, errorType)
    local id
    if type(errorType) == "number" and GetGameMessageInfo then
        local ok, name = pcall(GetGameMessageInfo, errorType)
        if ok then id = name end
    end
    if id then
        if BUSY_IDS[id] then return "busy", id end
        if GONE_IDS[id] then return "gone", id end
    end
    local l = text:lower()
    if AnyFound(l, BUSY_LOCAL) or AnyFound(l, BUSY_TEXT) then return "busy", id end
    if AnyFound(l, GONE_LOCAL) or AnyFound(l, GONE_TEXT) then return "gone", id end
    return nil, id
end

local function DistanceFromTarget(target, sp)
    if not target or target.mapID ~= sp.mapID or not (GT.HBD and GT.HBD.GetZoneDistance) then return nil end
    local ok, distance = pcall(GT.HBD.GetZoneDistance, GT.HBD,
        target.mapID, target.x, target.y, sp.mapID, sp.x, sp.y)
    if ok and GT.IsFiniteNumber(distance) then return distance end
end

local function NearestSpotAny(maxD, target)
    local curMap = C_Map.GetBestMapForUnit("player")
    if not curMap then return nil end
    local best, bestKey, bd
    for _, key in ipairs(order) do
        if GT.IsEnabled(key) then
            for _, sp in ipairs(GT.SpawnsOnMap(key, curMap)) do
                local d = DistanceFromTarget(target, sp) or GT.GetDistance(sp)
                if d and d <= maxD and (not bd or d < bd) then best, bestKey, bd = sp, key, d end
            end
        end
    end
    return best, bestKey
end

-- text = the message, errorType = the game's error number (UI_ERROR_MESSAGE only, nil for system chat lines)
function GT.OnGameMessage(text, errorType)
    text = type(text) == "string" and text or ""
    local kind, id = Classify(text, errorType)
    if GT.debugLoot or UI.msgDebug then          -- /gt debug
        GT.cprint("game message: " .. text .. (id and (" [" .. id .. "]") or "") .. (kind and (" -> " .. kind) or ""))
    end
    if not GT.cfg().msgDetect then return end
    if not kind then return end
    -- "someone took it" only makes sense after you tried to gather: an empty corpse, a locked door or a
    -- busy object elsewhere must not mark a node
    if not GT.GatherAttemptRecent() then
        if GT.debugLoot or UI.msgDebug then GT.cprint("  ignored: no gather attempt just before") end
        return
    end
    local targetMap, targetX, targetY = GT.GetGatherTargetPosition()
    local target = targetMap and { mapID = targetMap, x = targetX, y = targetY }
    local sp, key = NearestSpotAny(TAKEN_RADIUS_YD, target)
    if not sp then return end
    local now = GetServerTime()
    if lastMsgAt[sp.sid] and now - lastMsgAt[sp.sid] < 8 then return end
    lastMsgAt[sp.sid] = now
    local node = GT.TimerNodeAt(key, sp)
    if node and (node.time + nodes[key].timer) > now then return end
    if kind == "gone" then
        GT.MarkEmpty(sp, key, true)
    else
        local mark = sp.lootTime
        C_Timer.After(12, function()
            if sp.lootTime == mark then GT.MarkEmpty(sp, key, true) end
        end)
    end
end

local chimed = {}
function GT.CheckProximity()
    local c = GT.cfg()
    if not c.chime then return end
    if UnitAffectingCombat("player") or UnitIsDeadOrGhost("player") then return end
    local curMap = C_Map.GetBestMapForUnit("player")
    local pos = curMap and C_Map.GetPlayerMapPosition(curMap, "player")
    local px, py
    if pos then px, py = pos:GetXY() end
    if not px then return end
    local now = GetServerTime()
    for _, key in ipairs(order) do
        if GT.IsEnabled(key) then
            local def = nodes[key]
            for _, sp in ipairs(GT.SpawnsOnMap(key, curMap)) do
                if math.abs(sp.x - px) < 0.03 and math.abs(sp.y - py) < 0.03
                    and (not chimed[sp.sid] or now - chimed[sp.sid] > 120) then
                    local d = GT.GetDistance(sp)
                    if d and d <= c.chimeRange and d > 6 then
                        local list = GT.GroupEntries(key, sp)
                        local readyEntry
                        for _, n in ipairs(list) do
                            if def.timer - (now - n.time) <= 0 and not n.est and (not readyEntry or n.time < readyEntry.time) then
                                readyEntry = n
                            end
                        end
                        if readyEntry then
                            local readyAt = readyEntry.time + def.timer
                            local v = visitedSid[sp.sid]
                            if not (v and v > readyAt) then
                                -- one chime per GROUP: every spot of this group counts as "chimed" now,
                                -- otherwise walking through a field chimes once per spot
                                local res = GT.ComputeGroups(key, sp.mapID)
                                local grp = res.of[sp] and res.groups[res.of[sp]]
                                if grp then
                                    for _, s in ipairs(grp) do chimed[s.sid] = now end
                                else
                                    chimed[sp.sid] = now
                                end
                                GT.PlayHerbSound(key, true)
                                if c.screenAlert then
                                    local gi = res.of[sp]
                                    local col = GT.Col(key)
                                    GT.ShowScreenAlert(GT.TRF("%s%s - spot nearby", def.label,
                                        gi and (" G" .. gi) or ""), col[1], col[2], col[3], GT.NodeIcon(key))
                                end
                                return
                            end
                        end
                    end
                end
            end
        end
    end
end

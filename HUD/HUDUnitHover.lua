-- HUDUnitHover.lua : visible unit markers and hover tooltips on the normal HUD map.
local _, GT = ...
local HUD = GT.HUD
local S = HUD.S
local HBD = GT.HBD

local POLL_INTERVAL = 0.03           -- was 0.1: a tooltip appeared up to a tenth of a second late
local HOVER_RADIUS = 12
local KEEP_RADIUS = 24          -- once a unit tooltip is up, the cursor may drift this far before it counts as left
local MISS_POLLS = 10           -- polls (0.03 s each, about 0.3 s) without a hovered marker before the tooltip is hidden
local MAX_NAMEPLATES = 40
local UNIT_DOT_MASK = "Interface\\CHARACTERFRAME\\TempPortraitAlphaMask"
local UNIT_DOT_ATLAS = "WhiteCircle-RaidBlips"
local markers = {}
local visibleUnits, seenUnits = {}, {}
local visibleUnitsDirty = true
local elapsed = 0
local hoveredMarker, hoveredGUID
local misses = 0

local function HideUnitTooltip()
    if hoveredMarker and GameTooltip and GameTooltip:GetOwner() == hoveredMarker then
        GameTooltip:Hide()
    end
    hoveredMarker, hoveredGUID = nil, nil
    misses = 0
end

local function NewMarker()
    local marker = CreateFrame("Frame", nil, Minimap)
    marker:SetSize(8, 8)
    marker:SetFrameLevel(Minimap:GetFrameLevel() + 10)
    marker:EnableMouse(false)
    marker.dot = marker:CreateTexture(nil, "OVERLAY")
    marker.dot:SetAllPoints()
    if marker.dot.SetAtlas and C_Texture and C_Texture.GetAtlasInfo
       and C_Texture.GetAtlasInfo(UNIT_DOT_ATLAS) then
        marker.dot:SetAtlas(UNIT_DOT_ATLAS)
    else
        marker.dot:SetTexture("Interface\\Buttons\\WHITE8X8")
        if marker.dot.SetMask then pcall(marker.dot.SetMask, marker.dot, UNIT_DOT_MASK) end
    end
    marker:Hide()
    return marker
end

local function AddUnit(units, seen, unit)
    if not UnitExists(unit) or UnitIsUnit(unit, "player") then return end
    local guid = UnitGUID(unit)
    if guid and seen[guid] then return end
    if guid then seen[guid] = true end
    units[#units + 1] = unit
end

local function RebuildVisibleUnits()
    wipe(visibleUnits)
    wipe(seenUnits)
    AddUnit(visibleUnits, seenUnits, "target")
    AddUnit(visibleUnits, seenUnits, "focus")
    if IsInRaid and IsInRaid() then
        for i = 1, (GetNumGroupMembers and GetNumGroupMembers() or 0) do
            AddUnit(visibleUnits, seenUnits, "raid" .. i)
        end
    else
        local count = GetNumSubgroupMembers and GetNumSubgroupMembers()
            or math.max(0, (GetNumGroupMembers and GetNumGroupMembers() or 1) - 1)
        for i = 1, count do AddUnit(visibleUnits, seenUnits, "party" .. i) end
    end
    for i = 1, MAX_NAMEPLATES do AddUnit(visibleUnits, seenUnits, "nameplate" .. i) end
    -- last: the game's own "mouseover" unit is only a fallback, so a unit that also has a nameplate / party token keeps
    -- that stable token (a tooltip bound to "mouseover" is hidden by the game whenever the mouse focus changes)
    AddUnit(visibleUnits, seenUnits, "mouseover")
    visibleUnitsDirty = false
end

function HUD.InvalidateUnitList()
    visibleUnitsDirty = true
end

local function VisibleUnits()
    if visibleUnitsDirty then RebuildVisibleUnits() end
    return visibleUnits
end

local function UnitColor(unit)
    if UnitIsPlayer and UnitIsPlayer(unit) then
        local _, classFile = UnitClass(unit)
        local color = classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]
        if color then return color.r, color.g, color.b, 1 end
    end
    return 1, 1, 1, 1
end

-- facing: the player's facing for this poll (only read when the map rotates; the caller fetches it once, not per unit).
-- Returns shown (the dot is drawn), then its centre in UIParent scale when that is known.
local function PlaceMarker(marker, unit, playerX, playerY, playerInstance, radius, rotate, facing)
    local ok, x, y, instance = pcall(HBD.GetUnitWorldPosition, HBD, unit)
    if not ok or not x or not y or instance ~= playerInstance then
        marker:Hide()
        return false
    end

    local dx, dy = playerX - x, playerY - y
    if rotate then
        if not facing then marker:Hide(); return false end
        local sinFacing, cosFacing = math.sin(facing), math.cos(facing)
        dx, dy = dx * cosFacing - dy * sinFacing, dx * sinFacing + dy * cosFacing
    end
    local nx, ny = dx / radius, dy / radius
    if nx * nx + ny * ny > 1 then
        marker:Hide()
        return false
    end

    marker:ClearAllPoints()
    marker:SetPoint("CENTER", Minimap, "CENTER",
        nx * Minimap:GetWidth() / 2, -ny * Minimap:GetHeight() / 2)
    marker.unit = unit
    marker.guid = UnitGUID(unit)
    marker:Show()
    -- GetCenter() is in the marker's own scale (the Minimap is scaled by the blip size, 1.3x by default), but the
    -- cursor is compared in UIParent scale: convert, or the hover point drifts away from the dot.
    local cx, cy = marker:GetCenter()
    if not (cx and cy) then return true end
    local k = marker:GetEffectiveScale() / UIParent:GetEffectiveScale()
    return true, cx * k, cy * k
end

local function ShowUnitTooltip(marker, unit)
    if unit == "mouseover" then return end               -- the unit is under the real cursor: the game shows its own tooltip
    local guid = UnitGUID(unit)
    -- already showing this unit: leave it alone. If the game hid it or another addon took it over, show it again.
    if hoveredMarker == marker and hoveredGUID == guid and GameTooltip
       and GameTooltip:IsShown() and GameTooltip:GetOwner() == marker then return end
    if not GameTooltip then return end
    if hoveredMarker and hoveredMarker ~= marker then HideUnitTooltip() end
    GameTooltip:SetOwner(marker, "ANCHOR_CURSOR")
    GameTooltip:SetUnit(unit)
    hoveredMarker, hoveredGUID = marker, guid
    misses = 0
end

function HUD.UnitHoverUpdate(dt)
    elapsed = elapsed + (dt or 0)
    if elapsed < POLL_INTERVAL then return end
    elapsed = 0

    local db = HUD.db
    if not (S.active and db and db.hudHover and not S.eagleMode and HBD
        and HBD.GetPlayerWorldPosition and HBD.GetUnitWorldPosition) then
        for _, marker in ipairs(markers) do marker:Hide() end
        HideUnitTooltip()
        return
    end

    local ok, playerX, playerY, playerInstance = pcall(HBD.GetPlayerWorldPosition, HBD)
    local radius = HUD.MapRadiusYards and HUD.MapRadiusYards()
    if not ok or not playerX or not playerY or not radius or radius <= 0 then
        for _, marker in ipairs(markers) do marker:Hide() end
        HideUnitTooltip()
        return
    end

    local units = VisibleUnits()
    local rotate = GetCVar and GetCVar("rotateMinimap") == "1"
    -- the facing is the same for every unit in this poll: read it once here, not once per unit
    local facing = rotate and GetPlayerFacing and GetPlayerFacing() or nil
    local cursorX, cursorY = GetCursorPosition()
    local cursorScale = UIParent:GetEffectiveScale()
    cursorX, cursorY = cursorX / cursorScale, cursorY / cursorScale
    local nearest, nearestDistance

    for i, unit in ipairs(units) do
        local marker = markers[i] or NewMarker()
        markers[i] = marker
        local shown, centerX, centerY = PlaceMarker(marker, unit, playerX, playerY, playerInstance, radius, rotate, facing)
        if shown then
            -- only a dot that is drawn needs its colour; a hidden one gets its colour again when it is shown
            local r, g, b, a = UnitColor(unit)
            marker.dot:SetVertexColor(r, g, b, a)
        end
        if centerX and centerY then
            local dx, dy = cursorX - centerX, cursorY - centerY
            local distance = dx * dx + dy * dy
            -- the unit already being hovered gets a wider radius: a moving unit (or a map that turns with you) must not
            -- slip in and out of the 12 px circle every poll, which made the tooltip blink
            local radiusHere = (hoveredGUID and marker.guid == hoveredGUID) and KEEP_RADIUS or HOVER_RADIUS
            if distance <= radiusHere * radiusHere and (not nearestDistance or distance < nearestDistance) then
                nearest, nearestDistance = marker, distance
            end
        end
    end
    for i = #units + 1, #markers do markers[i]:Hide() end

    if nearest then
        ShowUnitTooltip(nearest, nearest.unit)
        misses = 0
    elseif hoveredMarker then
        -- a short grace period: one poll without a hit (unit position missing for a moment) does not hide the tooltip
        misses = misses + 1
        if misses >= MISS_POLLS then HideUnitTooltip() end
    end
end

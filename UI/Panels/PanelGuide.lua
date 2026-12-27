-- PanelGuide.lua : the herb / ore guide shown in Nav > Skill ("Guide" button).
-- List of every herb or ore  ->  click one  ->  skill levels and suggested zones  ->  click a zone to open its map.
local _, GT = ...

local BAND_TEXT = "|cffff8040%d|r  |cffffff00%d|r  |cff40bf40%d|r  |cff999999%d|r"

local function Line(parent, y, font)
    local fs = GT.Font(parent, nil, "OVERLAY", font)
    fs:SetPoint("TOPLEFT", 2, y)
    fs:SetWidth(284)
    fs:SetJustifyH("LEFT")
    return fs
end

local function NewRow(list)
    local row = CreateFrame("Button", nil, list)
    row:EnableMouse(true)
    local hover = row:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints()
    hover:SetTexture("Interface\\Buttons\\WHITE8X8")
    hover:SetVertexColor(1, 1, 1, 0.08)
    row.name = Line(row, -2, "GameFontNormalSmall")
    row.name:SetWidth(210)
    row.right = GT.Font(row, nil, "OVERLAY", "GameFontHighlightSmall")
    row.right:SetPoint("TOPRIGHT", -2, -2)
    row.info = Line(row, -17, "GameFontDisableSmall")
    row.info:SetWidth(272)
    row.info:SetHeight(12)
    return row
end

-- builds the view inside `parent`; returns { frame, SetProfession(name), Refresh() }
function GT.BuildGuideView(parent)
    local view = { frame = CreateFrame("Frame", nil, parent) }
    view.frame:SetAllPoints(parent)
    local profession, selected = "Herbalism", nil

    local listPane = CreateFrame("Frame", nil, view.frame)
    listPane:SetAllPoints(view.frame)
    local detail = CreateFrame("Frame", nil, view.frame)
    detail:SetAllPoints(view.frame)
    detail:Hide()

    local Refresh

    local nodeList = GT:CreateScrollList(listPane, 288, 170, 34,
        function(list)
            local row = NewRow(list)
            row:SetScript("OnClick", function(self)
                if not self.item then return end
                selected = self.item
                Refresh()
            end)
            return row
        end,
        function(row, key)
            local r, g, b = GT.SkillColor(key)
            local skill = GT.SKILLS[key]
            row.name:SetText(GT.ItemTag(key) .. " " .. GT.TR(GT.nodes[key].label))
            row.name:SetTextColor(r, g, b)
            row.right:SetText(skill[2] and (skill[1] .. "-" .. skill[2]) or tostring(skill[1]))
            local names = {}
            for _, zone in ipairs(GT.GuideZones(key)) do names[#names + 1] = zone.name end
            row.info:SetText(table.concat(names, ", "))
        end)
    nodeList:SetPoint("TOPLEFT", listPane, "TOPLEFT", 0, -98)

    -- "Farm next" card above the list
    local nextZone
    local nextTitle = Line(listPane, -30, "GameFontNormal")
    nextTitle:SetWidth(196)
    nextTitle:SetHeight(14)
    local nextInfo = Line(listPane, -48, "GameFontHighlightSmall")
    nextInfo:SetHeight(44)
    nextInfo:SetJustifyV("TOP")
    local farm = GT:CreateFlatButton(listPane, GT.TR("Farm this"), 82, 20)
    farm:SetPoint("TOPRIGHT", 0, -27)
    farm:SetScript("OnClick", function()
        if not nextZone then return end
        GT.GuideFarm(nextZone)
        Refresh()
    end)

    Line(listPane, -272, "GameFontDisableSmall"):SetText(GT.TR("Click a herb or ore for its best zones."))

    local back = GT:CreateFlatButton(detail, GT.TR("< Back"), 70, 20)
    back:SetPoint("TOPLEFT", 0, -28)
    back:SetScript("OnClick", function() selected = nil; Refresh() end)
    local title = Line(detail, -54, "GameFontNormal")
    local skillLine = Line(detail, -72, "GameFontHighlightSmall")
    local bandLine = Line(detail, -87, "GameFontHighlightSmall")
    local note = Line(detail, -102, "GameFontDisableSmall")
    note:SetHeight(26)
    local zonesTitle = Line(detail, -132, "GameFontNormalSmall")
    zonesTitle:SetText(GT.TR("Best zones (click to open the map)"))

    local zoneList = GT:CreateScrollList(detail, 288, 136, 34,
        function(list)
            local row = NewRow(list)
            row:SetScript("OnClick", function(self)
                if self.item then GT.OpenZoneMap(self.item.mapID, { selected }) end
            end)
            return row
        end,
        function(row, zone)
            local name = zone.name
            if zone.faction == "A" then name = name .. " |cff5599ff(A)|r"
            elseif zone.faction == "H" then name = name .. " |cffff5555(H)|r" end
            row.name:SetText(name)
            row.right:SetText(GT.TR("Open map"))
            local parts = {}
            if zone.low then parts[#parts + 1] = GT.TRF("Zone level %d-%d", zone.low, zone.high) end
            parts[#parts + 1] = GT.TRF("your known spots: %d", zone.spots)
            row.info:SetText(table.concat(parts, "  -  "))
        end)
    zoneList:SetPoint("TOPLEFT", detail, "TOPLEFT", 0, -148)
    Line(detail, -288, "GameFontDisableSmall"):SetText(GT.TR("Classic (1-300) suggestions. Tick the item in Nodes to see its pins."))

    Refresh = function()
        listPane:SetShown(not selected)
        detail:SetShown(selected ~= nil)
        if not selected then
            nodeList:SetItems(GT.GuideKeys(profession == "Mining" and "ore" or "herb"))
            local reason
            nextZone, reason = GT.GuideRecommend(profession)
            farm:SetShown(nextZone ~= nil)
            if nextZone then
                nextTitle:SetText(GT.TRF("Farm next: %s", nextZone.name))
                local names = {}
                for _, key in ipairs(nextZone.keys) do names[#names + 1] = GT.TR(GT.nodes[key].label) end
                local text = table.concat(names, ", ")
                if nextZone.low then
                    text = GT.TRF("Zone level %d-%d", nextZone.low, nextZone.high) .. "\n" .. text
                end
                nextInfo:SetText(text)
            else
                nextTitle:SetText(GT.TR("Farm next"))
                nextInfo:SetText(reason)
            end
            return
        end
        local required, yellow, green, grey = GT.SkillBands(selected)
        title:SetText(GT.ItemTag(selected) .. " " .. GT.TR(GT.nodes[selected].label))
        local r, g, b = GT.SkillColor(selected)          -- 4th value is the band name, not an alpha
        title:SetTextColor(r, g, b)
        skillLine:SetText(GT.TRF("Needs %s", GT.SkillText(selected)))
        bandLine:SetText(GT.TR("Skill-up colours:") .. " " .. string.format(BAND_TEXT, required, yellow, green, grey))
        note:SetText(GT.GUIDE_NOTES[selected] and GT.TR(GT.GUIDE_NOTES[selected]) or "")
        zoneList:SetItems(GT.GuideZones(selected))
    end
    view.Refresh = Refresh

    function view.SetProfession(value)
        if value ~= profession then
            profession, selected = value, nil
            nodeList:SetOffset(0)
        end
        Refresh()
    end

    view.frame:Hide()
    return view
end

-- Dropdown.lua : flat dropdown box (no Blizzard dropdown template)
--   dd = GT:CreateDropdown(parent, w, h, items, onSelect [, maxRows [, rowH [, multiSelect [, opts]]]])
--   items    : strings or { text, count, tooltip, checked, checkable, dot, font, color }
--              color = { r, g, b } colours the entry's text (unless it is the picked entry of a single-select list)
--              dot = { r, g, b } draws a small colour mark before the text (the item's kind)
--   onSelect(index, text, checked) runs when the user picks one
--   maxRows  : rows shown before the list scrolls (default 10)
--   rowH     : height of one list row (default 18; the minimized bar uses a smaller one)
--   multiSelect : keep the list open and show a checkbox in each row; only the check box picks (a click on the text does nothing)
--   opts (optional table):
--     search = true | false   a search box at the top of the list (default: shown when there are more than SEARCH_MIN entries)
--     bulk   = function(checked, indices)   "All" / "None" buttons at the bottom; they act on the visible checkable rows
--     text   = function(index, text)        a click on the name (not the check box) of a multi-select row
--   dd:SetItems(list)        replace the entries at any time
--   dd:SetSelected(index)    set the shown entry (single select)
--   dd:SetMultiLabel(text)   the label of a multi-select box
--   dd:SetFilter(text)       filter the list by text (the search box calls this)
--   dd:Close()               hide the list
local _, GT = ...

local FLAT = "Interface\\Buttons\\WHITE8X8"
local DEFAULT_ROW_H = 18
local SEARCH_MIN = 8            -- the search box appears when the list has more entries than this
local SEARCH_H, FOOT_H = 18, 18 -- height of the search box and of the All / None row
local GAP = 4                   -- space around the search box and the footer

-- one list entry in the shape the rows use; strings and tables both come through here
local function normalize(item, i)
    if type(item) == "table" then
        return { index = i, text = item.text, count = item.count, tooltip = item.tooltip, font = item.font,
            checked = item.checked == true, checkable = item.checkable ~= false, dot = item.dot, color = item.color }
    end
    return { index = i, text = item, checked = false, checkable = true }
end

function GT:CreateDropdown(parent, w, h, items, onSelect, maxRows, rowH, multiSelect, opts)
    maxRows = maxRows or 10
    opts = opts or {}
    local ROW_H = rowH or DEFAULT_ROW_H
    local dd = self:CreateFlatButton(parent, "", w, h)
    dd.items = items
    dd.multiSelect = multiSelect == true
    dd.filter = ""                    -- lower-case text the list is filtered by ("" = everything)
    dd.visibleIndices = {}            -- indices of the checkable rows currently listed (for the bulk buttons)

    dd.label:ClearAllPoints()
    dd.label:SetPoint("LEFT", 8, 0)
    dd.label:SetPoint("RIGHT", -18, 0)
    dd.label:SetJustifyH("LEFT")
    dd.label:SetWordWrap(false)
    GT.MakeFitting(dd.label, w - 26)          -- room for the left margin and arrow

    dd.arrow = GT.Font(dd, nil, "OVERLAY", "GameFontNormalSmall")
    dd.arrow:SetPoint("RIGHT", -6, 0)
    dd.arrow:SetText("v")

    dd.countLabel = GT.Font(dd, nil, "OVERLAY", "GameFontDisableSmall")
    dd.countLabel:SetPoint("RIGHT", dd.arrow, "LEFT", -5, 0)
    dd.countLabel:SetWidth(34)
    dd.countLabel:SetJustifyH("RIGHT")

    -- popup list
    -- The list hangs on UIParent, not on the dropdown: the minimized bar is a toplevel frame, and WoW re-levels every
    -- child of a toplevel frame when it is clicked, which dropped the open list under the click catcher (so a click
    -- on an item closed the list).  It is anchored to the dropdown and takes over its scale instead.
    local list = self:CreateFlatFrame(nil, UIParent, w, 2 + ROW_H)
    list:SetPoint("TOPLEFT", dd, "BOTTOMLEFT", 0, -1)
    list:SetClampedToScreen(true)
    list:SetFrameStrata("TOOLTIP")
    list:SetFrameLevel(50)
    list:Hide()
    dd.list = list
    dd.listBase = 50                  -- the list's own frame level (the Groups frame raises it above its chips)

    -- invisible full-screen catcher: click anywhere else to close the list
    local catcher = CreateFrame("Button", nil, UIParent)
    catcher:SetAllPoints(UIParent)
    catcher:SetFrameStrata("TOOLTIP")
    catcher:SetFrameLevel(49)
    catcher:RegisterForClicks("AnyUp")
    catcher:Hide()
    catcher:SetScript("OnClick", function() list:Hide() end)

    -- Stacks everything of the list above the catcher with fixed levels.  The catcher is never Raise()d: that put it
    -- above the rows (every dropdown has its own catcher, so the levels kept growing), and a click on an item's name
    -- then closed the list instead of reaching the row.  A toplevel parent (the bar) re-levels its children when it is
    -- clicked, so this runs on every show.  Levels: list = base, scroll = +1, rows / search / footer = +2, check box = +3.
    local function restack()
        local base = math.max(dd.listBase or 50, catcher:GetFrameLevel() + 1)
        list:SetFrameLevel(base)
        if dd.scroll then
            dd.scroll:SetFrameLevel(base + 1)
            for _, r in ipairs(dd.scroll.rows) do
                r:SetFrameLevel(base + 2)
                if r.box then r.box:SetFrameLevel(base + 3) end
            end
            if dd.scroll.bar then dd.scroll.bar:SetFrameLevel(base + 3) end
        end
        if dd.searchBox then dd.searchBox:SetFrameLevel(base + 2) end
        if dd.footer then dd.footer:SetFrameLevel(base + 2) end
    end
    dd.Restack = restack

    local function matchScale()
        local ds, us = dd:GetEffectiveScale(), UIParent:GetEffectiveScale()
        if ds and us and us > 0 then list:SetScale(ds / us) end
    end
    dd:HookScript("OnHide", function() list:Hide() end)      -- the bar / Groups frame went away: so does its list
    list:SetScript("OnShow", function()
        matchScale()
        catcher:Show()
        restack()
        dd.arrow:SetText("^")
    end)
    list:SetScript("OnHide", function()
        catcher:Hide()
        dd.arrow:SetText("v")
        if dd.searchBox then dd.searchBox:ClearFocus() end
    end)

    -- the entry a row stands for is chosen here (mouse click or the Enter key in the search box)
    local function pick(it)
        if dd.multiSelect then
            if onSelect then onSelect(it.index, it.text, not it.checked) end
            return
        end
        dd:SetSelected(it.index)
        list:Hide()
        if onSelect then onSelect(it.index, it.text) end
    end

    local function createRow(parentList)
        local row = CreateFrame("Button", nil, parentList)
        local hl = row:CreateTexture(nil, "BACKGROUND")
        hl:SetAllPoints()
        hl:SetTexture(FLAT)
        hl:SetVertexColor(unpack(GT.colors.hover))
        hl:Hide()
        -- left accent bar marks the entry picked in a single-select list
        row.accent = row:CreateTexture(nil, "OVERLAY")
        row.accent:SetWidth(2)
        row.accent:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
        row.accent:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
        row.accent:SetColorTexture(0.2, 0.85, 0.35, 1)
        row.accent:Hide()
        -- small colour square for the item's kind
        row.dot = row:CreateTexture(nil, "ARTWORK")
        row.dot:SetSize(6, 6)
        row.dot:Hide()
        row.text = GT.Font(row, nil, "OVERLAY", "GameFontHighlightSmall")
        row.text:SetPoint("LEFT", 7, 0)
        row.text:SetPoint("RIGHT", -43, 0)
        row.text:SetJustifyH("LEFT")
        row.text:SetWordWrap(false)
        row.checkBorder = row:CreateTexture(nil, "ARTWORK")
        row.checkBorder:SetSize(12, 12)
        row.checkBorder:SetPoint("LEFT", 4, 0)
        row.checkBorder:SetColorTexture(0.65, 0.65, 0.65, 1)
        row.checkBorder:Hide()
        row.checkFill = row:CreateTexture(nil, "OVERLAY")
        row.checkFill:SetPoint("TOPLEFT", row.checkBorder, "TOPLEFT", 2, -2)
        row.checkFill:SetPoint("BOTTOMRIGHT", row.checkBorder, "BOTTOMRIGHT", -2, 2)
        row.checkFill:SetColorTexture(0.04, 0.04, 0.04, 1)
        row.checkFill:Hide()
        row.checkMark = row:CreateTexture(nil, "OVERLAY")
        row.checkMark:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
        row.checkMark:SetSize(14, 14)
        row.checkMark:SetPoint("CENTER", row.checkBorder)
        row.checkMark:SetVertexColor(0.2, 1, 0.2, 1)
        row.checkMark:Hide()
        row.count = GT.Font(row, nil, "OVERLAY", "GameFontDisableSmall")
        row.count:SetPoint("RIGHT", -8, 0)
        row.count:SetWidth(34)
        row.count:SetJustifyH("RIGHT")
        row:RegisterForClicks("LeftButtonUp")
        row:SetScript("OnEnter", function(rowFrame)
            hl:SetVertexColor(unpack(GT.colors.hover))
            hl:Show()
            local item = rowFrame.item
            if item and item.tooltip then
                GT.Tip:SetOwner(rowFrame, "ANCHOR_RIGHT")
                GT.Tip:AddLine(item.text)
                GT.Tip:AddLine(GT.TR(item.tooltip), 0.85, 0.85, 0.85, true)
                GT.Tip:Show()
            end
        end)
        row:SetScript("OnLeave", function() hl:Hide(); GT.Tip:Hide() end)
        row:SetScript("OnClick", function(rowFrame)
            local it = rowFrame.item
            if not it then return end
            -- multi-select rows with a check box: the box ticks it (see below); the text calls opts.text
            if dd.multiSelect and it.checkable ~= false then
                if opts.text then opts.text(it.index, it.text) end
                return
            end
            pick(it)
        end)
        if dd.multiSelect then
            -- the check box is its own click target, a little larger than the square
            -- (it stays inside its own row: on the short rows of the bar a taller box covered the rows next to it)
            local box = CreateFrame("Button", nil, row)
            row.box = box
            box:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
            box:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
            box:SetWidth(20)
            box:SetScript("OnClick", function()
                local it = row.item
                if it then pick(it) end
            end)
            -- hovering the box keeps the row's highlight and tooltip (the box sits on top of the row)
            box:SetScript("OnEnter", function() row:GetScript("OnEnter")(row) end)
            box:SetScript("OnLeave", function() row:GetScript("OnLeave")(row) end)
        end
        return row
    end

    local function updateRow(row, it)
        if it.font then
            local _, size, flags = row.text:GetFont()
            pcall(row.text.SetFont, row.text, it.font, size or 12, flags)
            row.text.fitFont = it.font
        else
            row.text.fitFont = nil
        end
        row.text:SetText(it.text)

        -- text starts after the checkbox (multi) and after the colour mark (when the item has one)
        local multi = dd.multiSelect
        local textX = multi and 22 or 7
        if it.dot then
            local dotX = multi and 20 or 7
            row.dot:ClearAllPoints()
            row.dot:SetPoint("LEFT", dotX, 0)
            row.dot:SetColorTexture(it.dot[1], it.dot[2], it.dot[3], 1)
            row.dot:Show()
            textX = dotX + 9
        else
            row.dot:Hide()
        end
        row.text:ClearAllPoints()
        row.text:SetPoint("LEFT", textX, 0)
        if it.count ~= nil then
            row.text:SetPoint("RIGHT", -43, 0)
            row.count:SetText(tostring(it.count))
        else
            row.text:SetPoint("RIGHT", -2, 0)
            row.count:SetText("")
        end

        local showCheck = multi and it.checkable ~= false
        local checked = showCheck and it.checked == true
        row.checkBorder:SetShown(showCheck)
        row.checkFill:SetShown(showCheck)
        row.checkBorder:SetVertexColor(checked and 0.2 or 0.65, checked and 1 or 0.65, checked and 0.2 or 0.65, 1)
        row.checkMark:SetShown(checked)

        -- the picked entry: green accent bar and gold text (single select); light skins use their text colour
        local picked = (not multi) and it.index == dd.selected
        row.accent:SetShown(picked)
        local tc = GT.colors and GT.colors.text
        if picked then
            if tc then
                local a = GT.colors.active
                row.text:SetTextColor(a[1], a[2], a[3])
            else
                row.text:SetTextColor(1, 0.82, 0)
            end
        elseif it.color then
            row.text:SetTextColor(it.color[1], it.color[2], it.color[3])
        elseif tc then
            row.text:SetTextColor(tc[1], tc[2], tc[3])
        else
            row.text:SetTextColor(1, 1, 1)
        end
    end

    local scroll = self:CreateScrollList(list, w - 2, ROW_H * maxRows, ROW_H, createRow, updateRow)
    scroll:SetPoint("TOPLEFT", list, "TOPLEFT", 1, -1)
    dd.scroll = scroll

    -- search box (top of the list)
    local searchBox = CreateFrame("EditBox", nil, list)
    searchBox:SetHeight(SEARCH_H)
    searchBox:SetPoint("TOPLEFT", list, "TOPLEFT", GAP, -(1 + GAP))
    searchBox:SetPoint("TOPRIGHT", list, "TOPRIGHT", -GAP, -(1 + GAP))
    searchBox:SetAutoFocus(false)
    searchBox:SetFontObject("GameFontHighlightSmall")
    searchBox:SetTextInsets(6, 6, 0, 0)
    searchBox:SetMaxLetters(40)
    local sbBg = searchBox:CreateTexture(nil, "BACKGROUND")
    sbBg:SetAllPoints()
    sbBg:SetTexture(FLAT)
    sbBg:SetVertexColor(0.04, 0.04, 0.04, 1)
    local placeholder = GT.Font(searchBox, nil, "OVERLAY", "GameFontDisableSmall")
    placeholder:SetPoint("LEFT", 6, 0)
    placeholder:SetText(GT.TR("Search"))
    searchBox:SetScript("OnTextChanged", function(eb)
        placeholder:SetShown(eb:GetText() == "")
        dd:SetFilter(eb:GetText())
    end)
    searchBox:SetScript("OnEscapePressed", function(eb)
        if eb:GetText() ~= "" then
            eb:SetText("")
        else
            eb:ClearFocus()
            list:Hide()
        end
    end)
    searchBox:SetScript("OnEnterPressed", function(eb)
        -- Enter picks the entry when the filter leaves exactly one
        local data = scroll.items
        if #data == 1 then
            pick(data[1])
            eb:ClearFocus()
        end
    end)
    dd.searchBox = searchBox

    -- shown when the filter matches nothing
    local empty = GT.Font(list, nil, "OVERLAY", "GameFontDisableSmall")
    empty:SetText(GT.TR("No matches"))
    empty:Hide()

    -- All / None buttons (multi-select with opts.bulk)
    local footer = CreateFrame("Frame", nil, list)
    footer:SetSize(w - 2 * GAP, FOOT_H)
    footer:SetPoint("BOTTOMLEFT", list, "BOTTOMLEFT", GAP, GAP)
    local half = math.floor((w - 3 * GAP) / 2)
    local function bulkButton(label, checked, anchor)
        local b = self:CreateFlatButton(footer, GT.TR(label), half, FOOT_H)
        b:SetPoint(anchor, footer, anchor, 0, 0)
        b:SetScript("OnClick", function()
            if opts.bulk then opts.bulk(checked, dd.visibleIndices) end
        end)
        return b
    end
    bulkButton("All", true, "LEFT")
    bulkButton("None", false, "RIGHT")
    footer:Hide()
    dd.footer = footer

    local function searchOn()
        if opts.search ~= nil then return opts.search == true end
        return #dd.items > SEARCH_MIN
    end
    local function bulkOn()
        return dd.multiSelect and type(opts.bulk) == "function"
    end

    -- sizes the list and places the scroll area between the search box and the footer
    local function layout(shown)
        local top = searchOn() and (SEARCH_H + 2 * GAP) or 0
        local bottom = bulkOn() and (FOOT_H + 2 * GAP) or 0
        list:SetHeight(2 + top + bottom + ROW_H * shown)
        scroll:ClearAllPoints()
        scroll:SetPoint("TOPLEFT", list, "TOPLEFT", 1, -(1 + top))
        scroll:SetHeight(ROW_H * shown)
        searchBox:SetShown(searchOn())
        footer:SetShown(bulkOn())
        empty:ClearAllPoints()
        empty:SetPoint("TOPLEFT", list, "TOPLEFT", GAP + 6, -(1 + top + 6))
    end

    -- rebuilds the rows from the items that match the filter (the index of each row is its place in dd.items)
    local function rebuild()
        local data, checkable, n = {}, {}, 0
        local q = dd.filter
        for i, item in ipairs(dd.items) do
            local row = normalize(item, i)
            if q == "" or tostring(row.text or ""):lower():find(q, 1, true) then
                n = n + 1
                data[n] = row
                if row.checkable ~= false then checkable[#checkable + 1] = i end
            end
        end
        dd.visibleIndices = checkable
        scroll:SetItems(data)
        empty:SetShown(n == 0)
        layout(math.max(1, math.min(n, maxRows)))
    end

    -- puts the picked entry at the top of the list when the list opens
    local function scrollToSelected()
        local pos = 1
        for i, row in ipairs(scroll.items) do
            if row.index == dd.selected then pos = i; break end
        end
        scroll:SetOffset(math.max(0, pos - 1))
    end

    function dd:SetItems(newItems)
        self.items = newItems
        rebuild()
    end

    function dd:SetFilter(text)
        self.filter = string.lower(text or "")
        rebuild()
        scroll:SetOffset(0)
    end

    function dd:Close()
        list:Hide()
    end

    -- the frame level the list sits at (default 50); the rows, search box and footer follow it
    function dd:SetListLevel(level)
        self.listBase = level
        if list:IsShown() then restack() end
    end

    function dd:SetSelected(index)
        self.selected = index
        local item = self.items[index]
        local font = type(item) == "table" and item.font or nil
        if font then
            local _, size, flags = self.label:GetFont()
            pcall(self.label.SetFont, self.label, font, size or 12, flags)
            self.label.fitFont = font
        else
            self.label.fitFont = nil
        end
        self.label:SetText(type(item) == "table" and (item.text or "") or item or "")
        self.label:SetPoint("RIGHT", -18, 0)
        GT.MakeFitting(self.label, w - 26)
        self.countLabel:SetText("")
        scroll:Update()
    end

    function dd:SetMultiLabel(text)
        self.selected = nil
        self.multiLabel = text or ""
        self.label:SetText(self.multiLabel)
        self.label:SetPoint("RIGHT", -18, 0)
        GT.MakeFitting(self.label, w - 26)
        self.countLabel:SetText("")
    end

    dd:SetScript("OnClick", function()
        if list:IsShown() then list:Hide(); return end
        -- open with a fresh filter; a single-select list shows the picked entry at the top
        if searchBox:GetText() ~= "" then searchBox:SetText("") end
        if not dd.multiSelect then scrollToSelected() end
        list:Show()
    end)

    dd:SetItems(items)
    return dd
end

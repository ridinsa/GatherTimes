-- MiniBar.lua : the "minimized" bar.  The "-" button in the main window's title bar hides the window and shows
-- this bar instead: one full-width line docked at the top of the screen, like Titan Panel, with a smaller panel
-- centered directly below it for FPS and ping.  While they are shown the game's top frames are moved down
-- under both (UI\BarDock.lua); when the window comes back they return to normal.
-- Design: on the left a dropdown to pick the item (same as the main window), then groups sorted by item name:
--   [|Copper G1   Ready ]  [|Copper G2   Waiting 3:41]  [|Tin G1   Idle]
-- (with several different items on the bar each chip also shows the item's icon, e.g. "[icon] G1"; option chipItemIcons)
-- a coloured edge in the item's colour, the group, its status and timer, and a thin bar along the bottom that is
-- full while the group is ready and drains as the respawn gets closer.  On the right, aligned to the right edge:
-- the bags (while one item is picked) and the session gold, then the red "x" button.  Chips that do not fit are
-- replaced by "+N more".  The chips all have the same fixed width (sized for the current font style and size; no
-- shrinking or clipping of the text).  A right-click on the bar brings the main window back (GT:OpenMainFrame).
-- Look options (right-click the "-" button > Minimize settings):
--   * bar size (ui.barScale) and background opacity (cfg miniBgAlpha, percent; the bar and chip backgrounds only, text stays solid)
--   * auto-fade: fade the whole bar while in combat (miniFadeCombat) and / or while the mouse is not over it (miniFadeMouse)
--     down to miniFadeAlpha percent; the mouse over the bar always brings it back to full strength
--   * urgency colours (miniUrgencyColors): the progress bar of a waiting chip goes white, then yellow, then red as the timer drops
-- State (GatherTimesDB._ui): minimized (bool), barDock (bool, push the game frames down).
local _, GT = ...

local FLAT = "Interface\\Buttons\\WHITE8X8"
local BAR_H = 24            -- height of the bar
local CELL_H, GAP = 20, 4   -- chip height, gap between chips
local BAG_BTN_H = 18        -- height of the "<" / ">" button
local ICON_SIZE, ICON_GAP = 16, 4   -- the picked item's icon, before the button
local DD_W, DD_H = 100, 20   -- item dropdown on the left (same choices as the main window)
local DD_ROW_H = 14        -- its list rows are shorter than the main window's (18)
local XP_BTN_W = 30         -- the "XP" button right after the dropdown (GatherTimes_XP\MiniXP.lua)
local LEAD = 6 + DD_W + 4 + XP_BTN_W + 10   -- where the chips start: padding + dropdown + XP button + a little air
local PAD = 6               -- left padding
local BTN_W = 18            -- the red "x" button
local MUTE_W = GT.ICON_FONT_ENABLED and BTN_W or 46   -- the mute button: an icon, or the words "Sound" / "Muted"
local EDGE_W = 3            -- coloured edge on the left of a chip
local PROG_H = 2            -- progress bar along the bottom of a chip
local TEXT_PAD, MID_GAP = 6, 14
local RIGHT_GAP = 6        -- tighter gap used between the right-hand items (counts strip, ">" button, gold, x)
local PERF_PAD = 12
local IN_GAP = 5            -- space between the group name and its status inside a chip (was MID_GAP)
local MAX_ITEMS = 60        -- chips considered (paged with the "<" ">" buttons when they do not fit on the bar)
local PAGE_BTN_W = 16       -- the "<" / ">" page buttons next to "+N more"
local BLINK_SECS = 30        -- a chip starts blinking when its timer is at or below this many seconds (cfg: miniBlinkSecs, 0 = off)
local FAST_SECS = 5          -- ... and blinks faster in the last few seconds
local YELLOW_SECS = 60       -- urgency colours: the progress bar turns yellow at or below this many seconds ...
local RED_SECS = 15          -- ... and red at or below this many (white above)
local FADE_IN, FADE_OUT = 4, 1.5    -- fade speed (alpha units per second) when the bar comes back / goes faint
local GOLD, GREY, WHITE = "|cffffd100", "|cff9a9a9a", "|cffffffff"

-- One reused record per chip (a new table per group per second would be garbage).
local recs = {}
-- scratch for the status column width (Layout): statuses measured this pass, and the two sample digits
local seenWithTimer, seenNoTimer = {}, {}
local SAMPLE_DIGITS = { "8", "0" }
local function Rec(i)
    local r = recs[i]
    if not r then r = {}; recs[i] = r end
    return r
end

-- progress bar colour of a waiting chip by time left: white, then yellow, then red
local function UrgencyColor(left)
    local c = GT.cfg and GT.cfg() or {}
    local red, yellow = c.miniRedSecs or RED_SECS, c.miniYellowSecs or YELLOW_SECS   -- set in the Minimize panel (Chips)
    if left <= red then return 1, 0.25, 0.25 end
    if left <= yellow then return 1, 0.82, 0 end
    return 1, 1, 1
end

-- reused scratch tables for item-name ordering (no per-refresh sort records)
local sortOrder, sortRank, sortLeft, sortName, sortKey, sortGroup, sortItems, idleItems =
    {}, {}, {}, {}, {}, {}, {}, {}

-- Collects what the bar shows from the same source as the table (GT.BuildMainItems).
-- Returns: number of chips (records are in recs), total groups, bags text, gold text, count item id, idle groups hidden.
function GT.BuildMiniBarData()
    local items, _, only = GT.BuildMainItems()
    local n = 0
    local total = #items
    local cfgOpt = (GT.cfg and GT.cfg()) or {}
    -- optional: leave out idle groups (no timer running and nothing ready); only running / ready groups remain
    local idleHidden = 0
    if cfgOpt.miniHideIdle == true and total > 0 then
        local k = 0
        for i = 1, total do
            local it = items[i]
            if (it.ready or 0) + (it.waiting or 0) > 0 then
                k = k + 1
                idleItems[k] = it
            end
        end
        for i = k + 1, #idleItems do idleItems[i] = nil end
        idleHidden = total - k
        items, total = idleItems, k
    end
    -- Items are always grouped alphabetically. The optional urgency order is only within each item.
    -- Sort BEFORE the MAX_ITEMS cut so each item stays together on the bar and in the Groups frame.
    if total > 1 then
        local urgency = cfgOpt.miniSortUrgency ~= false
        local uiDB = GatherTimesDB and GatherTimesDB._ui
        local first = uiDB and uiDB.mainFirst       -- the item clicked by its name goes before the others
        local order = sortOrder
        for i = 1, total do order[i] = i end
        for i = total + 1, #order do order[i] = nil end
        for i = 1, total do
            local it = items[i]
            local def = GT.nodes[it.key]
            sortName[i] = string.lower((def and def.label) or it.key or "")
            sortKey[i] = it.key or ""
            sortGroup[i] = it.gi or i
            local rank, left
            if (it.ready or 0) > 0 then rank, left = 0, 0
            elseif it.minLeft then rank, left = 1, it.minLeft
            else rank, left = 2, 0 end
            sortRank[i], sortLeft[i] = rank, left
        end
        table.sort(order, function(a, b)
            if first and sortKey[a] ~= sortKey[b] and (sortKey[a] == first or sortKey[b] == first) then
                return sortKey[a] == first
            end
            if sortName[a] ~= sortName[b] then return sortName[a] < sortName[b] end
            if sortKey[a] ~= sortKey[b] then return sortKey[a] < sortKey[b] end
            if urgency then
                local ra, rb = sortRank[a], sortRank[b]
                if ra ~= rb then return ra < rb end
                local la, lb = sortLeft[a], sortLeft[b]
                if la ~= lb then return la < lb end
            end
            if sortGroup[a] ~= sortGroup[b] then return sortGroup[a] < sortGroup[b] end
            return a < b
        end)
        for i = 1, total do sortItems[i] = items[order[i]] end
        for i = total + 1, #sortItems do sortItems[i] = nil end
        items = sortItems
    end
    if total > 0 then
        n = math.min(total, MAX_ITEMS)
        -- several different items on the bar: every chip gets its item's icon in front of the group
        -- ("[icon] G1"), so a Gromsblood chip cannot be mistaken for another herb or ore (option cfg.chipItemIcons)
        local multiItems = false
        if cfgOpt.chipItemIcons ~= false then
            local first = items[1].key
            for i = 2, total do
                if items[i].key ~= first then multiItems = true; break end
            end
        end
        for i = 1, n do
            local it, r = items[i], Rec(i)
            local col = GT.Col(it.key)
            local status, sr, sg, sb = GT.MainRowStatus(it)
            -- label: the short group name ("G2"); the timer is the status; the node count follows (auto width)
            r.label, r.lr, r.lg, r.lb = (it.glabel or it.text), col[1], col[2], col[3]
            local tag = multiItems and GT.ItemTag(it.key)
            r.disp = tag and (tag .. " " .. r.label) or r.label        -- what the chip shows; r.label stays the group name (tooltips)
            r.count = (it.ready or 0) + (it.waiting or 0)
            r.nReady, r.nWaiting = it.ready or 0, it.waiting or 0
            r.key, r.gi = it.key, it.gi
            r.status = status
            -- "Idle" and "Ready" stay as words.  While nodes are waiting the status is the soonest timer; if some
            -- of them are ready too, "+N" in front says how many (e.g. "+1 12:34 /2"), see StatusText
            if it.waiting > 0 then
                r.status = (it.ready > 0) and ("+" .. it.ready) or ""
            end
            r.sr, r.sg, r.sb = sr, sg, sb
            r.timer = it.minLeft and GT.FormatMmss(it.minLeft) or nil
            -- nearly respawned: the chip blinks (only while a timer is running and has not reached 0)
            local cfg = GT.cfg and GT.cfg()
            local blinkAt = cfg and cfg.miniBlinkSecs
            if blinkAt == nil then blinkAt = BLINK_SECS end
            r.blink = (blinkAt > 0 and it.minLeft and it.minLeft > 0 and it.minLeft <= blinkAt) and true or false
            r.fast = r.blink and it.minLeft <= FAST_SECS
            -- bar along the bottom: full while ready, otherwise the share of the respawn time that is left
            local frac
            if it.ready > 0 and it.waiting == 0 then
                frac = 1
            elseif it.minLeft then
                local def = GT.nodes[it.key]
                local t = def and def.timer
                frac = (t and t > 0) and math.max(0, math.min(1, it.minLeft / t)) or nil
            end
            r.frac = frac
            -- colour tiers for the progress bar (option): only while a timer is running, ready stays green
            if cfg and cfg.miniUrgencyColors ~= false and it.waiting > 0 and it.minLeft then
                r.pr, r.pg, r.pb = UrgencyColor(it.minLeft)
            else
                r.pr, r.pg, r.pb = nil, nil, nil
            end
        end
    end

    local bags
    local def = only and GT.nodes[only]
    local countId = def and (def.countId or def.id)
    if countId and GetItemCount then
        bags = "< |cffffd100" .. (GetItemCount(countId) or 0) .. "|r"     -- "<" opens the strip to the left
    else
        bags = "<"                                  -- nothing picked ("All checked"): the "<" still opens the strip
    end
    local gold = GT.SessionGoldText and GT.SessionGoldText(true)
    if gold == "" then gold = nil end
    return n, total, bags, gold, countId, idleHidden      -- countId: the item the bags text counts (its icon is shown)
end

-- every node timer of one group in the current zone, in loot order (ready = 0 or less)
function GT.GroupNodeTimers(key, gi, mapID)
    local out = {}
    local res = mapID and gi and GT.ComputeGroups(key, mapID)
    local group = res and res.groups[gi]
    if not group then return out end
    local inGroup = {}
    for _, sp in ipairs(group) do inGroup[sp] = true end
    for _, node in ipairs(GatherTimesDB[key]) do
        if node._left and node.mapID == mapID then
            local sp = GT.SpawnOfNode(key, node)
            if sp and inGroup[sp] then out[#out + 1] = { left = node._left, est = node.est, taken = node.taken, time = node.time or 0 } end
        end
    end
    -- oldest loot first
    table.sort(out, function(a, b) if a.time ~= b.time then return a.time < b.time end return a.left < b.left end)
    return out
end

-- chip tooltip: the group and the timer of every node taken in it (option: miniChipTip)
-- refresh = true: the tooltip of this chip is already open (called every second): only the texts change
local function ShowChipTip(owner, refresh)
    local r = owner.rec
    local def = r and r.key and GT.nodes[r.key]
    if not def then return end
    local list = GT.GroupNodeTimers(r.key, r.gi, C_Map.GetBestMapForUnit("player"))
    local tip = GT.Tip
    local skill = GT.SKILLS and GT.SKILLS[r.key]
    local skillText = skill and (skill[2] and (skill[1] .. "-" .. skill[2]) or tostring(skill[1]))
    local title = def.label .. " " .. (r.label or "") .. (skillText and (" (" .. skillText .. ")") or "")
    local shape = #list                                 -- the number of node lines (0 = the "no timer" line)
    if refresh and tip.owner == owner and tip.frame:IsShown()
        and owner.tipShape == shape then
        tip:SetLineTexts(1, title)
        if shape == 0 then tip:SetLineTexts(2, GT.TR("No timer running")) end
        for i, t in ipairs(list) do
            local text
            if t.left <= 0 then text = GT.TR("Ready")
            else text = (t.est and "~" or "") .. GT.FormatMmss(t.left) end
            tip:SetLineTexts(i + 1,
                GT.TRF(t.taken and "Taken by someone %s" or "Looted %s", date("%H:%M", t.time)), text)
        end
        tip:Show()
        return
    end
    -- below the hovered chip, sized to its content (the default placement: under the owner)
    tip:SetOwner(owner, "ANCHOR_BOTTOM")
    tip:AddLine(title, 1, 0.82, 0)
    if shape == 0 then tip:AddLine(GT.TR("No timer running"), 0.6, 0.6, 0.6) end
    for _, t in ipairs(list) do
        local text
        if t.left <= 0 then text = GT.TR("Ready")
        else text = (t.est and "~" or "") .. GT.FormatMmss(t.left) end
        tip:AddDoubleLine(GT.TRF(t.taken and "Taken by someone %s" or "Looted %s", date("%H:%M", t.time)), text,
            1, t.taken and 0.6 or 1, t.taken and 0.2 or 1, 1, 1, 1)
    end
    owner.tipShape = shape
    tip:Show()
end

-- ---------------------------------------------------------------- chips
local function BgAlpha()
    local c = GT.cfg and GT.cfg()
    local pct = c and tonumber(c.miniBgAlpha) or 95
    return math.max(0, math.min(100, pct)) / 100
end

-- the Groups frame while it shows the XP summary (XP mode + "G"): its own, lower opacity (cfg miniXPFrameAlpha, percent)
local function XPFrameAlpha()
    local c = GT.cfg and GT.cfg()
    local pct = c and tonumber(c.miniXPFrameAlpha) or 30
    return math.max(0, math.min(100, pct)) / 100
end

local function PaintChipBackgrounds(f)
    local c = GT.colors and GT.colors.button or { 0.16, 0.16, 0.16, 1 }
    local a = BgAlpha()
    -- chips were 0.9 when the bar background was 0.95: scale them with the slider (100 % = 0.95)
    local chipA = math.min(1, 0.9 * a / 0.95)
    for _, chip in ipairs(f.chips or {}) do chip.bg:SetVertexColor(c[1], c[2], c[3], chipA) end
    for _, chip in ipairs(f.popChips or {}) do chip.bg:SetVertexColor(c[1], c[2], c[3], chipA) end
end

-- Bar background: the skin paints the frame with colour alpha * gtSkinAlpha, so only that factor is changed here.
-- The border follows it, so a see-through bar does not keep a hard outline.
local function PaintBarBackground(f)
    if not f then return end
    local a = f.barHidden and 0 or BgAlpha()      -- Groups frame mode: the bar itself is invisible
    f.gtSkinAlpha = a / 0.95                     -- skin bg alpha is ~0.95 (0.98 on some skins): 100 % = the skin's own look
    if GT.SkinFrame then GT.SkinFrame(f, "bg") end
    local br, bg, bb = unpack((GT.colors and GT.colors.border) or { 0, 0, 0, 1 })
    f.gtBorderAlpha = math.min(1, a)             -- kept, so a skin repaint does not bring the solid border back
    f:SetBackdropBorderColor(br, bg, bb, math.min(1, a))
    -- the item dropdown, XP, "<" / ">" and "x" buttons follow the same opacity (their text stays solid)
    for _, b in ipairs({ f.dropdown, f.xpBtn, f.bagsBtn, f.pagePrev, f.pageNext, f.closeBtn, f.switchBtn, f.restoreBtn, f.muteBtn }) do
        if b then
            b.gtSkinAlpha = a / 0.95
            b.gtBorderAlpha = math.min(1, a)
            if GT.SkinFrame then GT.SkinFrame(b, "button") end
        end
    end
    PaintChipBackgrounds(f)
    -- the groups frame (Groups frame mode) is a panel of its own: it follows the same opacity, and so do its buttons
    local gf = f.groupsFrame
    if gf then
        local ga = f.gfSum and XPFrameAlpha() or BgAlpha()
        gf.gtSkinAlpha = ga / 0.95
        gf.gtBorderAlpha = math.min(1, ga)
        if GT.SkinFrame then GT.SkinFrame(gf, "bg") end
        gf:SetBackdropBorderColor(br, bg, bb, math.min(1, ga))
        for _, b in ipairs({ gf.dropdown, gf.xpBtn, gf.colsPrev, gf.colsNext, gf.closeBtn, gf.switchBtn }) do
            if b then
                b.gtSkinAlpha = ga / 0.95
                b.gtBorderAlpha = math.min(1, ga)
                if GT.SkinFrame then GT.SkinFrame(b, "button") end
            end
        end
    end
    if f.secondary then
        f.secondary.gtSkinAlpha = 0
        f.secondary.gtBorderAlpha = 0
        if GT.SkinFrame then GT.SkinFrame(f.secondary, "bg") end
        f.secondary:SetBackdropColor(0, 0, 0, 0)
        f.secondary:SetBackdropBorderColor(br, bg, bb, 0)
    end
end

function GT:ApplyBarBackground() PaintBarBackground(self.bar) end

-- Fade used when switching between the main window and the bar.
-- A frame is drawn at its base alpha (the bar's auto-fade, or the window's moving-fade) times f._trans, so the switch
-- fade and those fades can run together without overwriting each other.
local SWITCH_FADE = 0.5
GT.SwitchFadeSecs = SWITCH_FADE          -- also used for the main window's fade-in (UI/MainFrame.lua)
local fadeDriver = CreateFrame("Frame")
local fades = {}                        -- { frame, from, to, dur, t, done }

local function BaseAlpha(f) return f.curAlpha or f._alpha or 1 end

local function CancelFade(f)
    for i = #fades, 1, -1 do
        if fades[i].frame == f then table.remove(fades, i) end
    end
    f._trans = nil
    f:SetAlpha(BaseAlpha(f))
end

fadeDriver:SetScript("OnUpdate", function(_, elapsed)
    for i = #fades, 1, -1 do
        local j = fades[i]
        local f = j.frame
        j.t = j.t + elapsed
        local p = math.min(1, j.t / j.dur)
        f._trans = j.from + (j.to - j.from) * p
        f:SetAlpha(BaseAlpha(f) * f._trans)
        if p >= 1 then
            table.remove(fades, i)
            f._trans = nil
            f:SetAlpha(BaseAlpha(f))
            if j.done then j.done() end
        end
    end
    if #fades == 0 then fadeDriver:Hide() end
end)
fadeDriver:Hide()

local function FadeFrame(f, from, to, dur, done)
    CancelFade(f)
    f._trans = from
    f:SetAlpha(BaseAlpha(f) * from)
    fades[#fades + 1] = { frame = f, from = from, to = to, dur = dur, t = 0, done = done }
    fadeDriver:Show()
end

-- Show or hide a frame with a fade.  Repeated calls are harmless: a frame already shown (or already fading out) is left
-- alone, so the groups frame can call these on every refresh without restarting the fade.
local function ShowWithFade(f)
    if f:IsShown() and not f._closing then return end
    local from = (f:IsShown() and f._trans) or 0       -- reverses from where a fade-out got to
    f._closing = nil
    FadeFrame(f, from, 1, SWITCH_FADE)
    f:Show()
end

-- after (optional) runs once the frame is hidden, or at once if it was not shown
local function HideWithFade(f, after)
    if f._closing then return end                         -- already fading out: its own callback does the rest
    if not f:IsShown() then if after then after() end return end
    f._closing = true
    FadeFrame(f, f._trans or 1, 0, SWITCH_FADE, function()
        f._closing = nil
        f:Hide()
        if after then after() end
    end)
end

-- target alpha of the whole bar for the auto-fade options (1 = fully visible)
local function FadeTarget(f)
    local c = GT.cfg and GT.cfg()
    if not c or not (c.miniFadeCombat or c.miniFadeMouse or c.miniFadeIdle) then return 1 end
    -- the mouse over the bar (or its open dropdown / bags strip) always shows it fully
    if f:IsMouseOver() or f.bagsOpen or (f.groupsFrame and f.groupsFrame:IsShown() and f.groupsFrame:IsMouseOver()) or (f.dropdown and f.dropdown.list and f.dropdown.list:IsShown()) or (f.groupsFrame and f.groupsFrame.dropdown and f.groupsFrame.dropdown.list:IsShown()) then f.lastChangeAt = GetTime(); return 1 end
    local faded = false
    if c.miniFadeCombat and (InCombatLockdown() or (UnitAffectingCombat and UnitAffectingCombat("player"))) then faded = true end
    if c.miniFadeMouse then faded = true end       -- (the mouse is not over it: checked above)
    if c.miniFadeIdle and f.lastChangeAt and (GetTime() - f.lastChangeAt) >= (c.miniFadeIdleSecs or 30) then faded = true end
    if not faded then return 1 end
    return math.max(0, math.min(100, tonumber(c.miniFadeAlpha) or 30)) / 100
end

local function StepFade(f, elapsed)
    local target = FadeTarget(f)
    local cur = f.curAlpha or 1
    if cur == target then return end
    local d = target - cur
    local step = (d > 0 and FADE_IN or FADE_OUT) * elapsed
    if math.abs(d) <= step then cur = target else cur = cur + (d > 0 and step or -step) end
    f.curAlpha = cur
    f:SetAlpha(cur * (f._trans or 1))
end

function GT:ApplyBarFade()
    local f = self.bar
    if not f then return end
    local t = FadeTarget(f)
    f.curAlpha = t
    f:SetAlpha(t * (f._trans or 1))
end

-- the "^" button: opens the main window; with the main window open it hides it and brings the bar back
function GT:ToggleMainWindow()
    if self.main and self.main:IsShown() then
        self:SetMinimized(true)
    else
        self:OpenMainFrame()
    end
end

-- Right-click on the bar: bring the main window back (nothing else opens; the Minimize settings stay on the right-click of
-- the "-" button in the main window's title bar).
-- the quick mute: the ping sound and the Friend / Guild voice together (the Minimize settings keep them apart)
function GT.IsMuted()
    local c = GT.cfg and GT.cfg()
    return c ~= nil and c.miniPingSound == false and c.guildSpeak == false
end

function GT:ToggleMute()
    local c = GT.cfg()
    local mute = not GT.IsMuted()
    c.miniPingSound = not mute
    c.guildSpeak = not mute
    if mute and GT.StopPingSound then GT.StopPingSound() end
    for _, fn in ipairs(GT.uiRefresh or {}) do pcall(fn) end
    GT:UpdateMiniBar()
end

function GT:OpenMainFrame()
    if self.main and not self.main:IsShown() then self:SetMinimized(false) end
    if self.Tip then self.Tip:Hide() end
end

-- Normal bar <-> Groups frame: the "G" button on the bar and the "B" button in the frame header call this.
function GT:SetBarMode(mode)
    if mode ~= "bar" and mode ~= "groups" then return end
    GT.cfg().miniBarMode = mode
    if self.Tip then self.Tip:Hide() end
    self:UpdateMiniBar()
end

local function ModeTip(btn, text)
    btn:HookScript("OnEnter", function(b)
        GT.Tip:SetOwner(b, "ANCHOR_BOTTOM")
        GT.Tip:AddLine(GT.TR(text), 1, 1, 1)
        GT.Tip:Show()
    end)
    btn:HookScript("OnLeave", function() GT.Tip:Hide() end)
end

local function NewChip(f)
    local chip = CreateFrame("Frame", nil, f)
    chip:SetHeight(CELL_H)
    -- hover: the chip tooltip (option miniChipTip); right-click opens the main window as on the bar
    chip:EnableMouse(true)
    chip:SetScript("OnEnter", function(s)
        s.hovered = true
        if GT.cfg().miniChipTip ~= false then ShowChipTip(s) end
    end)
    chip:SetScript("OnLeave", function(s)
        s.hovered = false
        GT.Tip:Hide()
    end)
    chip:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" then GT:OpenMainFrame() end
    end)

    chip.bg = chip:CreateTexture(nil, "BACKGROUND")
    chip.bg:SetAllPoints()
    chip.bg:SetTexture(FLAT)

    chip.glow = chip:CreateTexture(nil, "BACKGROUND", nil, 1)    -- pulses in the status colour when the timer is nearly 0
    chip.glow:SetAllPoints()
    chip.glow:SetTexture(FLAT)
    chip.glow:SetAlpha(0)
    chip.glow:Hide()

    chip.edge = chip:CreateTexture(nil, "ARTWORK")
    chip.edge:SetTexture(FLAT)
    chip.edge:SetPoint("TOPLEFT"); chip.edge:SetPoint("BOTTOMLEFT")
    chip.edge:SetWidth(EDGE_W)

    chip.prog = chip:CreateTexture(nil, "ARTWORK")
    chip.prog:SetTexture(FLAT)
    chip.prog:SetPoint("BOTTOMLEFT", chip, "BOTTOMLEFT", EDGE_W, 0)
    chip.prog:SetHeight(PROG_H)

    chip.label = GT.Font(chip, nil, "OVERLAY", "GameFontHighlightSmall")
    chip.label:SetPoint("LEFT", chip, "LEFT", EDGE_W + TEXT_PAD, 1)
    chip.label:SetJustifyH("LEFT")
    chip.label:SetWordWrap(false)

    chip.status = GT.Font(chip, nil, "OVERLAY", "GameFontHighlightSmall")
    chip.status:SetPoint("LEFT", chip, "LEFT", EDGE_W + TEXT_PAD + 40, 1)   -- Layout moves it to the status column
    chip.status:SetJustifyH("LEFT")                 -- left-aligned: the text grows to the right, the start never moves
    chip.status:SetWordWrap(false)

    pcall(GT.ApplyLangFont, chip)                   -- chips are made on demand, after the start-up font pass
    f.chips[#f.chips + 1] = chip
    PaintChipBackgrounds(f)
    return chip
end

-- natural width of a label (the width is cleared first, so the measure is the text itself)
-- latency colour: under 300 ms green, under 500 yellow, 500 and over red
local function PingColor(ms)
    if ms < 300 then return "|cff00ff00" end
    if ms < 500 then return "|cffffff00" end
    return "|cffff4040"
end

-- sound played when a shown ping turns red: the file picked in Minimize settings (default: the first sound in the list)
local SOUND_DIR = "Interface\\AddOns\\GatherTimes\\Media\\"
local function PingSoundPath()
    local list = GT.SoundList and GT.SoundList() or {}
    local want = GT.cfg and GT.cfg().miniPingSoundFile
    local name = list[1]
    for _, n in ipairs(list) do if n == want then name = n end end
    if not name then return nil end
    return SOUND_DIR .. name
end

-- only one ping sound at a time: starting a new one stops the one still playing (so they do not stack)
local lastPingHandle
function GT.PlayPingSound(path)
    if not path then return end
    if lastPingHandle then pcall(StopSound, lastPingHandle) end
    local ok, willPlay, handle = pcall(PlaySoundFile, path, "Master")
    lastPingHandle = (ok and willPlay) and handle or nil
end

-- stop the ping sound that is playing (used when the option is unticked)
function GT.StopPingSound()
    if lastPingHandle then pcall(StopSound, lastPingHandle) end
    lastPingHandle = nil
end

-- ---------------------------------------------------------------- layer info ("L:1/2")
-- current layer / layers known.  Two sources:
--   1. NovaWorldBuffs (NWB), when it is installed: its current layer and the number of layers it knows.
--   2. Own tracking, always on: the 5th part of a creature's GUID is the zone UID and it differs per layer, so every
--      creature seen (target, mouseover, nameplates) tells which layer you are on and adds that layer to the list
--      of layers seen in this zone (numbered in the order they were first seen).  This list only grows as you
--      meet new layers, so the "available" number is a minimum without NWB.
-- Nothing is stored; it starts again each session.
local layerSeen = {}        -- [mapID] = { n = count, idx = { [zoneUID] = number } }
local layerNow = {}         -- [mapID] = zone UID of the layer you were last seen on
local function LayerMap()
    return C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player") or nil
end
local function NoteLayerGuid(guid)
    if type(guid) ~= "string" then return end
    -- only creatures and vehicles count: look at the start of the GUID first, so the mouseover / target events of
    -- players, items and the like do not split the string at all
    if not (guid:find("^Creature%-") or guid:find("^Vehicle%-")) then return end
    local kind, _, _, _, uid = strsplit("-", guid)
    if (kind ~= "Creature" and kind ~= "Vehicle") or not uid or uid == "" or uid == "0" then return end
    local map = LayerMap()
    if not map then return end
    local z = layerSeen[map]
    if not z then z = { n = 0, idx = {} }; layerSeen[map] = z end
    if not z.idx[uid] then z.n = z.n + 1; z.idx[uid] = z.n end
    layerNow[map] = uid
end
local layerFrame = CreateFrame("Frame")
layerFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
layerFrame:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
layerFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
layerFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
pcall(layerFrame.RegisterEvent, layerFrame, "NAME_PLATE_UNIT_ADDED")     -- not in every client version
layerFrame:SetScript("OnEvent", function(_, event, unit)
    local c = GT.cfg and GT.cfg()
    if not c or c.miniLayer == false then return end
    if event == "PLAYER_TARGET_CHANGED" then NoteLayerGuid(UnitGUID("target"))
    elseif event == "UPDATE_MOUSEOVER_UNIT" then NoteLayerGuid(UnitGUID("mouseover"))
    elseif event == "NAME_PLATE_UNIT_ADDED" then NoteLayerGuid(unit and UnitGUID(unit))
    else
        local map = LayerMap()
        if map then layerNow[map] = nil end            -- a new zone / loading screen: the layer is unknown until a creature is seen
    end
end)

-- NWB's layer numbers: returns current (or nil) and count (or nil); all reads are protected, NWB's layout may change
local function NwbLayer()
    local nwb = _G.NWB
    if type(nwb) ~= "table" then return nil, nil end
    local cur = tonumber(nwb.currentLayer)
    if not cur or cur <= 0 then cur = nil end
    local count
    local layers = type(nwb.data) == "table" and nwb.data.layers
    if type(layers) == "table" then
        local k = 0
        for _, v in pairs(layers) do if type(v) == "table" then k = k + 1 end end
        if k > 0 then count = k end
    end
    return cur, count
end

local function LayerText()
    local cur, total = NwbLayer()
    local map = LayerMap()
    local z = map and layerSeen[map]
    if z then
        if not cur then
            local uid = layerNow[map]
            cur = uid and z.idx[uid] or nil
        end
        if not total or z.n > total then total = z.n end
    end
    if cur and (not total or cur > total) then total = cur end
    if not cur and not total then return "L:?" end
    return string.format("L:|cffffffff%s|r/%s", cur or "?", total or "?")
end

-- gear durability ("D:87%"): the average of every equipped piece that can wear out.  Green at 50% and above, yellow
-- from 25%, red under 25%.  Nothing is shown when no equipped piece has durability.
local function DurabilityText()
    if not GetInventoryItemDurability then return nil end
    local sum, n = 0, 0
    for slot = 1, 19 do
        local cur, max = GetInventoryItemDurability(slot)
        if cur and max and max > 0 then sum, n = sum + cur / max, n + 1 end
    end
    if n == 0 then return nil end
    local pct = math.floor(sum / n * 100 + 0.5)
    local col = pct >= 50 and "|cff00ff00" or (pct >= 25 and "|cffffff00" or "|cffff4040")
    return string.format("D:%s%d%%|r", col, pct)
end

-- "fps:60 | H:45 | W:60": frame rate, home and world latency in ms. Each part has its own
-- switch (options miniFps, miniHomePing, miniWorldPing - on by default) and only the switched-on parts are shown.
-- Returns the text (nil: nothing to show) and whether it should blink (a shown latency is 500 ms or more).
local function PerfText()
    local c = GT.cfg and GT.cfg()
    if not c then return nil end
    local wantFps, wantHome, wantWorld = c.miniFps ~= false, c.miniHomePing ~= false, c.miniWorldPing ~= false
    local wantGame, wantLocal = c.miniGameTime == true, c.miniLocalTime == true
    local wantLayer = c.miniLayer ~= false
    local wantDur = c.miniDurability ~= false
    if not (wantFps or wantHome or wantWorld or wantLayer or wantDur or wantGame or wantLocal) then return nil end
    local home, world = 0, 0
    if wantHome or wantWorld then
        local ok, _, _, h, w = pcall(GetNetStats)
        if ok and type(h) == "number" and type(w) == "number" then home, world = h, w end
    end
    local parts, alarm = {}, false
    if wantFps then
        local fps = (GetFramerate and GetFramerate()) or 0
        parts[#parts + 1] = string.format("fps:%d", math.floor(fps + 0.5))
    end
    if wantHome then
        parts[#parts + 1] = string.format("H:%s%d|r", PingColor(home), home)
        if home >= 500 then alarm = true end
    end
    if wantWorld then
        parts[#parts + 1] = string.format("W:%s%d|r", PingColor(world), world)
        if world >= 500 then alarm = true end
    end
    if wantLayer then
        local ok, text = pcall(LayerText)
        parts[#parts + 1] = ok and text or "L:?"
    end
    if wantDur then
        local ok, text = pcall(DurabilityText)
        if ok and text then parts[#parts + 1] = text end
    end
    if wantGame then
        local gh, gm = GetGameTime()                       -- the server (game) clock
        parts[#parts + 1] = string.format("game %02d:%02d", gh or 0, gm or 0)
    end
    if wantLocal then
        local lt = date("*t")                              -- this computer's clock
        parts[#parts + 1] = string.format("local %02d:%02d", lt.hour, lt.min)
    end
    return #parts > 0 and table.concat(parts, " | ") or nil, alarm
end

local function Measure(fs, text)
    -- back to the full-size font first: an earlier fit may have shrunk it, and a measure taken at the shrunk size
    -- would make the chip too narrow for the full-size text, so it would stay shrunk (or cut) for good
    pcall(GT.FitText, fs, 10000)
    fs:SetWidth(0)
    fs:SetText(text)
    -- the sample is not what the chip shows: drop the cached text so the next update writes the real text again
    fs.gtShownText = nil
    return fs:GetStringWidth() or 0
end

-- status column: the status word and/or the timer, then (auto width) the node count, e.g. "12:34 /2"
local function StatusText(r, withCount)
    local s
    if r.status == "" then s = r.timer or ""          -- waiting: just the timer
    else s = r.status .. (r.timer and (" " .. WHITE .. r.timer .. "|r") or "") end
    if withCount and r.count and r.count > 0 then s = s .. (s ~= "" and " " or "") .. "/" .. r.count end
    return s
end

-- "+N more": hover lists every group that is not on the bar right now (name left, status / timer right); click = next page.
-- Layout stores which records are on screen (f.moreBase / f.moreShown / f.moreN).
local function ShowMoreTip(owner)
    local f = GT.bar
    if not f then return end
    local base, shown, n = f.moreBase or 0, f.moreShown or 0, f.moreN or 0
    local tip = GT.Tip
    tip:SetOwner(owner, "ANCHOR_BOTTOM")
    if (f.morePages or 1) > 1 then
        tip:AddDoubleLine(GT.TRF("+%d more", math.max(0, n - shown)), GT.TRF("Page %d of %d", f.page or 1, f.morePages), 1, 0.82, 0, 1, 0.82, 0)
    else
        tip:AddLine(GT.TRF("+%d more", math.max(0, n - shown)), 1, 0.82, 0)
    end
    local MAXL, listed = 30, 0
    for i = 1, n do
        if i <= base or i > base + shown then
            listed = listed + 1
            if listed > MAXL then
                tip:AddLine(GREY .. GT.TRF("+%d more", n - shown - MAXL) .. "|r", 0.6, 0.6, 0.6)
                break
            end
            local r = recs[i]
            tip:AddDoubleLine(r.disp, StatusText(r, false), r.lr, r.lg, r.lb, 1, 1, 1)
        end
    end
    if (f.morePages or 1) > 1 then tip:AddLine(GT.TR("Click: next page"), 0.6, 0.6, 0.6) end
    tip:Show()
end

-- ---------------------------------------------------------------- groups frame (option miniBarMode = "groups")
-- In Groups frame mode this frame replaces the bar and shows every group as a chip (same colours, timers and tooltips as the bar's chips).
local POP_H, POP_GAP = 18, 3          -- compact chips in the frame (the bar's own chips are CELL_H high, GAP apart)
-- columns picked from the number of chips: roughly square, at most 4 wide (6 for a very long list)
-- columns for the chips: about a square block (7 chips: 3 columns), so the card stays narrow
local function AutoCols(m)
    return math.max(1, math.min(6, math.ceil(math.sqrt(m)), m))
end

local function PopChip(f, i)
    local pc = f.popChips[i]
    if pc then return pc end
    pc = CreateFrame("Frame", nil, f.groupsFrame)
    pc:SetHeight(POP_H)
    pc:EnableMouse(true)
    pc:SetScript("OnEnter", function(s)
        s.hovered = true
        if GT.cfg().miniChipTip ~= false then ShowChipTip(s) end
    end)
    pc:SetScript("OnLeave", function(s) s.hovered = false; GT.Tip:Hide() end)
    pc:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" then
            GT:OpenMainFrame()
        elseif button == "LeftButton" and GT.cfg().miniGroupsPickClose == true then
            GT:SetBarMode("bar")          -- option: a click on a chip closes the card and goes back to the bar
        end
    end)
    pc.bg = pc:CreateTexture(nil, "BACKGROUND")
    pc.bg:SetAllPoints()
    pc.bg:SetTexture(FLAT)
    pc.edge = pc:CreateTexture(nil, "ARTWORK")
    pc.edge:SetTexture(FLAT)
    pc.edge:SetPoint("TOPLEFT"); pc.edge:SetPoint("BOTTOMLEFT")
    pc.edge:SetWidth(EDGE_W)
    pc.prog = pc:CreateTexture(nil, "ARTWORK")
    pc.prog:SetTexture(FLAT)
    pc.prog:SetPoint("BOTTOMLEFT", pc, "BOTTOMLEFT", EDGE_W, 0)
    pc.prog:SetHeight(PROG_H)
    pc.label = GT.Font(pc, nil, "OVERLAY", "GameFontHighlightSmall")
    pc.label:SetPoint("LEFT", pc, "LEFT", EDGE_W + TEXT_PAD, 1)
    pc.label:SetJustifyH("LEFT")
    pc.label:SetWordWrap(false)
    pc.status = GT.Font(pc, nil, "OVERLAY", "GameFontHighlightSmall")
    pc.status:SetJustifyH("LEFT")
    pc.status:SetWordWrap(false)
    pcall(GT.ApplyLangFont, pc)
    f.popChips[i] = pc
    PaintChipBackgrounds(f)
    return pc
end

local function HideGroupsFrame(f)
    if not f.groupsActive then return end              -- nothing shown: nothing to do (this runs every refresh)
    f.groupsActive = false
    f.gfN = nil                                        -- the frame is laid out again the next time it opens
    local chips = f.popChips or {}
    local function hideChips() for _, pc in ipairs(chips) do pc.hovered = nil; pc:Hide() end end
    if f.groupsFrame then HideWithFade(f.groupsFrame, hideChips) else hideChips() end
    f.groupsOpen = false
end

-- the info block under the chips (what the normal bar shows besides the chips): defined further down, where the
-- bag icons and the session summary tooltip are known
local UpdateGroupsInfo

-- fills and places the frame (called from Layout every refresh in Groups frame mode; the bar itself is hidden then)
-- The frame carries what the normal bar carries (minus fps / ping): the item dropdown, the XP button and an "x" in a
-- header row, then the group chips (or one line of text: the XP line while XP mode is on / a note when there are no
-- groups), then one footer row with the bag items and the gold.
local HEAD_H = 26                        -- header row: item dropdown, XP button, title
-- XP summary card metrics: minimum width, gap between the loot names and values, the history button's minimum width,
-- vertical gap between the card's blocks (bar / text / loot table / button)
local SUM = { minW = 230, lootGap = 16, histW = 132, gap = 8 }
-- the card's title: how many groups are ready, waiting and idle (a group with a node waiting counts as waiting)
-- a caption button: plain text with no border; gold while its setting is on, grey while it is off, white on hover
local function CaptionButton(parent, text, w, h)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w, h)
    b.gtActive = false
    b.label = GT.Font(b, nil, "OVERLAY", "GameFontNormalSmall")
    b.label:SetPoint("CENTER")
    b.label:SetText(GT.TR(text))
    local function paint()
        if b.gtActive then b.label:SetTextColor(1, 0.82, 0) else b.label:SetTextColor(0.55, 0.55, 0.55) end
    end
    b.paint = paint
    paint()
    b:SetScript("OnEnter", function() b.label:SetTextColor(1, 1, 1) end)
    b:SetScript("OnLeave", function() paint() end)
    return b
end

local function SetCaptionActive(b, on)
    on = on and true or false
    if b.gtActive == on then return end
    b.gtActive = on
    b.paint()
end

local function StatusCountText(n)
    local ready, waiting, idle = 0, 0, 0
    for i = 1, n do
        local r = recs[i]
        if r then
            if (r.nWaiting or 0) > 0 then waiting = waiting + 1
            elseif (r.nReady or 0) > 0 then ready = ready + 1
            else idle = idle + 1 end
        end
    end
    return string.format("%s  |  %s  |  %s", GT.TRF("%d ready", ready), GT.TRF("%d waiting", waiting), GT.TRF("%d idle", idle))
end

local function UpdateGroupsFrame(f, n, cellW, statusW, auto, line, summary)
    local gf = f.groupsFrame
    if not gf then return end
    if not f.groupsOpen then
        if gf:IsShown() or gf._closing then
            local chips = f.popChips
            HideWithFade(gf, function()
                for _, pc in ipairs(chips) do pc.hovered = nil; pc.placed = nil; pc:Hide() end
            end)
        end
        f.gfN = nil
        return
    end
    local PADX, TOPH = 8, HEAD_H + 5     -- side padding; the chips start below the header band and its divider
    local xpMode = line ~= nil            -- text (the XP summary, or the "nothing here" note) instead of the chips
    TOPH = HEAD_H + (xpMode and 5 or 22)  -- chip mode: room for the status line under the header
    local xpSummary = summary and xpMode
    local ui = GatherTimesDB and GatherTimesDB._ui
    if xpSummary and GT.MiniXP.CompactText then
        line = GT.MiniXP.CompactText()
    end
    summary = xpSummary and true or false   -- the XP summary frame: see-through, no bag / gold footer
    -- chips per line: what the "<" ">" buttons saved (3 to 10), else picked from the number of groups
    local setCols = ui and tonumber(ui.groupsCols)
    local cols = setCols and math.max(1, math.min(math.floor(setCols), math.max(n, 1))) or AutoCols(n)
    local btnOn = (GT.MiniXP and GT.MiniXP.ButtonShown()) and true or false
    local xpOn = (btnOn and GT.MiniXP.IsOn()) and true or false
    gf.xpBtn:SetShown(btnOn)
    if gf.xpBtn.gtActive ~= xpOn then GT:SetButtonActive(gf.xpBtn, xpOn) end
    local pos = ui and ui.groupsPos
    -- size, anchors and chip places only change when the number of groups, the chip size or the saved place changes;
    -- everything else is refreshed every second below (texts and colours)
    local relayout = f.gfN ~= n or f.gfCellW ~= cellW or f.gfStatusW ~= statusW or f.gfPos ~= pos or f.gfCols ~= cols
        or f.gfXp ~= xpMode or f.gfBtn ~= btnOn or f.gfSum ~= summary
    if relayout then
        local modeChanged = f.gfSum ~= summary
        f.gfSum = summary
        f.gfN, f.gfCellW, f.gfStatusW, f.gfPos, f.gfCols, f.gfXp, f.gfBtn = n, cellW, statusW, pos, cols, xpMode, btnOn
        if modeChanged then PaintBarBackground(f) end        -- the XP summary frame is more see-through than the groups frame
        local rows = xpMode and 0 or math.ceil(n / cols)
        gf.title:SetText(summary and "" or string.format("(%d)", n))     -- (the XP button names the XP summary)
        GT.SetTextIfChanged(gf.statusLine, StatusCountText(n))
        gf.statusLine:SetShown(not xpMode)
        -- the count sits right after the dropdown (after the XP button when it is shown)
        gf.title:ClearAllPoints()
        gf.title:SetPoint("LEFT", btnOn and gf.xpBtn or gf.dropdown, "RIGHT", 6, 0)
        local titleW = math.ceil(gf.title:GetStringWidth() or 60)
        -- dropdown, XP, (N), the < > pair, then room for the B and x on the right
        gf.headW = PADX + DD_W + (btnOn and (4 + XP_BTN_W) or 0) + 6 + titleW + 6 + (summary and 0 or 34) + 12 + 43   -- (XP card: no "<" ">" pair)
        gf.gridW = xpMode and 0 or (PADX * 2 + cols * cellW + (cols - 1) * POP_GAP)   -- the frame is as wide as its content
        gf.chipsH = xpMode and (TOPH + 16) or (TOPH + rows * (POP_H + POP_GAP) - POP_GAP)   -- (XP summary: the height follows the text below)
        gf.colsPrev:SetShown(not xpMode); gf.colsNext:SetShown(not xpMode)     -- no chips to arrange in XP / note mode
        gf.idleBtn:SetShown(not xpMode); gf.sortBtn:SetShown(not xpMode)       -- the quick settings: chip mode only
        local idleOn, sortOn = GT.cfg().miniHideIdle == true, GT.cfg().miniSortUrgency == true
        SetCaptionActive(gf.idleBtn, idleOn)
        SetCaptionActive(gf.sortBtn, sortOn)
        gf.xpText:ClearAllPoints()
        gf.xpText:SetPoint("TOPLEFT", gf, "TOPLEFT", PADX, -(TOPH + 1))
        gf.lastH = nil
        gf.hint:Hide()
        if not gf.dragging then
            gf:ClearAllPoints()
            if pos and tonumber(pos.x) and tonumber(pos.y) then
                -- the position the person dragged it to (kept in screen pixels, so a bar scale change does not move it)
                local sc = gf:GetEffectiveScale()
                gf:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", pos.x / sc, pos.y / sc)
            else
                -- default place: top centre, just under the fps / ping panel (or at the top edge when that is off)
                local ref = (f.secondary and f.secondary:IsShown()) and f.secondary or f
                gf:SetPoint("TOP", ref, "BOTTOM", 0, -2)
            end
        end
    end
    if xpMode then
        GT.SetTextIfChanged(gf.xpText, line)
        gf.xpText:Show()
        -- measure the text unwrapped: the width left from the last refresh would cap the result and wrap longer lines
        gf.xpText:SetWidth(0)
        local textW = math.min(640, math.ceil(gf.xpText:GetStringWidth() or 100) + 2)
        gf.xpText:SetWidth(textW)
        gf.gridW = PADX * 2 + textW
        if summary then
            local level, frac, rest
            if GT.MiniXP.Progress then level, frac, rest = GT.MiniXP.Progress() end
            -- the loot / gold table is always shown (not behind Details): names on the left, values on the right
            local hasLoot = GT.LootTable ~= nil
            local lootW = 0
            if hasLoot then
                local left, right = GT.LootTable(nil, true)
                hasLoot = left ~= ""                 -- nothing looted or earned yet: no table at all
                gf.lootL:SetText(left)
                gf.lootR:SetText(right)
                gf.lootL:SetWidth(0)                -- measure each column at its natural width (a width kept from the last
                gf.lootR:SetWidth(0)                -- refresh would cap it), then fix it so no line is cut with "..."
                local lw, rw = math.ceil(gf.lootL:GetStringWidth() or 0) + 2, math.ceil(gf.lootR:GetStringWidth() or 0) + 2
                gf.lootL:SetWidth(lw)
                gf.lootR:SetWidth(rw)
                lootW = lw + SUM.lootGap + rw
            end
            -- the card is as wide as its widest row (text, loot table, the two buttons), never narrower than the header
            local innerW = math.max(textW, lootW, SUM.histW, SUM.minW - PADX * 2)
            gf.gridW = innerW + PADX * 2
            innerW = math.max(gf.gridW, gf.headW or 0) - PADX * 2      -- every row spans the final width
            local top = TOPH + 1
            gf.barBg:ClearAllPoints()
            gf.barBg:SetPoint("TOPLEFT", gf, "TOPLEFT", PADX, -top)
            gf.barBg:SetSize(innerW, 8)
            gf.barBg:SetShown(level ~= nil)
            gf.barFill:SetShown(level ~= nil and frac > 0)
            gf.barRest:SetShown(level ~= nil and rest > 0)
            if level then
                gf.barFill:SetWidth(math.max(1, innerW * frac))
                gf.barRest:SetWidth(math.max(1, innerW * rest))
                gf.barRest:ClearAllPoints()
                gf.barRest:SetPoint("TOPLEFT", gf.barBg, "TOPLEFT", innerW * frac, 0)
                top = top + 12
            end
            -- every block is placed from the top-left / top-right corner of the card with a plain offset: the right
            -- column of the loot table used to hang from a centre anchor and drifted away from the left one
            gf.xpText:ClearAllPoints()
            gf.xpText:SetPoint("TOPLEFT", gf, "TOPLEFT", PADX, -top)
            local textH = math.ceil(gf.xpText:GetStringHeight() or 12)
            gf.xpText:SetHeight(textH)
            local bottom = top + textH
            if hasLoot then
                local lootTop = bottom + SUM.gap
                gf.lootL:ClearAllPoints()
                gf.lootL:SetPoint("TOPLEFT", gf, "TOPLEFT", PADX, -lootTop)
                gf.lootR:ClearAllPoints()
                gf.lootR:SetPoint("TOPRIGHT", gf, "TOPRIGHT", -PADX, -lootTop)
                local lootH = math.ceil(math.max(gf.lootL:GetStringHeight() or 0, gf.lootR:GetStringHeight() or 0, 12))
                gf.lootL:SetHeight(lootH)           -- both columns the same height: their rows line up
                gf.lootR:SetHeight(lootH)
                bottom = lootTop + lootH
            end
            gf.lootL:SetShown(hasLoot)
            gf.lootR:SetShown(hasLoot)
            local btnTop = bottom + SUM.gap
            gf.historyBtn:ClearAllPoints()
            gf.historyBtn:SetPoint("TOPLEFT", gf, "TOPLEFT", PADX, -btnTop)
            gf.historyBtn:SetWidth(innerW)               -- the one button spans the card
            gf.historyBtn:Show()
            gf.chipsH = btnTop + BTN_W + 2
        end
    else
        gf.xpText:Hide()
    end
    if not summary and gf.historyBtn then
        for _, w in ipairs({ gf.historyBtn, gf.barBg, gf.barFill, gf.barRest, gf.lootL, gf.lootR }) do
            w:Hide()
        end
        -- the card is not the active view (the minimized bar is): the history window beside it closes too
        if GT.MiniXP and GT.MiniXP.CloseHistoryFrame then GT.MiniXP.CloseHistoryFrame() end
    end
    local statusX = cellW - TEXT_PAD - statusW
    local shown = xpMode and 0 or n
    for i = 1, shown do
        local pc, r = PopChip(f, i), recs[i]
        pc.rec = r
        if relayout or not pc.placed then
            pc.placed = true
            local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
            pc:ClearAllPoints()
            pc:SetPoint("TOPLEFT", gf, "TOPLEFT", PADX + col * (cellW + POP_GAP), -(TOPH + row * (POP_H + POP_GAP)))
            pc:SetSize(cellW, POP_H)
            pc.status:ClearAllPoints()
            pc.status:SetPoint("LEFT", pc, "LEFT", statusX, 1)
        end
        pc.label:SetTextColor(r.lr, r.lg, r.lb)
        pc.status:SetTextColor(r.sr, r.sg, r.sb)
        pc.edge:SetVertexColor(r.lr, r.lg, r.lb, 1)
        if r.frac then
            if r.pr then pc.prog:SetVertexColor(r.pr, r.pg, r.pb, 1) else pc.prog:SetVertexColor(r.sr, r.sg, r.sb, 0.9) end
            pc.prog:SetWidth(math.max(1, (cellW - EDGE_W) * r.frac))
            pc.prog:Show()
        else
            pc.prog:Hide()
        end
        GT.SetTextIfChanged(pc.label, r.disp)
        GT.SetTextIfChanged(pc.status, StatusText(r, auto))
        pc:Show()
    end
    for i = shown + 1, #f.popChips do f.popChips[i].hovered = nil; f.popChips[i].placed = nil; f.popChips[i]:Hide() end
    -- the footer row (bag items left, session gold right) and the auto-fit size: as wide as the widest row
    local footH, needW = 0, 0
    if summary then
        -- XP summary: the gold is a line of it already, so no bag / gold footer
        local info = gf.info
        if info then
            info.sep:Hide(); info.gold:Hide(); info.hit:Hide()
            for _, it in ipairs(info.items) do it:Hide() end
            gf.infoTop, gf.infoNeedW = nil, 0
        end
    elseif UpdateGroupsInfo then
        footH, needW = UpdateGroupsInfo(f, gf, PADX)
    end
    -- chip mode: as wide as the status line plus the Idle and Sort buttons on its right
    local statusW = (gf.statusLine:IsShown() and math.ceil(gf.statusLine:GetStringWidth() or 0) + PADX * 2 + 8 + 64) or 0
    local W = math.max(gf.gridW or 0, gf.headW or 0, needW + PADX * 2, statusW)
    if gf.curW ~= W then gf.curW = W; gf:SetWidth(W) end
    local H = gf.chipsH + footH + PADX
    if gf.lastH ~= H then gf.lastH = H; gf:SetHeight(H) end
    ShowWithFade(gf)
    -- the goal progress strip (XP / gold / skill goals) runs along the bottom edge of the frame, as it did on the bar
    if GT.MiniXP and GT.MiniXP.UpdateGoalBar then pcall(GT.MiniXP.UpdateGoalBar, gf) end
end

-- Session summary tooltip on the gold text (same text as the Show summary panel / chat summary). Right-click resets the session.
-- It is the add-on's own tooltip (GT.Tip), which is shared: when the mouse goes back onto the bar, the bar's own
-- OnEnter shows its tip in its place, so the summary goes away by itself; OnLeave hides it as well.
-- Reset needs two right-clicks: the first arms it (GetTime of that click), the second within RESET_CONFIRM seconds resets.
local RESET_CONFIRM = 3
local resetArmed = -math.huge

local function ShowSummaryTip(owner)
    local tip = GT.Tip
    tip:SetOwner(owner, "ANCHOR_BOTTOMRIGHT")
    tip:AddLine(GT.TR("Session summary"), 1, 0.82, 0)
    -- option (Settings > Display): off = list only the items ticked in the Nodes panel; the Value still counts all loot
    local text = GT.FormatStats and GT.FormatStats(GT.cfg().miniSummaryAll == false) or ""
    for line in (text .. "\n"):gmatch("(.-)\n") do
        if line ~= "" then
            tip:AddLine(line, 1, 1, 1, #line > 48)
        end
    end
    local goal = GT.MiniXP and GT.MiniXP.GoalSummary and GT.MiniXP.GoalSummary()
    if goal then tip:AddLine(goal) end
    if GetTime() - resetArmed <= RESET_CONFIRM then
        tip:AddLine(GT.TR("Right-click again to reset session"), 1, 0.3, 0.3)
    else
        tip:AddLine(GT.TR("Right-click: reset session"), 0.6, 0.6, 0.6)
    end
    tip:Show()
end

-- ---------------------------------------------------------------- bags strip
-- Click the "In bags" text (shown while one item is picked) to open a strip to its LEFT: for every item ticked in
-- the Nodes panel, its icon and the number in the bags.  Click the text again to close it.  No tooltips here.
local STRIP_ICON, STRIP_GAP, ITEM_GAP = 14, 3, 5
local stripItems = {}

-- Which ticked items get an icon and a number (the strip and the Groups frame footer): the ones ticked in the
-- Nodes panel and, with "Bag items: this zone only", only those that have learned spots in the current zone.
local function BagItemPresent()
    if (GT.cfg().miniBagZone ~= false) and C_Map and C_Map.GetBestMapForUnit then
        return GT:NodesInZone(C_Map.GetBestMapForUnit("player"))
    end
end

local function ItemIcon(id)
    local icon
    if C_Item and C_Item.GetItemIconByID then icon = C_Item.GetItemIconByID(id) end
    if not icon and GetItemInfoInstant then icon = select(5, GetItemInfoInstant(id)) end
    return icon or "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function StripItem(f, i)
    local it = stripItems[i]
    if not it then
        it = CreateFrame("Frame", nil, f)
        it.icon = it:CreateTexture(nil, "ARTWORK")
        it.icon:SetSize(STRIP_ICON, STRIP_ICON)
        it.icon:SetPoint("LEFT", it, "LEFT", 0, 0)
        it.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        it.count = GT.Font(it, nil, "OVERLAY", "GameFontHighlightSmall")
        it.count:SetPoint("LEFT", it.icon, "RIGHT", STRIP_GAP, 0)
        it.count:SetJustifyH("LEFT")
        it.count:SetWordWrap(false)
        pcall(GT.ApplyLangFont, it)
        stripItems[i] = it
    end
    return it
end

local function HideStrip(f)
    for i = 1, #stripItems do stripItems[i]:Hide() end
    f.stripN = 0
end

-- Fills the strip with every ticked item (only those with spots in this zone when that option is on).  Returns the strip's width (0 when there is nothing to show).
local function BuildStrip(f)
    local n, width = 0, 0
    -- every item ticked in the Nodes panel (not only the one picked in the dropdown, and not filtered by the
    -- herb / ore view or the this-zone view of the Nodes frame)
    local present = BagItemPresent()
    for _, key in ipairs(GT.order) do
        if GT.IsEnabled(key) and (not present or present[key]) then
            local def = GT.nodes[key]
            local id = def.countId or def.id                  -- Thorium counts Arcane Crystal
            local have = GetItemCount and (GetItemCount(id) or 0) or 0
            if have > 0 then                                  -- items with none in the bags are left out
            n = n + 1
            local it = StripItem(f, n)
            it.icon:SetTexture(ItemIcon(id))
            local count = tostring(have)
            it.count:SetText(count)
            it.w = STRIP_ICON + STRIP_GAP + Measure(it.count, count)
            it:SetSize(it.w, BAR_H)
            it:Show()
            width = width + it.w + (n > 1 and ITEM_GAP or 0)
            end
        end
    end
    for i = n + 1, #stripItems do stripItems[i]:Hide() end
    f.stripN = n
    return n > 0 and width or 0
end

-- lays the strip out so that it ends `edge` pixels in from the bar's right edge
local function PlaceStrip(f, stripW, edge)
    local x = 0
    for i = 1, f.stripN or 0 do
        local it = stripItems[i]
        it:ClearAllPoints()
        it:SetPoint("LEFT", f, "RIGHT", -(edge + stripW) + x, 0)
        x = x + it.w + ITEM_GAP
    end
end

-- ---------------------------------------------------------------- info block of the groups frame
-- Under the chips, in ONE row: the items in the bags (icon and number) and, right-aligned, the session gold (hover:
-- the session summary, right-click twice: reset).  No fps / ping line here (the normal bar has it).
UpdateGroupsInfo = function(f, gf, PADX)
    local info = gf.info
    if not info then
        info = { items = {} }
        info.sep = gf:CreateTexture(nil, "ARTWORK")
        info.sep:SetTexture(FLAT)
        info.sep:SetVertexColor(0.35, 0.35, 0.35, 0.8)
        info.sep:SetHeight(1)
        info.gold = GT.Font(gf, nil, "OVERLAY", "GameFontNormalSmall")
        info.gold:SetJustifyH("RIGHT"); info.gold:SetWordWrap(false)
        local hit = CreateFrame("Frame", nil, gf)
        hit:EnableMouse(true)
        hit:SetScript("OnEnter", function(sf) ShowSummaryTip(sf) end)
        hit:SetScript("OnLeave", function() GT.Tip:Hide() end)
        hit:SetScript("OnMouseUp", function(sf, button)
            if button ~= "RightButton" then return end
            if GetTime() - resetArmed <= RESET_CONFIRM then
                resetArmed = 0
                GT.ResetSessionStats()
            else
                resetArmed = GetTime()
            end
            ShowSummaryTip(sf)
        end)
        info.hit = hit
        gf.bagId, gf.bagHave, gf.bagN = {}, {}, 0
        pcall(GT.ApplyLangFont, gf)
        gf.info = info
    end

    local gold = GT.SessionGoldText and GT.SessionGoldText(true)
    if gold == "" then gold = nil end

    -- the ticked items with something in the bags; the layout is redone only when this changes
    local cnt, changed = 0, false
    local present = BagItemPresent()
    for _, key in ipairs(GT.order) do
        if GT.IsEnabled(key) and (not present or present[key]) then
            local def = GT.nodes[key]
            local id = def.countId or def.id
            local have = GetItemCount and (GetItemCount(id) or 0) or 0
            if have > 0 then
                cnt = cnt + 1
                if gf.bagId[cnt] ~= id or gf.bagHave[cnt] ~= have then
                    gf.bagId[cnt], gf.bagHave[cnt] = id, have
                    changed = true
                end
            end
        end
    end
    if gf.bagN ~= cnt then gf.bagN = cnt; changed = true end

    if not (gold or cnt > 0) then
        info.sep:Hide(); info.gold:Hide(); info.hit:Hide()
        for _, it in ipairs(info.items) do it:Hide() end
        gf.infoTop, gf.infoNeedW = nil, 0
        return 0, 0
    end

    -- ONE row under the chips: the bag items (icon and number) from the left, the session gold right-aligned.
    -- The frame widens to fit it.
    local top = gf.chipsH + 4
    local goldW = 0
    if gold then
        GT.SetTextIfChanged(info.gold, GOLD .. gold .. "|r")
        goldW = math.ceil(info.gold:GetStringWidth() or 0)
        info.gold:Show()
    else
        info.gold:Hide(); info.hit:Hide()
    end
    local rowY = top + 5
    if gf.infoTop ~= top or changed or gf.infoGoldW ~= goldW or gf.infoHasGold ~= (gold ~= nil) then
        gf.infoTop, gf.infoGoldW, gf.infoHasGold = top, goldW, gold ~= nil
        info.sep:ClearAllPoints()
        info.sep:SetPoint("TOPLEFT", gf, "TOPLEFT", PADX, -top)
        info.sep:SetPoint("TOPRIGHT", gf, "TOPRIGHT", -PADX, -top)
        info.sep:Show()
        local x = PADX
        if gold then
            info.gold:ClearAllPoints()
            info.gold:SetPoint("TOPRIGHT", gf, "TOPRIGHT", -PADX, -(rowY + 1))
            info.hit:ClearAllPoints()
            info.hit:SetPoint("TOPLEFT", info.gold, "TOPLEFT", -4, 3)
            info.hit:SetPoint("BOTTOMRIGHT", info.gold, "BOTTOMRIGHT", 4, -3)
            info.hit:Show()
        end
        for k = 1, cnt do
            local it = info.items[k]
            if not it then
                it = CreateFrame("Frame", nil, gf)
                it.icon = it:CreateTexture(nil, "ARTWORK")
                it.icon:SetSize(STRIP_ICON, STRIP_ICON)
                it.icon:SetPoint("LEFT", it, "LEFT", 0, 0)
                it.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                it.count = GT.Font(it, nil, "OVERLAY", "GameFontHighlightSmall")
                it.count:SetPoint("LEFT", it.icon, "RIGHT", STRIP_GAP, 0)
                it.count:SetJustifyH("LEFT"); it.count:SetWordWrap(false)
                pcall(GT.ApplyLangFont, it)
                info.items[k] = it
            end
            it.icon:SetTexture(ItemIcon(gf.bagId[k]))
            it.count:SetText(tostring(gf.bagHave[k]))
            local w = STRIP_ICON + STRIP_GAP + math.ceil(it.count:GetStringWidth() or 8)
            it:SetSize(w, 16)
            it:ClearAllPoints()
            it:SetPoint("TOPLEFT", gf, "TOPLEFT", x, -rowY)
            it:Show()
            x = x + w + ITEM_GAP + 3
        end
        for k = cnt + 1, #info.items do info.items[k]:Hide() end
        local itemsW = cnt > 0 and (x - PADX - (ITEM_GAP + 3)) or 0
        gf.infoNeedW = itemsW + ((cnt > 0 and gold) and 14 or 0) + goldW
    end
    return 4 + 5 + 16, gf.infoNeedW or 0           -- height below the chips, width the row needs
end

function GT:ToggleBagsStrip()
    local f = self.bar
    if not f then return end
    f.bagsOpen = not f.bagsOpen
    self:UpdateMiniBar()
end

-- Groups frame mode hides the bar itself: no background, no controls, only a 1 px strip is left so that the fps / ping
-- panel (which hangs under the bar's edge) stays where it is.  Back to the normal bar when the mode is switched.
local function SetBarHidden(f, hidden)
    hidden = hidden and true or false
    if (f.barHidden or false) == hidden then return end
    f.barHidden = hidden
    f:SetHeight(hidden and 1 or BAR_H)
    f:EnableMouse(not hidden)
    if not hidden then
        f.dropdown:Show()
        f.closeBtn:Show()
        f.switchBtn:Show()
        f.restoreBtn:Show()
        f.muteBtn:Show()
    end
    PaintBarBackground(f)
    if GT.BarDock then GT.BarDock.Sync() end         -- the game frames make room for the strip that is left
end

local function HidePinnedBar(f)
    f.dropdown:Hide(); f.xpBtn:Hide(); f.bagsBtn:Hide(); f.itemIcon:Hide()
    f.gold:Hide(); f.goldHit:Hide(); f.closeBtn:Hide(); f.switchBtn:Hide(); f.restoreBtn:Hide(); f.muteBtn:Hide()
    f.note:Hide(); f.noteHit:Hide(); f.pagePrev:Hide(); f.pageNext:Hide(); f.xpLine:Hide()
    for _, chip in ipairs(f.chips) do chip.blink = nil; chip.hovered = nil; chip:Hide() end
    f.blinkCount = 0
    f.bagsOpen = false
    HideStrip(f)
    for _, l in ipairs(f.goalLines or {}) do l.bg:Hide(); l.fill:Hide() end   -- the goal strip is on the frame now
end

local function Layout(f, n, total, bags, gold, iconId, idleHidden)
    -- the usable width in the bar's own units (the bar is anchored edge to edge of the screen)
    local availW = UIParent:GetWidth() * UIParent:GetEffectiveScale() / f:GetEffectiveScale()
    -- Groups frame mode (switched with the "G" / "B" buttons): the bar is hidden and the frame replaces it
    local pinned = (GT.cfg().miniBarMode == "groups") and f.groupsFrame ~= nil
    -- idle fade: remember when a group last changed status (ready, waiting, idle); timers counting down do not count
    local sigParts = {}
    for i = 1, n do
        local r = recs[i]
        sigParts[i] = r and ((r.key or "") .. "=" .. (r.status or "")) or ""
    end
    local sig = table.concat(sigParts, ";")
    if sig ~= f.statusSig then f.statusSig = sig; f.lastChangeAt = GetTime() end
    SetBarHidden(f, pinned)

    -- while the strip is open the arrow turns to ">" (click to close); the numbers are in the strip
    if bags and f.bagsOpen then bags = ">" end

    -- right side, from the right edge: red "x", gold, bags, then the strip (when open)
    local right = 3 + BTN_W + 4 + BTN_W + 4 + BTN_W + 4 + MUTE_W + 4   -- the red "x", "G", "^" and the mute button
    local isMuted = GT.IsMuted()
    GT.SetIcon(f.muteBtn.label, "volume", isMuted and "Muted" or "Sound", 13)
    f.muteBtn.label:SetTextColor(1, isMuted and 0.35 or 1, isMuted and 0.35 or 1)     -- muted: red speaker
    local goldW = gold and Measure(f.gold, GOLD .. gold .. "|r") or 0
    f.gold:SetShown(gold ~= nil)
    if gold then
        f.gold:ClearAllPoints()
        f.gold:SetPoint("RIGHT", f, "RIGHT", -right, 0)
        right = right + goldW
        f.goldHit:ClearAllPoints()
        f.goldHit:SetPoint("TOPLEFT", f.gold, "TOPLEFT", -4, 3)
        f.goldHit:SetPoint("BOTTOMRIGHT", f.gold, "BOTTOMRIGHT", 4, -3)
        f.goldHit:Show()
    else
        f.goldHit:Hide()
    end
    local btn = f.bagsBtn
    if bags then
        btn.label:SetText(bags)
        local bw = math.ceil(Measure(btn.label, bags) + 10)
        btn:SetSize(bw, BAG_BTN_H)
        GT.FitText(btn.label, bw - 8)
        if gold then right = right + RIGHT_GAP end
        btn:ClearAllPoints()
        btn:SetPoint("RIGHT", f, "RIGHT", -right, 0)
        right = right + bw
        GT:SetButtonActive(btn, f.bagsOpen)               -- lit while the strip is open
        btn:Show()

        -- the picked item's icon, just before the button
        if iconId and not f.bagsOpen then                  -- not while the strip is open
            f.itemIcon:SetTexture(ItemIcon(iconId))
            f.itemIcon:ClearAllPoints()
            f.itemIcon:SetPoint("RIGHT", f, "RIGHT", -right - ICON_GAP, 0)
            f.itemIcon:Show()
            right = right + ICON_GAP + ICON_SIZE
        else
            f.itemIcon:Hide()
        end
    else
        btn:Hide()
        f.itemIcon:Hide()
        f.bagsOpen = false
    end

    -- the strip sits to the left of the bags text
    local stripW = 0
    if bags and f.bagsOpen then stripW = BuildStrip(f) else HideStrip(f) end
    local stripEdge = right + RIGHT_GAP
    if stripW > 0 then
        PlaceStrip(f, stripW, stripEdge)
        right = stripEdge + stripW
    end

    -- fps and latency are centered in the second bar and do not take space away from the chips.
    local perf = f.perfText
    local perfText, perfAlarm
    if perf then perfText, perfAlarm = PerfText() end
    f.perfBlink = perfAlarm and true or false
    -- while a shown ping is red, the sound plays right away and then repeats after the delay set on the Pings tab
    -- (default 30 s). The bar refreshes once a second, so a repeat can land up to 1 s later.
    if perfAlarm and GT.cfg and GT.cfg().miniPingSound == true then
        local now = GetTime()
        local delay = GT.cfg().miniPingDelay or 30
        if now - (f.perfSoundAt or -100) >= delay then
            f.perfSoundAt = now
            GT.PlayPingSound(PingSoundPath())
        end
    end
    if perf and perfText then
        perf:ClearAllPoints()
        local w = math.ceil(Measure(perf, perfText))
        perf:SetText(perfText)
        perf:SetWidth(w)
        perf:SetPoint("CENTER", f.secondary, "CENTER")
        perf:SetShown(true)
        f.secondary:SetWidth(w + PERF_PAD)
        local resized = f.secondary:GetHeight() ~= BAR_H
        f.secondary:SetHeight(BAR_H)
        local wasHidden = not f.secondary:IsShown()
        f.secondary:Show()
        if (wasHidden or resized) and GT.BarDock then GT.BarDock.Sync() end
    elseif perf then
        perf:Hide()
        if f.secondary:IsShown() then
            f.secondary:Hide()
            if GT.BarDock then GT.BarDock.Sync() end
        end
    end

    -- goal progress: a thin strip along the bottom edge, in the gathering view and in XP mode (GatherTimes_XP\MiniXP.lua)
    if GT.MiniXP and GT.MiniXP.UpdateGoalBar and not pinned then pcall(GT.MiniXP.UpdateGoalBar, f) end

    -- the XP button shows whether XP mode is on; XP mode replaces the chips with one line of XP information
    -- the XP button: shown or hidden by "Show XP button" (Minimize settings > XP); hiding it also turns XP mode off
    local btnOn = (GT.MiniXP and GT.MiniXP.ButtonShown()) and true or false   -- no XP module (switched off): no button
    if f.xpBtn then f.xpBtn:SetShown(btnOn) end
    if not btnOn and GT.MiniXP then GT.MiniXP.SetOn(false) end
    local xpOn = (btnOn and GT.MiniXP and GT.MiniXP.IsOn()) or false
    if f.xpBtn then GT:SetButtonActive(f.xpBtn, xpOn) end
    -- where the chips start: after the XP button when it is shown, right after the dropdown when it is hidden
    local lead = btnOn and LEAD or (LEAD - XP_BTN_W - 4)
    if xpOn then
        for _, chip in ipairs(f.chips) do chip.blink = nil; chip:Hide() end
        f.note:Hide()
        f.pagePrev:Hide(); f.pageNext:Hide()
        if pinned then
            -- Groups frame mode: the XP line is shown inside the frame
            f.groupsActive = true
            f.groupsOpen = true
            local summary = GT.MiniXP.SummaryText and GT.MiniXP.SummaryText() or GT.MiniXP.LineText()
            UpdateGroupsFrame(f, n, 0, 0, false, summary, true)
            HidePinnedBar(f)
            return
        end
        HideGroupsFrame(f)
        local lineW = availW - lead - right - MID_GAP
        f.xpLine:ClearAllPoints()
        f.xpLine:SetPoint("LEFT", f, "LEFT", lead + 2, 0)
        f.xpLine:SetWidth(math.max(20, lineW))
        pcall(GT.FitText, f.xpLine, math.max(20, lineW))   -- shrinks the font when the line is too long
        f.xpLine:SetText(GT.MiniXP.LineText())
        f.xpLine:Show()
        return
    end
    f.xpLine:Hide()


    -- chips: ONE fixed width for all of them (not adaptive).  It is wide enough for the widest group name plus the
    -- widest status / timer at the CURRENT font style and size.  Nothing is shrunk or clipped, so a timer is never
    -- cut off; when the chips do not fit on the bar, fewer of them are shown and the rest goes into "+N more".
    local labelW, statusW = 0, 0
    local auto = GT.cfg and GT.cfg().miniChipAuto ~= false     -- auto width: the node count is shown and sizes the chip
    for i = 1, n do
        local chip = f.chips[i] or NewChip(f)
        -- measured again only when the text or the font size changes (the font is set again on every measure)
        -- (compared field by field: no key string is built for each chip each second)
        local text = recs[i].disp
        local fpath, fsize, fflags = chip.label:GetFont()
        if chip.mText ~= text or chip.mPath ~= fpath or chip.mSize ~= fsize or chip.mFlags ~= fflags then
            chip.mText, chip.mPath, chip.mSize, chip.mFlags = text, fpath, fsize, fflags
            chip.mW = Measure(chip.label, text); chip.shownLabel = nil
        end
        if chip.mW > labelW then labelW = chip.mW end
    end
    if n > 0 then
        -- sized for the status words that are on the bar right now plus the longest timer in use.  Digits are not
        -- all equally wide in every font, so the sample is measured with 8 and with 0 and the wider one is kept.
        -- It only changes when a new status word or a longer timer shows up, not while the timers tick.
        local fs = f.chips[1].status
        local longest = 4                                    -- "8:88" at least
        for i = 1, n do
            local t = recs[i].timer
            if t and #t > longest then longest = #t end
        end
        -- statuses already measured: one table with a timer, one without (reused, not made again every second)
        wipe(seenWithTimer); wipe(seenNoTimer)
        for i = 1, n do
            local r = recs[i]
            local seen = r.timer and seenWithTimer or seenNoTimer
            if not seen[r.status] then
                seen[r.status] = true
                for _, d in ipairs(SAMPLE_DIGITS) do
                    local text = r.status
                    if r.timer then
                        local sample = string.rep(d, longest - 3) .. ":" .. d .. d
                        text = (text ~= "" and (text .. " ") or "") .. sample
                    end
                    local sw = Measure(fs, auto and (text .. " /88") or text)
                    if sw > statusW then statusW = sw end
                end
            end
        end
        statusW = math.ceil(statusW) + 2                     -- a little slack against rounding
    end
    local cellW = math.ceil(EDGE_W + TEXT_PAD + labelW + IN_GAP + statusW + TEXT_PAD)

    -- how many chips fit left of the right-hand info (all chips are cellW wide, GAP apart).  When not all of them
    -- fit, the chips are split into pages: "+N more" and the "<" ">" buttons follow the chips, and the buttons
    -- slide to the previous / next page (they wrap around).
    local room = availW - lead - right - MID_GAP
    local noteW = Measure(f.note, "+99 more (9/9)")
    local pagerW = 4 + PAGE_BTN_W + 2 + PAGE_BTN_W                -- gap + "<" + gap + ">"
    local function Fit(k) return k * cellW + (k - 1) * GAP end
    local perPage, pages = n, 1
    local groupsMode = false
    if pinned then
        -- Groups frame mode: the bar is replaced; every group is a chip in the frame
        groupsMode = true
        -- (no "Groups" button any more: the frame is always open)
        perPage, pages = 0, 1
        f.page = 1
    elseif n > 0 and (n < total or Fit(n) > room) then
        perPage = 0
        for k = n, 1, -1 do
            if Fit(k) + GAP + noteW + pagerW + 4 <= room then perPage = k; break end
        end
        if perPage == 0 and cellW <= room then perPage = 1 end    -- always keep one chip when it fits at all
        if perPage == 0 then perPage = n end
        pages = math.max(1, math.ceil(n / perPage))
    end
    if not groupsMode then HideGroupsFrame(f) end
    if (f.page or 1) < 1 then f.page = pages end          -- "<" on the first page: wrap to the last
    if (f.page or 1) > pages then f.page = 1 end          -- ">" on the last page (or fewer pages now): first page
    local base = ((f.page or 1) - 1) * perPage                      -- records before this page
    local shown = math.max(0, math.min(perPage, n - base))
    f.moreBase, f.moreShown, f.moreN, f.morePages = base, shown, n, pages

    local y = -(BAR_H - CELL_H) / 2
    local statusX = cellW - TEXT_PAD - statusW        -- left edge of the status column: the same in every chip
    for i, chip in ipairs(f.chips) do
        if i <= shown then
            local r = recs[base + i]
            chip.rec = r
            chip:ClearAllPoints()
            chip:SetPoint("TOPLEFT", f, "TOPLEFT", lead + (i - 1) * (cellW + GAP), y)
            chip:SetSize(cellW, CELL_H)
            chip.label:SetTextColor(r.lr, r.lg, r.lb)
            chip.status:SetTextColor(r.sr, r.sg, r.sb)
            chip.status:ClearAllPoints()
            chip.status:SetPoint("LEFT", chip, "LEFT", statusX, 1)
            chip.blink, chip.fast = r.blink, r.fast
            if r.blink then
                chip.glow:SetVertexColor(r.sr, r.sg, r.sb)
                chip.glow:Show()
            else
                chip.glow:Hide()
                chip.glow:SetAlpha(0)
                chip.status:SetAlpha(1)
            end
            chip.edge:SetVertexColor(r.lr, r.lg, r.lb, 1)
            if r.frac then
                if r.pr then chip.prog:SetVertexColor(r.pr, r.pg, r.pb, 1)      -- urgency tier
                else chip.prog:SetVertexColor(r.sr, r.sg, r.sb, 0.9) end
                chip.prog:SetWidth(math.max(1, (cellW - EDGE_W) * r.frac))
                chip.prog:Show()
            else
                chip.prog:Hide()
            end
            -- fixed size: full-size font (chosen style and size), natural width, never shrunk or clipped
            -- the label's font is restored only when its text changes; the status font is never shrunk, so it is not refitted each second
            if chip.shownLabel ~= r.disp then
                pcall(GT.FitText, chip.label, 10000)
                chip.label:SetText(r.disp)
                chip.shownLabel = r.disp
            end
            GT.SetTextIfChanged(chip.status, StatusText(r, auto))
            chip:Show()
        else
            chip.blink = nil
            chip.hovered = nil                          -- hidden: no hover any more (no OnLeave fires for a hidden frame)
            if GT.Tip.owner == chip then GT.Tip:Hide() end
            chip:Hide()
        end
    end

    -- how many chips blink now (read by the per-frame pulse above; counted once a second, not every frame)
    local blinking = 0
    for _, chip in ipairs(f.chips) do
        if chip.blink and chip:IsShown() then blinking = blinking + 1 end
    end
    f.blinkCount = blinking

    -- the note: nothing learned here, or the groups that did not fit (with the page buttons)
    f.note:ClearAllPoints()
    f.pagePrev:Hide(); f.pageNext:Hide()
    if total == 0 and not groupsMode then
        f.note:SetJustifyH("LEFT")
        f.note:SetPoint("LEFT", f, "LEFT", lead + 2, 0)
        f.note:SetWidth(math.max(20, room))
        -- groups exist but "hide idle groups" left none: say so instead of "no spots learned"
        local msg = (idleHidden or 0) > 0 and "No groups running or ready." or "No spots learned in this zone yet - gather something."
        f.note:SetText(GREY .. GT.TR(msg) .. "  " .. GT.TR("Right-click the bar to open the main frame.") .. "|r")
        f.note:Show()
    elseif groupsMode then
        f.note:Hide()
        f.groupsActive = true
        f.groupsOpen = true
        local line
        if total == 0 then      -- nothing to list: the note goes into the frame
            local msg = (idleHidden or 0) > 0 and "No groups running or ready." or "No spots learned in this zone yet - gather something."
            line = GREY .. GT.TR(msg) .. "|r"
        end
        UpdateGroupsFrame(f, n, cellW, statusW, auto, line)
        HidePinnedBar(f)
    elseif shown < total then
        -- fixed place: the "<" ">" buttons sit at the right end of the chip area and "+N more" right before them,
        -- so they stay where they are whatever the number of chips on the page
        local edge = right + MID_GAP
        f.note:SetJustifyH("RIGHT")
        f.note:SetWidth(0)
        local text = GT.TRF("+%d more", total - shown)
        if pages > 1 then text = text .. "  " .. (f.page or 1) .. "/" .. pages end
        f.note:SetText(GREY .. text .. "|r")
        f.note:Show()
        if pages > 1 then
            f.pageNext:ClearAllPoints()
            f.pageNext:SetPoint("RIGHT", f, "RIGHT", -edge, 0)
            f.pagePrev:ClearAllPoints()
            f.pagePrev:SetPoint("RIGHT", f.pageNext, "LEFT", -2, 0)
            f.note:SetPoint("RIGHT", f.pagePrev, "LEFT", -4, 0)
            f.pagePrev:Show(); f.pageNext:Show()
        else
            f.note:SetPoint("RIGHT", f, "RIGHT", -edge, 0)
        end
    else
        f.note:Hide()
    end
    -- hover / click area over "+N more"
    if f.noteHit then
        if total > 0 and shown < total and f.note:IsShown() then
            f.noteHit:ClearAllPoints()
            f.noteHit:SetPoint("TOPLEFT", f.note, "TOPLEFT", -4, 3)
            f.noteHit:SetPoint("BOTTOMRIGHT", f.note, "BOTTOMRIGHT", 4, -3)
            f.noteHit:Show()
        else
            f.noteHit:Hide()
        end
    end
end

-- The bar and Groups frame dropdowns mirror the main window's item list and checked-item selection.
function GT:SyncBarDropdown()
    local f, m = self.bar, self.main
    if not (f and f.dropdown and m and m.dropdown) then return end
    local items, label = m.dropdown.items, m.dropdown.multiLabel
    -- the bar's dropdown and the one in the Groups frame header
    for _, dd in ipairs({ f.dropdown, f.groupsFrame and f.groupsFrame.dropdown or false }) do
        if dd then
            if dd._src ~= items then
                dd._src = items
                dd:SetItems(items)
                dd.selected = nil
            end
            if dd.multiLabel ~= label then dd:SetMultiLabel(label) end
        end
    end
end


function GT:UpdateMiniBar()
    local f = self.bar
    if not (f and f:IsShown()) then return end
    pcall(self.RefreshMainDropdown, self)       -- keeps the list and the pick current while the window is hidden
    pcall(self.SyncBarDropdown, self)
    local ok, n, total, bags, gold, iconId, idleHidden = pcall(GT.BuildMiniBarData)
    if ok then
        ok, n = pcall(Layout, f, n, total, bags, gold, iconId, idleHidden)      -- (n carries the error text when this fails)
    end
    if not ok then
        if not f._errored then f._errored = true; GT.ReportError("mini bar", n) end
    else
        f._errored = nil
    end
end

function GT:CreateMiniBar()
    if self.bar then return self.bar end
    local ui = GatherTimesDB._ui
    local f = self:CreateFlatFrame("GatherTimesBar", UIParent, 200, BAR_H)
    -- DIALOG sits above the character frame, buffs, the minimap and its buttons (all MEDIUM / HIGH), and below
    -- tooltips.
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:EnableMouse(true)
    f:SetScale(ui.barScale or 1)      -- independent of the main window size (ui.scale)
    f.chips = {}

    -- docked: edge to edge along the top of the screen
    local topOff = (GatherTimesDB and GatherTimesDB._ui and GatherTimesDB._ui.barTopOffset) or 0   -- Minimize > Bar
    f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, -topOff)
    f:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", 0, -topOff)
    f:SetHeight(BAR_H)

    -- Second panel: dynamically sized around FPS and ping, with the same height as the main bar.
    -- As a child it follows the main bar's scale, visibility and fade automatically.
    local secondary = self:CreateFlatFrame("GatherTimesBarSecondary", f, 1, BAR_H)
    secondary:SetFrameStrata("DIALOG")
    secondary:EnableMouse(false)
    secondary:SetPoint("TOP", f, "BOTTOM", 0, 0)
    f.secondary = secondary
    secondary.perfText = GT.Font(secondary, nil, "OVERLAY", "GameFontHighlightSmall")
    secondary.perfText:SetJustifyH("CENTER")
    secondary.perfText:SetWordWrap(false)
    secondary.perfText:Hide()
    f.perfText = secondary.perfText

    -- item dropdown, before the first group
    f.dropdown = self:CreateDropdown(f, DD_W, DD_H, { GT.TR("All checked") }, function(index, _, checked)
        GT:PickMainItem(index, checked)
    end, 12, DD_ROW_H, true, { bulk = function(checked, indices) GT:SetMainItemsChecked(indices, checked) end,
        text = function(index) GT:FocusMainItem(index) end })
    f.dropdown:SetPoint("LEFT", f, "LEFT", PAD, 0)
    f.dropdown:HookScript("OnClick", function() GT:RefreshMainDropdown(); GT:SyncBarDropdown() end)

    -- "XP" button, right after the dropdown: turns XP mode on and off (GatherTimes_XP\MiniXP.lua).  Picking an item turns it off.
    local xpBtn = self:CreateFlatButton(f, "XP", XP_BTN_W, DD_H)
    xpBtn:SetPoint("LEFT", f.dropdown, "RIGHT", 4, 0)
    xpBtn:SetScript("OnClick", function()
        if GT.MiniXP then GT.MiniXP.SetOn(not GT.MiniXP.IsOn()) end
        GT:UpdateMiniBar()
    end)
    xpBtn:HookScript("OnEnter", function(b)
        if GT.MiniXP then GT.MiniXP.ShowTip(b) end
    end)
    xpBtn:HookScript("OnLeave", function() GT.Tip:Hide() end)
    f.xpBtn = xpBtn

    f.note = GT.Font(f, nil, "OVERLAY", "GameFontDisableSmall")
    f.note:SetJustifyH("LEFT")
    f.note:SetWordWrap(false)
    -- "<" / ">" next to "+N more": slide to the previous / next page of chips (wraps around)
    f.page = 1
    f.pagePrev = self:CreateFlatButton(f, "", PAGE_BTN_W, BAG_BTN_H)
    GT.SetIcon(f.pagePrev.label, "chevron-left", "<", 12)
    f.pageNext = self:CreateFlatButton(f, "", PAGE_BTN_W, BAG_BTN_H)
    GT.SetIcon(f.pageNext.label, "chevron-right", ">", 12)
    f.pagePrev:SetScript("OnClick", function()
        f.page = (f.page or 1) - 1
        GT:UpdateMiniBar()
    end)
    f.pageNext:SetScript("OnClick", function()
        f.page = (f.page or 1) + 1
        GT:UpdateMiniBar()
    end)
    f.pagePrev:Hide(); f.pageNext:Hide()

    -- Groups frame (option miniBarMode = "groups"): replaces the hidden bar (Layout shows it instead of the chips)
    f.popChips = {}
    local gf = self:CreateFlatFrame("GatherTimesBarGroups", f, 100, 60)
    gf:SetFrameStrata("DIALOG")
    gf:SetFrameLevel(f:GetFrameLevel() + 20)
    gf:EnableMouse(true)
    -- drag it anywhere (by its title band or the gaps between chips); the place is remembered (_ui.groupsPos).
    -- Right-click on it puts it back under the button.
    gf:SetMovable(true)
    gf:SetClampedToScreen(true)
    gf:RegisterForDrag("LeftButton")
    gf:SetScript("OnDragStart", function(s) s.dragging = true; s:StartMoving() end)
    gf:SetScript("OnDragStop", function(s)
        s:StopMovingOrSizing()
        s.dragging = false
        local ui = GatherTimesDB and GatherTimesDB._ui
        local left, top = s:GetLeft(), s:GetTop()
        if ui and left and top then
            local sc = s:GetEffectiveScale()
            ui.groupsPos = { x = left * sc, y = top * sc }
        end
        s:ClearAllPoints()
        local pos = ui and ui.groupsPos
        if pos then s:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", pos.x / s:GetEffectiveScale(), pos.y / s:GetEffectiveScale()) end
    end)
    gf:SetScript("OnMouseUp", function(s, button)
        if button == "RightButton" and not s.dragging then
            local ui = GatherTimesDB and GatherTimesDB._ui
            if ui then ui.groupsPos = nil end
            GT:UpdateMiniBar()
        end
    end)
    gf.title = GT.Font(gf, nil, "OVERLAY", "GameFontNormalSmall")
    gf.title:SetJustifyH("RIGHT")
    gf.hint = GT.Font(gf, nil, "OVERLAY", "GameFontDisableSmall")
    gf.hint:SetPoint("LEFT", gf.title, "RIGHT", 10, 0)
    gf.hint:SetText(GT.TR("Drag to move, right-click to reset"))
    -- the status line under the header: ready / waiting / idle counts
    gf.statusLine = GT.Font(gf, nil, "OVERLAY", "GameFontDisableSmall")
    gf.statusLine:SetPoint("TOPLEFT", gf, "TOPLEFT", 8, -(HEAD_H + 4))
    -- header row: the same item dropdown and XP button as on the bar (they share the pick and the XP mode with it)
    gf.dropdown = self:CreateDropdown(gf, DD_W, DD_H, { GT.TR("All checked") }, function(index, _, checked)
        GT:PickMainItem(index, checked)
    end, 12, DD_ROW_H, true, { bulk = function(checked, indices) GT:SetMainItemsChecked(indices, checked) end,
        text = function(index) GT:FocusMainItem(index) end })
    gf.dropdown:SetPoint("TOPLEFT", gf, "TOPLEFT", 6, -3)
    gf.dropdown:SetListLevel(math.max(50, gf:GetFrameLevel() + 30))      -- above the chips and the footer
    gf.dropdown:HookScript("OnClick", function() GT:RefreshMainDropdown(); GT:SyncBarDropdown() end)
    gf.xpBtn = self:CreateFlatButton(gf, "XP", XP_BTN_W, DD_H)
    gf.xpBtn:SetPoint("LEFT", gf.dropdown, "RIGHT", 4, 0)
    gf.xpBtn:SetScript("OnClick", function()
        if GT.MiniXP then GT.MiniXP.SetOn(not GT.MiniXP.IsOn()) end
        GT:UpdateMiniBar()
    end)
    gf.xpBtn:HookScript("OnEnter", function(b)
        if GT.MiniXP then GT.MiniXP.ShowTip(b) end
    end)
    gf.xpBtn:HookScript("OnLeave", function() GT.Tip:Hide() end)
    gf.xpBtn:Hide()
    -- the red "x" of the bar: closes it (and with it the frame)
    gf.closeBtn = self:CreateFlatButton(gf, "x", BTN_W, BTN_W)
    gf.closeBtn:SetPoint("TOPRIGHT", gf, "TOPRIGHT", -3, -4)
    gf.closeBtn:SetScript("OnClick", function() GT:CloseBar() end)
    local function PaintGfX() gf.closeBtn.label:SetTextColor(1, 0.2, 0.2) end
    PaintGfX()
    GT:RegisterSkinUpdater(PaintGfX)
    -- "B": back to the normal bar
    gf.switchBtn = self:CreateFlatButton(gf, "B", BTN_W, BTN_W)
    gf.switchBtn:SetPoint("TOPRIGHT", gf, "TOPRIGHT", -(3 + BTN_W + 4), -4)
    gf.switchBtn:SetScript("OnClick", function() GT:SetBarMode("bar") end)
    ModeTip(gf.switchBtn, "Switch to the normal bar")

    -- "Idle" / "Sort": the Hide idle and Sort by urgency settings, on the card so they change without the settings
    gf.idleBtn = CaptionButton(gf, "Idle", 30, BTN_W)
    gf.idleBtn:SetPoint("TOPRIGHT", gf, "TOPRIGHT", -(8 + 30 + 4), -(HEAD_H + 4))   -- right end of the status line
    gf.idleBtn:SetScript("OnClick", function()
        GT.cfg().miniHideIdle = not (GT.cfg().miniHideIdle == true)
        GT:UpdateMiniBar()
    end)
    ModeTip(gf.idleBtn, "Hide idle groups")
    gf.sortBtn = CaptionButton(gf, "Sort", 30, BTN_W)
    gf.sortBtn:SetPoint("TOPRIGHT", gf, "TOPRIGHT", -8, -(HEAD_H + 4))
    gf.sortBtn:SetScript("OnClick", function()
        GT.cfg().miniSortUrgency = not (GT.cfg().miniSortUrgency == true)
        GT:UpdateMiniBar()
    end)
    ModeTip(gf.sortBtn, "Sort by urgency")
    -- "<" ">": chips per line, 3 to 10 (saved in _ui.groupsCols; until the first click the number follows the group count)
    local function StepCols(delta)
        local ui = GatherTimesDB and GatherTimesDB._ui
        if not ui then return end
        local cur = tonumber(ui.groupsCols) or math.max(3, AutoCols(f.gfN or 3))
        ui.groupsCols = math.max(3, math.min(10, math.floor(cur) + delta))
        f.gfCols = nil                                      -- lay the chips out again right now
        GT:UpdateMiniBar()
        if gf.colsPrev:IsMouseOver() then gf.colsPrev:GetScript("OnEnter")(gf.colsPrev)
        elseif gf.colsNext:IsMouseOver() then gf.colsNext:GetScript("OnEnter")(gf.colsNext) end   -- tooltip shows the new number
    end
    local function ColsTip(b)
        GT.Tip:SetOwner(b, "ANCHOR_BOTTOM")
        GT.Tip:AddLine(GT.TRF("Chips per line: %d", f.gfCols or 0), 1, 1, 1)
        GT.Tip:AddLine(GT.TR("3 to 10"), 0.6, 0.6, 0.6)
        GT.Tip:Show()
    end
    gf.colsPrev = self:CreateFlatButton(gf, "<", 16, BTN_W)
    gf.colsPrev:SetPoint("LEFT", gf.title, "RIGHT", 6, 0)
    gf.colsPrev:SetScript("OnClick", function() StepCols(-1) end)
    gf.colsNext = self:CreateFlatButton(gf, ">", 16, BTN_W)
    gf.colsNext:SetPoint("LEFT", gf.colsPrev, "RIGHT", 2, 0)
    gf.colsNext:SetScript("OnClick", function() StepCols(1) end)
    for _, b in ipairs({ gf.colsPrev, gf.colsNext }) do
        b:HookScript("OnEnter", ColsTip)
        b:HookScript("OnLeave", function() GT.Tip:Hide() end)
    end
    -- XP mode: the hero / pet XP line takes the place of the chips
    gf.xpText = GT.Font(gf, nil, "OVERLAY", "GameFontHighlightSmall")
    gf.xpText:SetJustifyH("LEFT")
    gf.xpText:SetJustifyV("TOP")
    gf.xpText:SetWordWrap(true)
    gf.xpText:Hide()
    local function Strip(layer, r, g, b, a)
        local t = gf:CreateTexture(nil, layer)
        t:SetColorTexture(r, g, b, a)
        t:Hide()
        return t
    end
    gf.barBg = Strip("ARTWORK", 1, 1, 1, 0.15)
    gf.barFill = Strip("OVERLAY", 0.58, 0, 0.55, 1)
    gf.barFill:SetPoint("TOPLEFT", gf.barBg, "TOPLEFT", 0, 0)
    gf.barFill:SetHeight(8)
    gf.barRest = Strip("OVERLAY", 0, 0.39, 0.88, 0.6)
    gf.barRest:SetHeight(8)
    for _, key in ipairs({ "lootL", "lootR" }) do
        gf[key] = GT.Font(gf, nil, "OVERLAY", "GameFontHighlightSmall")
        gf[key]:SetJustifyH(key == "lootL" and "LEFT" or "RIGHT")
        gf[key]:SetJustifyV("TOP")
        gf[key]:Hide()
    end
    gf.historyBtn = self:CreateFlatButton(gf, "Session history", SUM.histW, BTN_W)
    gf.historyBtn.label:SetText(GT.TR("Session history") .. " >")
    gf.historyBtn:SetScript("OnClick", function()
        if GT.MiniXP and GT.MiniXP.ToggleHistoryFrame then GT.MiniXP.ToggleHistoryFrame(gf) end   -- opens beside the card
    end)
    gf:HookScript("OnHide", function()                    -- the card itself went away: close the window beside it
        if GT.MiniXP and GT.MiniXP.CloseHistoryFrame then GT.MiniXP.CloseHistoryFrame() end
    end)
    gf.historyBtn:SetFrameLevel(gf:GetFrameLevel() + 10)
    gf.historyBtn:Hide()
    -- header band: a faint lighter strip with a divider under it, so the controls read as one title bar
    gf.headBg = gf:CreateTexture(nil, "ARTWORK")
    gf.headBg:SetTexture(FLAT)
    gf.headBg:SetVertexColor(1, 1, 1, 0.06)
    gf.headBg:SetPoint("TOPLEFT", gf, "TOPLEFT", 1, -1)
    gf.headBg:SetPoint("TOPRIGHT", gf, "TOPRIGHT", -1, -1)
    gf.headBg:SetHeight(HEAD_H - 1)
    gf.headLine = gf:CreateTexture(nil, "ARTWORK")
    gf.headLine:SetTexture(FLAT)
    gf.headLine:SetVertexColor(1, 1, 1, 0.14)
    gf.headLine:SetHeight(1)
    gf.headLine:SetPoint("TOPLEFT", gf, "TOPLEFT", 1, -HEAD_H)
    gf.headLine:SetPoint("TOPRIGHT", gf, "TOPRIGHT", -1, -HEAD_H)
    gf:Hide()
    f.groupsFrame = gf
    f.gold = GT.Font(f, nil, "OVERLAY", "GameFontNormalSmall")
    -- XP mode: all the hero / pet XP information in one line, in place of the chips (GatherTimes_XP\MiniXP.lua)
    f.xpLine = GT.Font(f, nil, "OVERLAY", "GameFontHighlightSmall")
    f.xpLine:SetJustifyH("LEFT")
    f.xpLine:SetWordWrap(false)
    f.xpLine:Hide()

    f.gold:SetJustifyH("RIGHT")
    f.gold:SetWordWrap(false)

    -- the "<" / ">" button: opens / closes the strip of every ticked item.  Right-click opens the main window.
    f.bagsBtn = self:CreateFlatButton(f, "<", 30, BAG_BTN_H)
    f.bagsBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    f.bagsBtn:SetScript("OnClick", function(_, button)
        if button == "RightButton" then GT:OpenMainFrame() else GT:ToggleBagsStrip() end
    end)
    f.bagsBtn:Hide()

    -- icon of the item picked in the dropdown, shown before the "<" / ">" button (Layout places it)
    f.itemIcon = f:CreateTexture(nil, "ARTWORK")
    f.itemIcon:SetSize(ICON_SIZE, ICON_SIZE)
    f.itemIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    f.itemIcon:Hide()

    -- hover area over the gold text: shows the session summary tooltip
    local hit = CreateFrame("Frame", nil, f)
    hit:EnableMouse(true)
    hit:SetScript("OnEnter", function(s) ShowSummaryTip(s) end)
    hit:SetScript("OnLeave", function() GT.Tip:Hide() end)
    hit:SetScript("OnMouseUp", function(s, button)      -- right-click twice here resets the session (the summary is printed first)
        if button ~= "RightButton" then return end
        if GetTime() - resetArmed <= RESET_CONFIRM then
            resetArmed = 0
            GT.ResetSessionStats()
        else
            resetArmed = GetTime()                       -- first click: ask for the second one
        end
        ShowSummaryTip(s)                                -- show the confirm / reset line straight away
    end)
    hit:Hide()
    f.goldHit = hit

    -- hover area over "+N more": lists the groups that are not on the bar; click goes to the next page
    local more = CreateFrame("Frame", nil, f)
    more:EnableMouse(true)
    more:SetScript("OnEnter", function(sf) ShowMoreTip(sf) end)
    more:SetScript("OnLeave", function() GT.Tip:Hide() end)
    more:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" then GT:OpenMainFrame(); return end
        f.page = (f.page or 1) + 1
        GT:UpdateMiniBar()
    end)
    more:Hide()
    f.noteHit = more
    GT:RegisterSkinUpdater(function() PaintBarBackground(f) end)
    PaintBarBackground(f)

    -- red "x" at the far right: hides the bar (UI\MiniBar.lua GT:CloseBar)
    local closeBtn = self:CreateFlatButton(f, "", BTN_W, BTN_W)
    GT.SetIcon(closeBtn.label, "x", "x", 13)
    closeBtn:SetPoint("RIGHT", f, "RIGHT", -3, 0)
    closeBtn:SetScript("OnClick", function() GT:CloseBar() end)
    f.closeBtn = closeBtn
    local function PaintCloseX() closeBtn.label:SetTextColor(1, 0.2, 0.2) end
    PaintCloseX()
    GT:RegisterSkinUpdater(PaintCloseX)
    -- "G": switch to the Groups frame (the bar is hidden, the frame replaces it)
    f.switchBtn = self:CreateFlatButton(f, "G", BTN_W, BTN_W)
    f.switchBtn:SetPoint("RIGHT", f, "RIGHT", -(3 + BTN_W + 4), 0)
    f.switchBtn:SetScript("OnClick", function() GT:SetBarMode("groups") end)
    ModeTip(f.switchBtn, "Switch to the Groups frame")

    -- "^": brings the main window back (the same as a right-click on the bar)
    f.restoreBtn = self:CreateFlatButton(f, "", BTN_W, BTN_W)
    GT.SetIcon(f.restoreBtn.label, "maximize", "^", 13)
    f.restoreBtn:SetPoint("RIGHT", f, "RIGHT", -(3 + 2 * (BTN_W + 4)), 0)
    f.restoreBtn:SetScript("OnClick", function() GT:ToggleMainWindow() end)
    ModeTip(f.restoreBtn, "Show or hide the main window")

    -- "Sound" / "Muted": one click turns the ping sound and the Friend / Guild voice off or on together
    f.muteBtn = self:CreateFlatButton(f, "", MUTE_W, BTN_W)
    GT.SetIcon(f.muteBtn.label, "volume", "Sound", 13)
    f.muteBtn:SetPoint("RIGHT", f, "RIGHT", -(3 + 2 * (BTN_W + 4) + BTN_W + 4), 0)
    f.muteBtn:SetScript("OnClick", function() GT:ToggleMute() end)
    ModeTip(f.muteBtn, "Mute or unmute the ping sound and the Friend / Guild voice")

    PaintBarBackground(f)                          -- the "<" and "x" buttons exist now: give them the bar opacity too

    -- right-click anywhere on the bar opens the main window (the note on an empty bar says so)
    f:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" then GT:OpenMainFrame() end
    end)

    -- refresh once a second (the main window is hidden, so its own update loop is not running)
    local acc, tipAcc = 0, 0
    f:SetScript("OnUpdate", function(s, elapsed)
        -- blink: smooth pulse every frame for the chips whose timer is nearly 0. The loop runs only while the
        -- once-a-second refresh has counted a blinking chip (s.blinkCount), so an idle bar does no work here.
        local t = GetTime()
        if (s.blinkCount or 0) > 0 then
            for _, chip in ipairs(s.chips) do
                if chip.blink and chip:IsShown() then
                    local pulse = 0.5 + 0.5 * math.sin(t * (chip.fast and 12 or 6))   -- ~2 Hz, ~4 Hz in the last seconds
                    chip.glow:SetAlpha(0.12 + 0.38 * pulse)
                    chip.status:SetAlpha(0.4 + 0.6 * pulse)
                end
            end
        end
        -- the fps / latency text blinks while a latency is 500 ms or more
        if s.perfText and s.perfText:IsShown() then
            if s.perfBlink then
                s.perfText:SetAlpha(0.3 + 0.7 * (0.5 + 0.5 * math.sin(t * 6)))
            elseif s.perfText:GetAlpha() ~= 1 then
                s.perfText:SetAlpha(1)
            end
        end
        StepFade(s, elapsed)                            -- auto-fade (combat / mouse away), smooth every frame
        tipAcc = tipAcc + elapsed
        if tipAcc >= 0.25 then
            tipAcc = 0
            for _, chip in ipairs(s.chips) do
                if chip.hovered and chip:IsShown() and chip:IsMouseOver() and GT.cfg().miniChipTip ~= false then
                    ShowChipTip(chip, true)             -- the node timers, live while the tooltip is open
                end
            end
        end
        if s.groupsOpen and tipAcc == 0 then               -- same for the chips in the groups frame
            for _, pc in ipairs(s.popChips) do
                if pc.hovered and pc:IsShown() and pc:IsMouseOver() and GT.cfg().miniChipTip ~= false then
                    ShowChipTip(pc, true)
                end
            end
        end
        acc = acc + elapsed
        if acc < 1 then return end
        acc = 0
        GT:UpdateMiniBar()
        if GT.MiniXP and s.xpBtn and s.xpBtn:IsShown() and s.xpBtn:IsMouseOver() and GT.Tip.owner == s.xpBtn then
            GT.MiniXP.ShowTip(s.xpBtn)                  -- keep the XP tooltip live while it is open
        end
        if s.goldHit and s.goldHit:IsShown() and s.goldHit:IsMouseOver() and GT.Tip.owner == s.goldHit then
            ShowSummaryTip(s.goldHit)                   -- keep the numbers live while it is open
        end
        -- the same two tooltips on the Groups frame's own XP button and gold text
        local gfr = s.groupsFrame
        if gfr and gfr:IsShown() then
            if GT.MiniXP and gfr.xpBtn:IsShown() and gfr.xpBtn:IsMouseOver() and GT.Tip.owner == gfr.xpBtn then
                GT.MiniXP.ShowTip(gfr.xpBtn)
            end
            local gh = gfr.info and gfr.info.hit
            if gh and gh:IsShown() and gh:IsMouseOver() and GT.Tip.owner == gh then ShowSummaryTip(gh) end
        end
    end)
    -- the game frames make room while the bar is shown and return when it goes away (UI\BarDock.lua)
    f:SetScript("OnShow", function()
        acc = 0
        GT:ApplyBarFade()
        GT:UpdateMiniBar()
        if GT.BarDock then GT.BarDock.Sync() end
    end)
    f:SetScript("OnHide", function()
        f.bagsOpen = false                              -- the strip closes with the bar
        f.groupsOpen = false                            -- and so does the groups frame
        if f.groupsFrame then CancelFade(f.groupsFrame); f.groupsFrame._closing = nil; f.groupsFrame:Hide() end
        if GT.BarDock then GT.BarDock.Sync() end
    end)
    f:Hide()
    self.bar = f
    return f
end

-- true: hide the main window and show the bars.  false: hide the bars and show the main window.
-- "Always show minimized panel" (PanelMinimize.lua).  On: the bar stays up whatever the main window and the other
-- windows do.  Off: the bar appears only when the "-" button is clicked, and goes away when the window comes back.
function GT:AlwaysShowBar()
    local c = GT.cfg and GT.cfg()
    return c and c.miniAlwaysShow == true or false
end

function GT:ShowBarAlways()
    if not self.main then return end
    if self._barDismissed then return end            -- closed with the red x: stays closed until the addon is opened again
    local ok, bar = pcall(self.CreateMiniBar, self)
    if not ok then GT.ReportError("mini bar", bar); return end
    ShowWithFade(bar)
end

-- the red "x" on the bar: hide the bar, leave the main window alone
function GT:CloseBar()
    local ui = GatherTimesDB and GatherTimesDB._ui
    self._barDismissed = true
    if ui then ui.minimized = false end
    if self.bar then HideWithFade(self.bar) end
    if self.Tip then self.Tip:Hide() end
end

-- called when the option is switched: on shows the bar, off hides it unless the window is minimized
function GT:ApplyAlwaysBar()
    if self:AlwaysShowBar() then
        self._barDismissed = nil
        self:ShowBarAlways()
    else
        local ui = GatherTimesDB and GatherTimesDB._ui
        if self.bar and not (ui and ui.minimized) then HideWithFade(self.bar) end
    end
end

-- Switching fades both ways: the window fades out as the bar fades in, and the bar fades out as the window
-- fades in (the window's own OnShow fade-in runs as before).  "Always show" keeps the bar up, so it does not fade.
function GT:SetMinimized(on)
    local ui = GatherTimesDB and GatherTimesDB._ui
    if not (ui and self.main) then return end
    local main = self.main
    if on then
        self._barDismissed = nil            -- minimizing brings the bar back even after the red x
        local ok, bar = pcall(self.CreateMiniBar, self)
        if not ok then GT.ReportError("mini bar", bar); return end      -- main window stays as it is
        ui.minimized = true
        ShowWithFade(bar)
        if main:IsShown() then
            FadeFrame(main, 1, 0, SWITCH_FADE, function()
                self._minimizing = true     -- the main window's OnHide must not count this as "closed"
                main:Hide()
                self._minimizing = nil
            end)
        end
    else
        ui.minimized = false
        local bar = self.bar
        if bar and not self:AlwaysShowBar() then HideWithFade(bar) end
        CancelFade(main)                    -- a fade-out still running must not fight the window's fade-in
        main:Show()
    end
end

-- Preview: the Minimize settings show the bar while they are open, so each option can be seen as it is changed.
-- Only undone if the preview is what showed the bar: a bar that was already on (always shown, minimized) stays on.
GT.barPreviewing = false
function GT:SetBarPreview(on)
    on = on and true or false
    if on == self.barPreviewing then return end
    local ui = GatherTimesDB and GatherTimesDB._ui
    if on then
        if not (self.main and ui) then return end
        if self.bar and self.bar:IsShown() then return end
        local ok, bar = pcall(self.CreateMiniBar, self)
        if not ok then GT.ReportError("mini bar", bar); return end
        ShowWithFade(bar)
        self.barPreviewing = true
    else
        self.barPreviewing = false
        if self.bar and not self:AlwaysShowBar() and not (ui and ui.minimized) then HideWithFade(self.bar) end
    end
    if self.bar then self:UpdateMiniBar() end
end

function GT:ToggleMinimized()
    local ui = GatherTimesDB and GatherTimesDB._ui
    self:SetMinimized(not (ui and ui.minimized))
end

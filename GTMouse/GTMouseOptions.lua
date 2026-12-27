-- GTMouseOptions.lua : the standalone GTMouse window (/gtm). Settings are read and written through GTMouse.
local mouse = _G.GTMouse
if not mouse then return end

local WIDTH, HEIGHT = 340, 520
local MARGIN = 16
local GOLD = { 0.72, 0.58, 0.2 }

local frame = CreateFrame("Frame", "GTMouseOptionsFrame", UIParent)
local contentParent = frame
frame:SetSize(WIDTH, HEIGHT)
frame:SetPoint("CENTER")
frame:SetFrameStrata("DIALOG")
frame:SetMovable(true)
frame:SetClampedToScreen(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:Hide()
tinsert(UISpecialFrames, "GTMouseOptionsFrame")     -- Esc closes the menu

-- Layering: the label hover areas are wide and sit under the controls, so every control is raised above them.
-- Without this, a hover area drawn over a control's middle takes its clicks, and only the top and bottom edges respond.
local HOVER_LEVEL, CONTROL_LEVEL = 1, 3
local function Raise(region, level)
    region:SetFrameLevel(contentParent:GetFrameLevel() + level)
end

-- tooltips: shown on hover for every control in this window (keys match the settings, or a name for other controls)
local TIPS = {
    gtmoveEnabled = { "Enable GTMouse", "Master switch. When off, the key binding, slash commands, automatic mouse-look and the red arrow do nothing. It is off by default; once turned on it stays on after reload or login." },
    gtmoveMount = { "Turn on when mounted", "Turn mouse-look on when you mount and off when you dismount. It is never turned on by login or reload." },
    gtmoveAutoPauseUI = { "Pause while windows are open", "Pause mouse-look when common game panels open, and resume it after they close if GTMouse started it." },
    gtmoveDoubleRight = { "Double right-click turns mouse-look on", "Double-click the right mouse button within 0.4 seconds to start mouse-look." },
    gtmoveDoubleRightConfirm = { "Confirm with Yes first", "When a double right-click starts mouse-look, show a small panel with a Yes button above your character first. Drag it to move it. Yes starts mouse-look; a left click outside the panel, or no answer after 6 seconds, cancels. Off: a double right-click starts mouse-look straight away." },
    gtmoveFarmArrow = { "Player arrow on HUD", "While mouse-look is on and a HUD (FarmHud or the GatherTimes HUD) is showing, draw the player arrow." },
    gtmoveArrowColor = { "Arrow colour", "Colour of the player arrow on the HUD." },
    gtmoveSensitivity = { "Sensitivity", "How quickly the camera turns in mouse-look, from 1 (slow) to 10 (fast). This is a game setting shared by all characters." },
    gtmoveArrowSize = { "Arrow size", "Size of the player arrow on the HUD, in pixels." },
    gtmoveArrowOpacity = { "Arrow opacity", "Opacity of the player arrow on the HUD." },
    gtmoveArrowHideStationary = { "Fade while stationary", "Fade the player arrow after standing still for the configured delay. It reappears when you move." },
    gtmoveArrowStationaryDelay = { "Stationary fade delay", "Seconds to wait before fading the player arrow while stationary." },
    gtmoveCharMarker = { "Character marker without a HUD", "Show an animated ring at the centre of the screen while mouse-look is on and no gathering HUD is active." },
    gtmoveNoteTop = { "Notice position", "Vertical position of mouse-look notices, in pixels from the top of the screen." },
    gtmoveNoteSecs = { "Notice time", "How long mouse-look notices stay on screen, in seconds." },
    gtmoveCursorTrail = { "Cursor trail after looking", "After mouse-look ends, a pulsing ring follows the cursor for about 1.5 seconds so you can find it." },
    gtmoveTrailColor = { "Trail colour", "Colour of the cursor trail and the character marker. Click to choose a colour." },
    gtmoveTrailOpacity = { "Trail opacity", "How visible the cursor trail and the character marker are." },
    gtmoveCursorSpot = { "Show cursor spot while looking", "While mouse-look is on, a ring with a crosshair marks where the cursor was when mouse-look started." },
    gtmoveSpotColor = { "Spot colour", "Colour of the cursor spot. Click to choose a colour." },
    gtmoveSpotOpacity = { "Spot opacity", "How visible the cursor spot is." },
    gtmoveCursorSpotSize = { "Spot size", "Size of the cursor spot: Tiny, Small, Medium or Large." },
    keybind = { "Key binding", "Click the button, then press the key to assign this action. Right-click clears it. Esc cancels." },
    close = { "Close", "Close this window. Esc also closes it." },
}

-- attaches the tooltip for TIPS[key] to a region (a frame or button); does nothing if the key has no tip
local function Tip(region, key)
    local tip = TIPS[key]
    if not tip then return end
    region:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(tip[1], 1, 0.82, 0)
        GameTooltip:AddLine(tip[2], 1, 1, 1, true)
        GameTooltip:Show()
    end)
    region:SetScript("OnLeave", function() GameTooltip:Hide() end)
end
frame:HookScript("OnHide", function() GameTooltip:Hide() end)

-- an invisible area over a label, so the tooltip also shows when the label text is pointed at. It still lets the
-- window be dragged, since the drag is passed on to the window.
local function HoverArea(x, y, width, height, key)
    local hover = CreateFrame("Frame", nil, contentParent)
    Raise(hover, HOVER_LEVEL)
    hover:SetPoint("TOPLEFT", x, y)
    hover:SetSize(width, height)
    hover:EnableMouse(true)
    hover:RegisterForDrag("LeftButton")
    hover:SetScript("OnDragStart", function() frame:StartMoving() end)
    hover:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)
    Tip(hover, key)
end

local background = frame:CreateTexture(nil, "BACKGROUND")
background:SetAllPoints()
background:SetColorTexture(0.045, 0.05, 0.065, 0.97)

local function AddBar(point, relativePoint, x, y, width, height)
    local bar = frame:CreateTexture(nil, "BORDER")
    bar:SetPoint(point, frame, relativePoint, x, y)
    bar:SetSize(width, height)
    bar:SetColorTexture(GOLD[1], GOLD[2], GOLD[3], 1)
end
AddBar("TOPLEFT", "TOPLEFT", 0, 0, WIDTH, 2)
AddBar("BOTTOMLEFT", "BOTTOMLEFT", 0, 0, WIDTH, 2)
AddBar("TOPLEFT", "TOPLEFT", 0, 0, 2, HEIGHT)
AddBar("TOPRIGHT", "TOPRIGHT", 0, 0, 2, HEIGHT)

local titleBar = frame:CreateTexture(nil, "ARTWORK")
titleBar:SetPoint("TOPLEFT", 2, -2)
titleBar:SetPoint("TOPRIGHT", -2, -2)
titleBar:SetHeight(24)
titleBar:SetColorTexture(0.12, 0.14, 0.19, 1)

-- header: the addon name; the On / Off state sits at the right, next to the close button
local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
title:SetPoint("CENTER", titleBar, "CENTER")
title:SetText("GTMouse by GatherTimes")
local status = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
local function UpdateTitle()
    status:SetText(mouse.IsEnabled() and "|cff40ff40On|r" or "|cffff4040Off|r")
end

local close = CreateFrame("Button", nil, frame)
Raise(close, CONTROL_LEVEL)
close:SetSize(20, 20)
close:SetPoint("TOPRIGHT", -4, -4)
local closeText = close:CreateFontString(nil, "OVERLAY", "GameFontNormal")
closeText:SetPoint("CENTER")
closeText:SetText("X")
close:SetScript("OnClick", function() frame:Hide() end)
Tip(close, "close")
status:SetPoint("RIGHT", close, "LEFT", -4, 0)
UpdateTitle()

-- rowHeight (optional) centres the text vertically on a row of that height starting at y
local function AddLabel(text, x, y, font, rowHeight)
    local label = contentParent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlightSmall")
    if rowHeight then
        label:SetPoint("LEFT", contentParent, "TOPLEFT", x, y - rowHeight / 2)
    else
        label:SetPoint("TOPLEFT", x, y)
    end
    label:SetJustifyH("LEFT")
    label:SetText(text)
    return label
end

-- section heading: gold text with a thin rule under it
local function AddSection(text, y)
    local heading = AddLabel(text, MARGIN, y, "GameFontNormalSmall")
    local rule = contentParent:CreateTexture(nil, "ARTWORK")
    rule:SetPoint("TOPLEFT", contentParent, "TOPLEFT", MARGIN, y - 15)
    rule:SetSize(WIDTH - MARGIN * 2, 1)
    rule:SetColorTexture(GOLD[1], GOLD[2], GOLD[3], 0.6)
    return heading
end

local function AddButton(text, x, y, width, height, callback)
    local button = CreateFrame("Button", nil, contentParent)
    Raise(button, CONTROL_LEVEL)
    button:SetSize(width, height)
    button:SetPoint("TOPLEFT", x, y)
    local texture = button:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints()
    texture:SetColorTexture(0.16, 0.2, 0.25, 1)
    button:SetNormalTexture(texture)
    button.bg = texture
    local highlight = button:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetColorTexture(0.32, 0.38, 0.46, 0.65)
    button:SetHighlightTexture(highlight)
    local label = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("CENTER")
    label:SetText(text)
    button.text = label
    button:SetScript("OnClick", callback)
    return button
end

local mouseLookPanel = CreateFrame("Frame", nil, frame)
mouseLookPanel:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -56)
mouseLookPanel:SetSize(WIDTH, HEIGHT - 56)
local hudPanel = CreateFrame("Frame", nil, frame)
hudPanel:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -56)
hudPanel:SetSize(WIDTH, HEIGHT - 56)
hudPanel:Hide()

local tabPanels = { mouseLookPanel, hudPanel }
local tabButtons = {}
local function SelectTab(index)
    for i, panel in ipairs(tabPanels) do
        panel:SetShown(i == index)
        local button = tabButtons[i]
        if button then
            if i == index then
                button.bg:SetColorTexture(0.28, 0.22, 0.12, 1)
                button.text:SetTextColor(1, 0.82, 0.42)
            else
                button.bg:SetColorTexture(0.16, 0.2, 0.25, 1)
                button.text:SetTextColor(0.85, 0.88, 0.92)
            end
        end
    end
end

tabButtons[1] = AddButton("Mouse & Controls", MARGIN, -30, 146, 22, function() SelectTab(1) end)
tabButtons[2] = AddButton("HUD & Cursor", MARGIN + 150, -30, 146, 22, function() SelectTab(2) end)
SelectTab(1)
contentParent = mouseLookPanel

local refreshers = {}

-- onChange (optional) runs after the setting is written
local function AddCheckbox(key, text, y, onChange)
    local check = CreateFrame("CheckButton", nil, contentParent)
    Raise(check, CONTROL_LEVEL)
    check:SetSize(16, 16)
    check:SetPoint("TOPLEFT", MARGIN, y)
    local normal = check:CreateTexture(nil, "BACKGROUND")
    normal:SetAllPoints()
    normal:SetColorTexture(0.12, 0.13, 0.16, 1)
    check:SetNormalTexture(normal)
    local checked = check:CreateTexture(nil, "OVERLAY")
    checked:SetAllPoints()
    checked:SetColorTexture(0.25, 0.78, 0.38, 1)
    check:SetCheckedTexture(checked)
    AddLabel(text, MARGIN + 24, y, nil, 16)
    Tip(check, key)
    HoverArea(MARGIN + 24, y, WIDTH - MARGIN * 2 - 24, 16, key)
    check:SetScript("OnClick", function(self)
        mouse.ChangeSetting(key, self:GetChecked() and true or false)
        if onChange then onChange() end
    end)
    refreshers[#refreshers + 1] = function()
        check:SetChecked(mouse.GetSetting(key) == true)
    end
end

-- getter / setter default to the saved setting named by key
local function AddSlider(key, label, y, minimum, maximum, step, formatter, getter, setter)
    getter = getter or function() return mouse.GetSetting(key) end
    setter = setter or function(value) mouse.ChangeSetting(key, value) end
    AddLabel(label, MARGIN, y, nil, 14)
    local valueText = AddLabel("", WIDTH - MARGIN - 50, y, "GameFontHighlightSmall", 14)
    valueText:SetWidth(50)
    valueText:SetJustifyH("RIGHT")
    local slider = CreateFrame("Slider", nil, contentParent)
    Raise(slider, CONTROL_LEVEL)
    slider:SetPoint("TOPLEFT", 120, y)
    slider:SetSize(150, 14)
    slider:SetOrientation("HORIZONTAL")
    slider:SetMinMaxValues(minimum, maximum)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(true)
    slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    local track = slider:CreateTexture(nil, "BACKGROUND")
    track:SetPoint("CENTER")
    track:SetSize(150, 4)
    track:SetColorTexture(0.2, 0.22, 0.26, 1)
    local updating = false
    slider:SetScript("OnValueChanged", function(_, value)
        value = minimum + math.floor((value - minimum) / step + 0.5) * step
        if not updating then setter(value) end
        valueText:SetText(formatter(value))
    end)
    Tip(slider, key)
    HoverArea(MARGIN, y, 96, 14, key)
    refreshers[#refreshers + 1] = function()
        local value = getter()
        updating = true
        slider:SetValue(value)
        updating = false
        valueText:SetText(formatter(value))
    end
end

-- colour picker: uses the newer ColorPickerFrame API when present, otherwise the older one
local function OpenColorPicker(r, g, b, onChange)
    -- the picker must sit above this window, or it can open behind it
    ColorPickerFrame:SetFrameStrata("FULLSCREEN_DIALOG")
    ColorPickerFrame:SetFrameLevel(100)
    local function FromPrevious(prev)
        onChange(prev.r or prev[1], prev.g or prev[2], prev.b or prev[3])
    end
    if ColorPickerFrame.SetupColorPickerAndShow then
        ColorPickerFrame:SetupColorPickerAndShow({
            r = r, g = g, b = b,
            hasOpacity = false,
            swatchFunc = function()
                local nr, ng, nb = ColorPickerFrame:GetColorRGB()
                onChange(nr, ng, nb)
            end,
            cancelFunc = FromPrevious,
        })
    else
        ColorPickerFrame.hasOpacity = false
        ColorPickerFrame.previousValues = { r, g, b }
        ColorPickerFrame.func = function()
            local nr, ng, nb = ColorPickerFrame:GetColorRGB()
            onChange(nr, ng, nb)
        end
        ColorPickerFrame.cancelFunc = FromPrevious
        ColorPickerFrame:SetColorRGB(r, g, b)
        ColorPickerFrame:Show()
    end
end

-- a small swatch button showing the current colour; clicking opens the colour picker
local function AddColorSwatch(key, x, y)
    local button = CreateFrame("Button", nil, contentParent)
    Raise(button, CONTROL_LEVEL)
    button:SetSize(84, 20)
    button:SetPoint("TOPLEFT", x, y)
    local border = button:CreateTexture(nil, "BACKGROUND")
    border:SetAllPoints()
    border:SetColorTexture(0.05, 0.05, 0.07, 1)
    local fill = button:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("TOPLEFT", 2, -2)
    fill:SetPoint("BOTTOMRIGHT", -2, 2)
    local highlight = button:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetColorTexture(1, 1, 1, 0.15)
    button:SetHighlightTexture(highlight)
    Tip(button, key)
    local function Show()
        local r, g, b = mouse.GetColor(key)
        fill:SetColorTexture(r, g, b, 1)
    end
    button:SetScript("OnClick", function()
        local r, g, b = mouse.GetColor(key)
        OpenColorPicker(r, g, b, function(nr, ng, nb)
            mouse.ChangeSetting(key, { nr, ng, nb })
            Show()
        end)
    end)
    refreshers[#refreshers + 1] = Show
end

------------------------------------------------------------------------------------------------------------------
-- general options
------------------------------------------------------------------------------------------------------------------

AddSection("General", -10)
AddCheckbox("gtmoveEnabled", "Enable GTMouse", -32, UpdateTitle)
AddCheckbox("gtmoveMount", "Turn on when mounted", -54)
AddCheckbox("gtmoveDoubleRight", "Double right-click turns mouse-look on", -76)
AddCheckbox("gtmoveDoubleRightConfirm", "Confirm with Yes first", -98)
AddCheckbox("gtmoveAutoPauseUI", "Pause mouse-look while windows are open", -120)

AddSection("Mouse-look (sensitivity: all characters)", -144)
AddSlider("gtmoveSensitivity", "Sensitivity", -166, 1, 10, 0.5,
    function(value) return string.format("%.1f", value) end,
    function() return mouse.GetSensitivityLevel() end,
    function(value) mouse.SetSensitivityLevel(value, true) end)
AddSection("Notices", -190)
AddSlider("gtmoveNoteTop", "Notice position", -212, 40, 400, 10,
    function(value) return value .. " px" end)
AddSlider("gtmoveNoteSecs", "Notice time", -236, 1, 10, 1,
    function(value) return value .. " s" end)

------------------------------------------------------------------------------------------------------------------
-- key bindings and profiles
------------------------------------------------------------------------------------------------------------------

AddSection("Key bindings", -270)

------------------------------------------------------------------------------------------------------------------
-- HUD and cursor settings
------------------------------------------------------------------------------------------------------------------

contentParent = hudPanel
AddSection("HUD arrow", -10)
AddCheckbox("gtmoveFarmArrow", "Player arrow on HUD", -32)
AddColorSwatch("gtmoveArrowColor", 232, -30)
AddSlider("gtmoveArrowSize", "Arrow size", -56, 16, 128, 4,
    function(value) return value .. " px" end)
AddSlider("gtmoveArrowOpacity", "Arrow opacity", -80, 10, 100, 5,
    function(value) return value .. "%" end)
AddCheckbox("gtmoveArrowHideStationary", "Fade while stationary", -104)
AddSlider("gtmoveArrowStationaryDelay", "Fade delay", -126, 0, 10, 0.5,
    function(value) return value .. " s" end)
AddCheckbox("gtmoveTargetArrow", "Arrow points to the nearest ready node", -148)
------------------------------------------------------------------------------------------------------------------
-- cursor aids (WoW cannot move the real cursor)
------------------------------------------------------------------------------------------------------------------

AddSection("Cursor", -184)
AddCheckbox("gtmoveCursorTrail", "Cursor trail after looking", -206)
AddColorSwatch("gtmoveTrailColor", 232, -204)
AddSlider("gtmoveTrailOpacity", "Trail opacity", -230, 10, 100, 5,
    function(value) return value .. "%" end)
AddCheckbox("gtmoveCursorSpot", "Show cursor spot while looking", -254)
AddLabel("Spot colour", MARGIN, -278, nil, 20)
HoverArea(MARGIN, -280, 96, 16, "gtmoveSpotColor")
AddColorSwatch("gtmoveSpotColor", 112, -278)
AddSlider("gtmoveSpotOpacity", "Spot opacity", -304, 10, 100, 5,
    function(value) return value .. "%" end)
AddCheckbox("gtmoveCharMarker", "Character marker without a HUD", -328)

AddSection("Idle", -354)
AddSlider("gtmoveIdleMinutes", "Turn off after", -376, 0, 30, 1,
    function(value) return value == 0 and "Off" or (value .. " min") end)

-- size dropdown on the same line as the spot checkbox: a button that opens a short list
do
    local SIZE_NAMES = { "Tiny", "Small", "Medium", "Large" }
    local function Current()
        return math.max(1, math.min(4, tonumber(mouse.GetSetting("gtmoveCursorSpotSize")) or 3))
    end
    local drop = AddButton("", 232, -252, 84, 20, nil)
    drop.text:SetFontObject("GameFontHighlightSmall")
    Tip(drop, "gtmoveCursorSpotSize")
    -- the list is a top-level frame anchored under the button, so the controls below it cannot cover it
    local list = CreateFrame("Frame", nil, UIParent)
    list:SetFrameStrata("FULLSCREEN_DIALOG")
    list:SetFrameLevel(100)
    list:SetPoint("TOPLEFT", drop, "BOTTOMLEFT", 0, -1)
    list:SetSize(84, 4 * 20 + 2)
    list:EnableMouse(true)
    list:Hide()
    local listBg = list:CreateTexture(nil, "BACKGROUND")
    listBg:SetAllPoints()
    listBg:SetColorTexture(0.08, 0.09, 0.12, 1)
    local function Show()
        drop.text:SetText(SIZE_NAMES[Current()] .. "  v")
    end
    for i, name in ipairs(SIZE_NAMES) do
        local row = CreateFrame("Button", nil, list)
        row:SetSize(82, 20)
        row:SetPoint("TOPLEFT", 1, -1 - (i - 1) * 20)
        local hl = row:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        hl:SetColorTexture(0.32, 0.38, 0.46, 0.65)
        row:SetHighlightTexture(hl)
        local fs = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        fs:SetPoint("LEFT", 8, 0)
        fs:SetText(name)
        row:SetScript("OnClick", function()
            mouse.ChangeSetting("gtmoveCursorSpotSize", i)
            list:Hide()
            Show()
        end)
    end
    drop:SetScript("OnClick", function() list:SetShown(not list:IsShown()) end)
    hudPanel:HookScript("OnHide", function() list:Hide() end)
    frame:HookScript("OnHide", function() list:Hide() end)
    refreshers[#refreshers + 1] = Show
end

contentParent = mouseLookPanel

local ACTIONS = {
    { "GTMOUSE_TOGGLE", "Toggle" },
    { "GTMOUSE_SENSITIVITY_UP", "Sensitivity up" },
    { "GTMOUSE_SENSITIVITY_DOWN", "Sensitivity down" },
    { "GTMOUSE_CYCLE_PRESET", "Cycle preset" },
}

local MODIFIER_KEYS = {
    LSHIFT = true, RSHIFT = true, LCTRL = true, RCTRL = true,
    LALT = true, RALT = true, LMETA = true, RMETA = true,
}

local bindButtons = {}
local capturing                                 -- the binding button waiting for a key press

local function KeyText(action)
    local key = GetBindingKey(action)
    if not key then return "|cff808080not bound|r" end
    local ok, text = pcall(GetBindingText, key, "KEY_")
    return (ok and text) or key
end

local function RefreshBindings()
    for _, entry in ipairs(bindButtons) do
        if capturing ~= entry.button then entry.button.text:SetText(KeyText(entry.action)) end
    end
end

local function SaveAllBindings()
    local set = GetCurrentBindingSet and GetCurrentBindingSet() or 1
    SaveBindings(set)
end

local function StopCapture()
    capturing = nil
    frame:EnableKeyboard(false)
    frame:SetScript("OnKeyDown", nil)
    RefreshBindings()
end

local function ClearAction(action)
    local keys = { GetBindingKey(action) }
    for _, key in ipairs(keys) do SetBinding(key) end
end

local function ApplyKey(action, key)
    local old = GetBindingAction(key)
    ClearAction(action)
    if old and old ~= "" and old ~= action then
        local label = _G["BINDING_NAME_" .. old] or old
        print("|cff80ff80GTMouse:|r", key, "was bound to", label, "- replaced.")
    end
    SetBinding(key, action)
    SaveAllBindings()
end

local function OnCaptureKey(self, key)
    if not capturing then return end
    if MODIFIER_KEYS[key] then return end          -- wait for the real key
    local action = capturing.action
    if key == "ESCAPE" then
        StopCapture()
        return
    end
    if InCombatLockdown() then
        print("|cffff4040GTMouse:|r", "Key bindings cannot be changed in combat.")
        StopCapture()
        return
    end
    local combo = key
    if IsShiftKeyDown() then combo = "SHIFT-" .. combo end
    if IsControlKeyDown() then combo = "CTRL-" .. combo end
    if IsAltKeyDown() then combo = "ALT-" .. combo end
    StopCapture()
    ApplyKey(action, combo)
    RefreshBindings()
end

local function StartCapture(button)
    if InCombatLockdown() then
        print("|cffff4040GTMouse:|r", "Key bindings cannot be changed in combat.")
        return
    end
    if capturing then StopCapture() end
    capturing = button
    button.text:SetText("|cffffff00Press a key...|r")
    frame:EnableKeyboard(true)
    if frame.SetPropagateKeyboardInput then frame:SetPropagateKeyboardInput(false) end
    frame:SetScript("OnKeyDown", OnCaptureKey)
end

for _, info in ipairs(ACTIONS) do
    local action, name = info[1], info[2]
    local y = -294 - (#bindButtons * 24)
    AddLabel(name .. " key", MARGIN, y, nil, 22)
    local button = AddButton("", WIDTH - MARGIN - 160, y, 160, 22, nil)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetScript("OnClick", function(self, mouseButton)
        if mouseButton == "RightButton" then
            if capturing then StopCapture() end
            if InCombatLockdown() then
                print("|cffff4040GTMouse:|r", "Key bindings cannot be changed in combat.")
                return
            end
            ClearAction(action)
            SaveAllBindings()
            RefreshBindings()
        else
            StartCapture(self)
        end
    end)
    Tip(button, "keybind")
    HoverArea(MARGIN, y, 96, 22, "keybind")
    button.action = action                      -- OnCaptureKey reads the action from the button being captured
    bindButtons[#bindButtons + 1] = { action = action, button = button }
end

AddLabel("Click, then press a key. Right-click clears.", MARGIN, -390, "GameFontDisableSmall")
AddLabel("Save profiles with /gtm preset save gathering|travel|combat.", MARGIN, -408, "GameFontDisableSmall")

------------------------------------------------------------------------------------------------------------------

local function Refresh()
    for _, refresh in ipairs(refreshers) do refresh() end
    UpdateTitle()
    RefreshBindings()
end

frame:SetScript("OnShow", Refresh)
frame:SetScript("OnHide", function()
    if capturing then StopCapture() end
end)
local elapsed = 0
frame:SetScript("OnUpdate", function(_, delta)
    elapsed = elapsed + delta
    if elapsed < 0.4 then return end
    elapsed = 0
    UpdateTitle()
    RefreshBindings()
end)

function mouse.OpenOptions()
    Refresh()
    frame:Show()
end

mouse.RefreshOptions = Refresh

function mouse.ToggleOptions()
    if frame:IsShown() then frame:Hide() else mouse.OpenOptions() end
end


-- GTMouse.lua : mouse-look toggle, quick controls, and a customizable player arrow on FarmHud.
-- The shared API lives in the global GTMouse table. GTMouseSettings.lua and GTMouseOptions.lua build their menus on it.

local PREFIX_OK, PREFIX_ERR = "|cff80ff80GTMouse:|r", "|cffff4040GTMouse:|r"

-- Defaults for every saved setting. Both menus read their defaults from here.
local DEFAULTS = {
    gtmoveEnabled        = false,   -- master switch; off by default, then remembered across login / reload
    gtmoveDoubleRight    = false,   -- double right-click starts mouse-look
    gtmoveDoubleRightConfirm = true, -- double right-click asks for Yes first; off = starts mouse-look straight away
    gtmoveMount          = false,   -- mouse-look follows mounting and dismounting
    gtmoveFarmArrow      = true,    -- red arrow on the HUD (FarmHud or GatherTimes) while mouse-look is on
    gtmoveArrowSize      = 40,      -- 16-128 px
    gtmoveArrowColor     = { 1, 0.1, 0.1 },
    gtmoveArrowOpacity   = 75,      -- percent
    gtmoveArrowHideStationary = false,
    gtmoveArrowStationaryDelay = 2, -- seconds before fading the arrow while stationary
    gtmoveTargetArrow    = false,   -- the arrow points to the nearest READY node of GatherTimes instead of your facing
    gtmoveIdleMinutes    = 0,       -- mouse-look ends after this many idle minutes (0 = off)
    gtmoveAutoPauseUI    = true,    -- pause mouse-look over game panels and resume when they close
    gtmoveNoteTop        = 160,     -- 40-400 px from the top of the screen
    gtmoveNoteSecs       = 3,       -- 1-10 s
    gtmoveCursorTrail    = true,    -- ring that follows the cursor after mouse-look ends
    gtmoveCursorSpot     = true,    -- ring marking where the cursor was when mouse-look started
    gtmoveCursorSpotSize = 3,       -- 1 tiny, 2 small, 3 medium, 4 large
    gtmoveCharMarker     = true,    -- ring at the centre of the screen (the character) while looking and no HUD is shown
    gtmoveTrailColor     = { 1, 1, 1 },   -- r, g, b (0-1)
    gtmoveSpotColor      = { 1, 1, 1 },
    gtmoveTrailOpacity   = 100,     -- percent
    gtmoveSpotOpacity    = 100,
}

local PRESET_ORDER = { "gathering", "travel", "combat" }
local PRESET_DEFAULTS = {
    gathering = {
        sensitivity = 4.5, gtmoveFarmArrow = true, gtmoveArrowSize = 40,
        gtmoveArrowColor = { 0.2, 0.9, 0.25 }, gtmoveArrowOpacity = 90,
        gtmoveArrowHideStationary = false, gtmoveArrowStationaryDelay = 2,
    },
    travel = {
        sensitivity = 6, gtmoveFarmArrow = true, gtmoveArrowSize = 48,
        gtmoveArrowColor = { 0.2, 0.65, 1 }, gtmoveArrowOpacity = 80,
        gtmoveArrowHideStationary = false, gtmoveArrowStationaryDelay = 2,
    },
    combat = {
        sensitivity = 8, gtmoveFarmArrow = true, gtmoveArrowSize = 40,
        gtmoveArrowColor = { 1, 0.15, 0.1 }, gtmoveArrowOpacity = 100,
        gtmoveArrowHideStationary = true, gtmoveArrowStationaryDelay = 1,
    },
}

-- Sensitivity: level 1-10 maps to cameraYawMoveSpeed 90-270, 20 units per level.
local YAW_MIN, YAW_MAX, YAW_DEFAULT = 90, 270, 180
local DEFAULT_LEVEL = 5.5

local function LevelToYaw(level) return YAW_MIN + (level - 1) * 20 end
local function YawToLevel(yaw) return 1 + (yaw - YAW_MIN) / 20 end
local function RoundHalf(x) return math.floor(x * 2 + 0.5) / 2 end

if type(GTMouseDB) ~= "table" then GTMouseDB = {} end

local function GetSetting(key, default)
    if type(GTMouseDB) == "table" and GTMouseDB[key] ~= nil then return GTMouseDB[key] end
    if default ~= nil then return default end
    return DEFAULTS[key]
end

local function SetSetting(key, value)
    if type(GTMouseDB) ~= "table" then GTMouseDB = {} end
    GTMouseDB[key] = value
end

local NUMBER_RANGES = {
    gtmoveArrowSize = { 16, 128, 4 },
    gtmoveArrowOpacity = { 10, 100, 5 },
    gtmoveArrowStationaryDelay = { 0, 10, 0.5 },
    gtmoveNoteTop = { 40, 400, 10 },
    gtmoveNoteSecs = { 1, 10, 1 },
    gtmoveCursorSpotSize = { 1, 4, 1 },
    gtmoveTrailOpacity = { 10, 100, 5 },
    gtmoveSpotOpacity = { 10, 100, 5 },
}

local function FiniteNumber(value)
    local number = tonumber(value)
    if not number or number ~= number or number == math.huge or number == -math.huge then return nil end
    return number
end

local function NormalizeSavedSettings()
    for key, default in pairs(DEFAULTS) do
        local value = GTMouseDB[key]
        if type(default) == "boolean" then
            if type(value) ~= "boolean" then GTMouseDB[key] = default end
        elseif type(default) == "number" then
            local number = FiniteNumber(value) or default
            local range = NUMBER_RANGES[key]
            if range then
                number = math.max(range[1], math.min(range[2], number))
                number = range[1] + math.floor((number - range[1]) / range[3] + 0.5) * range[3]
            end
            GTMouseDB[key] = number
        elseif type(default) == "table" then
            local color = {}
            for i = 1, 3 do
                local channel = type(value) == "table" and FiniteNumber(value[i]) or nil
                color[i] = channel and math.max(0, math.min(1, channel)) or default[i]
            end
            GTMouseDB[key] = color
        end
    end
end

-- Replace the old left-click setting with the right-click setting for existing users.
if GTMouseDB.gtmoveDoubleRight == nil and GTMouseDB.gtmoveDoubleLeft ~= nil then
    GTMouseDB.gtmoveDoubleRight = GTMouseDB.gtmoveDoubleLeft
end
GTMouseDB.gtmoveDoubleLeft = nil

NormalizeSavedSettings()

-- colour settings come back as r, g, b (0-1); opacity settings as a fraction (0-1)
local function GetColor(key)
    local c = GetSetting(key)
    if type(c) ~= "table" then c = DEFAULTS[key] end
    return c[1] or 1, c[2] or 1, c[3] or 1
end

local function GetOpacity(key)
    local v = tonumber(GetSetting(key)) or 100
    return math.max(0, math.min(100, v)) / 100
end

-- Saved variables are loaded by the time ADDON_LOADED fires for this addon. The master switch is NOT reset here:
-- it keeps its saved value across login / reload (default off). Settings from removed options are cleared.
local SyncDoubleRightWatch
local resetFrame = CreateFrame("Frame")
resetFrame:RegisterEvent("ADDON_LOADED")
resetFrame:SetScript("OnEvent", function(self, _, addonName)
    if addonName ~= "GTMouse" then return end
    self:UnregisterEvent("ADDON_LOADED")
    if type(GTMouseDB) ~= "table" then GTMouseDB = {} end
    NormalizeSavedSettings()
    GTMouseDB.gtmoveWasOn, GTMouseDB.gtmoveRemember = nil, nil
    GTMouseDB.gtmoveCursor, GTMouseDB.gtmoveCursorSize = nil, nil
    GTMouseDB.gtmoveRightReenable = nil
    GTMouseDB.gtmoveTurnAD = nil
    GTMouseDB.gtmoveStatusIndicator = nil
    SyncDoubleRightWatch()
end)

-- master switch: when off, GTMouse does nothing (key binding, slash commands, mount auto-on, arrow)
local function IsEnabled()
    return GetSetting("gtmoveEnabled") == true
end

-- Explains why nothing happened when the master switch is off. Returns true when GTMouse is enabled.
local function RequireEnabled()
    if IsEnabled() then return true end
    print(PREFIX_ERR, "GTMouse is turned off. Turn it on in /gtm first.")
    return false
end

BINDING_HEADER_GTMOUSE = "GTMouse"
BINDING_NAME_GTMOUSE_TOGGLE = "Toggle mouse-look"
BINDING_NAME_GTMOUSE_SENSITIVITY_UP = "Increase mouse-look sensitivity"
BINDING_NAME_GTMOUSE_SENSITIVITY_DOWN = "Decrease mouse-look sensitivity"
BINDING_NAME_GTMOUSE_CYCLE_PRESET = "Cycle GTMouse preset"

local function IsMouseLooking()
    return IsMouselooking and IsMouselooking() and true or false
end

-- Declared here so the monitor and the settings code can call it before its body is defined below.
local UpdateArrow

------------------------------------------------------------------------------------------------------------------
-- sensitivity (stored as the game's camera CVars, so it applies to every character and stays after GTMouse is off)
------------------------------------------------------------------------------------------------------------------

local function GetYawSpeed()
    return FiniteNumber(GetCVar("cameraYawMoveSpeed")) or YAW_DEFAULT
end

local function SetYawSpeed(yaw)
    yaw = math.max(YAW_MIN, math.min(YAW_MAX, FiniteNumber(yaw) or YAW_DEFAULT))
    SetCVar("cameraYawMoveSpeed", yaw)
    SetCVar("cameraPitchMoveSpeed", yaw / 2)
end

local function SetSensitivityLevel(level, quiet)
    level = FiniteNumber(level)
    if not level or level < 1 or level > 10 then
        print(PREFIX_ERR, "Sensitivity must be a number from 1 to 10.")
        return false
    end
    level = RoundHalf(level)
    SetYawSpeed(LevelToYaw(level))
    if not quiet then print(PREFIX_OK, string.format("Mouse-look sensitivity set to %.1f/10.", level)) end
    return true
end

local function GetSensitivityLevel()
    return math.max(1, math.min(10, RoundHalf(YawToLevel(GetYawSpeed()))))
end

------------------------------------------------------------------------------------------------------------------
-- mouse-look state
------------------------------------------------------------------------------------------------------------------

-- True only while GTMouse itself has mouse-look on. The game's IsMouselooking() also reports true while the
-- player's own turn keys steer, so this tracks GTMouse's state.
local ownLook = false
local mountStarted = false

-- WoW cannot move the mouse cursor, so there are two aids:
--   cursor trail : when mouse-look ends, a pulsing ring follows the cursor for about 1.5 s
--   cursor spot  : while mouse-look is on, a ring marks where the cursor was when it started
local trail, trailLeft
local TRAIL_SECS = 1.5
local function ShowTrail()
    if GetSetting("gtmoveCursorTrail") ~= true then return end
    if not trail then
        trail = CreateFrame("Frame", nil, UIParent)
        trail:SetFrameStrata("TOOLTIP")
        trail:SetSize(64, 64)
        trail:EnableMouse(false)
        trail.tex = trail:CreateTexture(nil, "OVERLAY")
        trail.tex:SetAllPoints()
        trail.tex:SetTexture("Interface\\Cooldown\\ping4")
        trail.tex:SetBlendMode("ADD")
        trail:SetScript("OnUpdate", function(self, elapsed)
            trailLeft = trailLeft - elapsed
            if trailLeft <= 0 then self:Hide() return end
            local x, y = GetCursorPosition()
            local scale = UIParent:GetEffectiveScale()
            self:ClearAllPoints()
            self:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / scale, y / scale)
            local p = trailLeft / TRAIL_SECS                      -- 1 -> 0
            local size = 28 + 60 * (0.5 + 0.5 * math.sin(p * 18)) * p
            self:SetSize(size, size)
            self:SetAlpha(math.min(1, p * 1.5) * GetOpacity("gtmoveTrailOpacity"))
        end)
    end
    local r, g, b = GetColor("gtmoveTrailColor")
    trail.tex:SetVertexColor(r, g, b, 1)
    trailLeft = TRAIL_SECS
    trail:Show()
end

-- cursor spot: a white circle with a thin white crosshair inside, centred on where the cursor was
local SPOT_SIZES = { 28, 40, 56, 72 }     -- tiny, small, medium, large (gtmoveCursorSpotSize 1-4)
local SPOT_THICK, SPOT_GAP = 2, 5          -- crosshair line thickness and the open gap around the centre
local spot, spotRing, spotArms

-- arms run outward from the centre and stop short of the ring
local function LayoutSpot(size)
    local arm = size / 2 - SPOT_GAP - 3
    spotArms.left:SetSize(arm, SPOT_THICK)
    spotArms.left:SetPoint("RIGHT", spot, "CENTER", -SPOT_GAP, 0)
    spotArms.right:SetSize(arm, SPOT_THICK)
    spotArms.right:SetPoint("LEFT", spot, "CENTER", SPOT_GAP, 0)
    spotArms.top:SetSize(SPOT_THICK, arm)
    spotArms.top:SetPoint("BOTTOM", spot, "CENTER", 0, SPOT_GAP)
    spotArms.bottom:SetSize(SPOT_THICK, arm)
    spotArms.bottom:SetPoint("TOP", spot, "CENTER", 0, -SPOT_GAP)
end

local function BuildSpot()
    spot = CreateFrame("Frame", nil, UIParent)
    spot:SetFrameStrata("TOOLTIP")
    spot:EnableMouse(false)
    spotRing = spot:CreateTexture(nil, "ARTWORK")
    spotRing:SetTexture("Interface\\Cooldown\\ping4")
    spotRing:SetAllPoints()
    spotRing:SetVertexColor(1, 1, 1, 1)
    spotRing:SetBlendMode("ADD")          -- additive: the texture's dark pixels become transparent
    spotArms = {}
    for _, name in ipairs({ "left", "right", "top", "bottom" }) do
        local t = spot:CreateTexture(nil, "OVERLAY")
        t:SetColorTexture(1, 1, 1, 1)
        spotArms[name] = t
    end
end

local function HideSpot()
    if spot then spot:Hide() end
end

local function ShowSpot(x, y)
    if GetSetting("gtmoveCursorSpot") ~= true then return end
    if not spot then BuildSpot() end
    local scale = UIParent:GetEffectiveScale()
    local size = SPOT_SIZES[tonumber(GetSetting("gtmoveCursorSpotSize")) or 3] or SPOT_SIZES[3]
    spot:SetSize(size, size)
    LayoutSpot(size)
    local r, g, b = GetColor("gtmoveSpotColor")
    spotRing:SetVertexColor(r, g, b, 1)
    for _, arm in pairs(spotArms) do arm:SetColorTexture(r, g, b, 1) end
    spot:SetAlpha(GetOpacity("gtmoveSpotOpacity"))
    spot:ClearAllPoints()
    spot:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / scale, y / scale)
    spot:Show()
end

-- character marker: with no HUD (FarmHud or the GatherTimes HUD) the same pulsing ring as the cursor trail is shown at
-- the centre of the screen, where the character is, for as long as mouse-look is on. It uses the cursor trail's
-- colour and opacity settings.
local charMark
local CHAR_MARK_SIZE = 28
local function ShowCharMark()
    if not charMark then
        charMark = CreateFrame("Frame", nil, UIParent)
        charMark:SetFrameStrata("HIGH")
        charMark:SetFrameLevel(5)
        charMark:EnableMouse(false)
        charMark:SetSize(CHAR_MARK_SIZE, CHAR_MARK_SIZE)
        charMark:SetPoint("CENTER", UIParent, "CENTER")
        charMark.tex = charMark:CreateTexture(nil, "OVERLAY")
        charMark.tex:SetAllPoints()
        charMark.tex:SetTexture("Interface\\Cooldown\\ping4")
        charMark.tex:SetBlendMode("ADD")
        charMark:SetScript("OnUpdate", function(self)
            -- the trail's pulse, looping: p goes 0 -> 1 -> 0 smoothly
            local p = 0.5 + 0.5 * math.sin(GetTime() * 4)
            local size = CHAR_MARK_SIZE + 60 * (0.5 + 0.5 * math.sin(p * 18)) * p
            self:SetSize(size, size)
            self:SetAlpha((0.2 + 0.8 * p) * GetOpacity("gtmoveTrailOpacity"))
        end)
    end
    local r, g, b = GetColor("gtmoveTrailColor")
    charMark.tex:SetVertexColor(r, g, b, 1)
    charMark:Show()
end

local function HideCharMark()
    if charMark then charMark:Hide() end
end

local SetMouseLooking                   -- defined below
local resumeAfterUI = false

-- Runs only while GTMouse's mouse-look is on. Notices when the game ends it, and keeps the red arrow in step.
local monitor = CreateFrame("Frame")
monitor:Hide()
local monitorElapsed = 0
monitor:SetScript("OnUpdate", function(self, elapsed)
    monitorElapsed = monitorElapsed + elapsed
    if monitorElapsed < 0.1 then return end
    monitorElapsed = 0
    if not IsMouseLooking() then
        if ownLook then
            ShowTrail()
        end
        ownLook = false
        HideSpot()
        self:Hide()
    end
    UpdateArrow()
end)

-- on-screen notice: a small dark panel near the top of the screen, sized to its text, that fades out
local noteFrame, noteLabel
local noteToken = 0
local function Note(text)
    if not noteFrame then
        noteFrame = CreateFrame("Frame", nil, UIParent)
        noteFrame:SetFrameStrata("FULLSCREEN_DIALOG")
        local bg = noteFrame:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0.045, 0.05, 0.065, 0.85)
        noteLabel = noteFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        noteLabel:SetPoint("CENTER")
        noteFrame:Hide()
    end
    noteToken = noteToken + 1
    local token = noteToken
    UIFrameFadeRemoveFrame(noteFrame)               -- cancel a fade-out still running from an earlier notice
    noteLabel:SetText(text)
    noteFrame:SetSize(noteLabel:GetStringWidth() + 28, 28)
    noteFrame:ClearAllPoints()
    noteFrame:SetPoint("TOP", UIParent, "TOP", 0, -GetSetting("gtmoveNoteTop"))
    noteFrame:SetAlpha(1)
    noteFrame:Show()
    C_Timer.After(GetSetting("gtmoveNoteSecs"), function()
        if token ~= noteToken then return end        -- a newer notice takes over
        UIFrameFade(noteFrame, {
            mode = "OUT", timeToFade = 0.5, startAlpha = 1, endAlpha = 0,
            finishedFunc = function() noteFrame:Hide() end,
        })
    end)
end

-- quiet = true suppresses the notice (used for automatic mounting and for UI-driven stops)
function SetMouseLooking(enabled, quiet)
    if enabled then
        if not IsEnabled() then return false end
        if ownLook and IsMouseLooking() then
            if not quiet then Note("Mouse-look |cff40ff40ON|r") end
            return true
        end
        if IsMouseLooking() or not MouselookStart then return false end
        local x, y = GetCursorPosition()
        MouselookStart()
        if not IsMouseLooking() then return false end
        ShowSpot(x, y)
        ownLook = true
        monitor:Show()
        UpdateArrow()
        if not quiet then Note("Mouse-look |cff40ff40ON|r") end
        return true
    else
        local wasOn = ownLook
        if wasOn and IsMouseLooking() and MouselookStop then MouselookStop() end
        ownLook = false
        monitor:Hide()
        HideSpot()
        UpdateArrow()
        if wasOn then ShowTrail() end
        if not quiet then Note("Mouse-look |cffff4040OFF|r") end
        return wasOn
    end
end

local function ToggleMouseLooking()
    if not RequireEnabled() then return end
    resumeAfterUI = false
    mountStarted = false
    SetMouseLooking(not ownLook)
end

-- Confirmation: after a double right-click, a small rounded Yes button appears above the character's head (the
-- centre of the screen). The button is the panel: drag it to move it, and the position is saved. Its background is
-- fully transparent; only the gold border and its halo pulse. Yes starts mouse-look. A left click outside the button, opening the
-- game menu, or no answer within CONFIRM_SECS cancels it.
local CONFIRM_OFFSET_Y = 90
local CONFIRM_SECS = 6
local CONFIRM_BTN_H = 16           -- button height in pixels
local CONFIRM_BTN_MIN_W = 40       -- button width is at least this
local CONFIRM_PAD = 2              -- width of the gold border around the button
local CORNER = 8                   -- corner radius in pixels
local GOLD_R, GOLD_G, GOLD_B = 0.72, 0.58, 0.2
local confirmFrame
local confirmToken = 0
local HideConfirm

local confirmWatch = CreateFrame("Frame")
confirmWatch:Hide()
local watchLeft = false
confirmWatch:SetScript("OnUpdate", function()
    local left = IsMouseButtonDown("LeftButton") and true or false
    local pressed = left and not watchLeft
    watchLeft = left
    if pressed and confirmFrame and confirmFrame:IsShown() and not MouseIsOver(confirmFrame) then
        HideConfirm()
    end
end)

HideConfirm = function()
    confirmToken = confirmToken + 1
    confirmWatch:Hide()
    if confirmFrame then confirmFrame:Hide() end
end

local function PlaceConfirm()
    local x = FiniteNumber(GTMouseDB.gtmoveConfirmX) or 0
    local y = FiniteNumber(GTMouseDB.gtmoveConfirmY) or CONFIRM_OFFSET_Y
    confirmFrame:ClearAllPoints()
    confirmFrame:SetPoint("CENTER", UIParent, "CENTER", x, y)
end

-- Rounded outlines. ROUND_TEX is a 24 px white rounded-corner ring, 2 px thick with an empty centre, so only its edge
-- shows and the background stays transparent. It is drawn as nine
-- pieces, so the corners keep their shape at any size. Layout(pad) moves the outer edge pad px outside the frame
-- (negative = inside); Tint sets colour and opacity.
local ROUND_TEX = "Interface\\AddOns\\GTMouse\\Ring.tga"
local ROUND_SIZE = 24

local function RoundedBox(frame, layer)
    local c = CORNER
    local k = CORNER / ROUND_SIZE
    local box = { pieces = {} }

    local function Piece(left, right, top, bottom)
        local tex = frame:CreateTexture(nil, layer)
        tex:SetTexture(ROUND_TEX)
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

local function BuildConfirm()
    confirmFrame = CreateFrame("Frame", "GTMouseConfirmFrame", UIParent)
    confirmFrame:SetFrameStrata("FULLSCREEN_DIALOG")
    confirmFrame:SetMovable(true)
    confirmFrame:SetClampedToScreen(true)
    confirmFrame:EnableMouse(true)
    confirmFrame:RegisterForDrag("LeftButton")
    confirmFrame:Hide()

    -- the Yes button: its label sets the width
    local button = CreateFrame("Button", nil, confirmFrame)
    local label = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("CENTER")
    label:SetText("Yes")
    label:SetTextColor(1, 1, 1)
    local buttonWidth = math.max(CONFIRM_BTN_MIN_W, label:GetStringWidth() + 14)
    button:SetSize(buttonWidth, CONFIRM_BTN_H)
    button:SetPoint("CENTER", confirmFrame, "CENTER")
    confirmFrame:SetSize(buttonWidth + 2 * CONFIRM_PAD, CONFIRM_BTN_H + 2 * CONFIRM_PAD)

    -- pulse 1 (gold): the halo sweeping outward, and the border around the button
    local halo = RoundedBox(confirmFrame, "BACKGROUND")
    local border = RoundedBox(confirmFrame, "BORDER")

    -- moving: drag the button or its border; the position is saved as an offset from the centre of the screen
    local moved = false
    local function StartDrag()
        moved = true
        confirmFrame:StartMoving()
    end
    local function StopDrag()
        confirmFrame:StopMovingOrSizing()
        local cx, cy = confirmFrame:GetCenter()
        local ux, uy = UIParent:GetCenter()
        if cx and ux then
            GTMouseDB.gtmoveConfirmX = math.floor(cx - ux + 0.5)
            GTMouseDB.gtmoveConfirmY = math.floor(cy - uy + 0.5)
        end
        PlaceConfirm()
    end
    confirmFrame:SetScript("OnDragStart", StartDrag)
    confirmFrame:SetScript("OnDragStop", StopDrag)
    button:RegisterForDrag("LeftButton")
    button:SetScript("OnDragStart", StartDrag)
    button:SetScript("OnDragStop", StopDrag)
    button:SetScript("OnMouseDown", function() moved = false end)
    button:SetScript("OnClick", function()
        if moved then moved = false; return end          -- the release at the end of a drag is not a click
        HideConfirm()
        if IsEnabled() and not ownLook then
            mountStarted = false
            SetMouseLooking(true)
        end
    end)

    confirmFrame:SetScript("OnUpdate", function()
        local now = GetTime()
        local sweep = (now * 1.25) % 1                    -- halo travels outward, once every 0.8 s
        halo:Layout(1 + 4 * sweep)
        halo:Tint(GOLD_R, GOLD_G, GOLD_B, 0.85 * (1 - sweep))
        local beat = 0.5 + 0.5 * math.sin(now * 3)        -- steady beat for the border
        border:Tint(GOLD_R, GOLD_G, GOLD_B, 0.5 + 0.5 * beat)
    end)
end

local function ShowConfirm()
    if not confirmFrame then BuildConfirm() end
    PlaceConfirm()
    watchLeft = IsMouseButtonDown("LeftButton") and true or false
    confirmFrame:Show()
    confirmWatch:Show()
    confirmToken = confirmToken + 1
    local token = confirmToken
    C_Timer.After(CONFIRM_SECS, function()
        if token == confirmToken then HideConfirm() end
    end)
end

-- Double right-click starts GTMouse mouse-look. Start on release so the game's temporary
-- right-button mouse-look has ended before GTMouse requests persistent mouse-look.
local doubleRightWatch = CreateFrame("Frame")
doubleRightWatch:Hide()
local firstRightRelease = 0
local rightWasDown = false
local DOUBLE_RIGHT_INTERVAL = 0.40

-- checked about 30 times a second, not every frame: still well inside the 0.4 s double-click window
local rightElapsed = 0
doubleRightWatch:SetScript("OnUpdate", function(_, delta)
    rightElapsed = rightElapsed + delta
    if rightElapsed < 0.03 then return end
    rightElapsed = 0
    local down = IsMouseButtonDown("RightButton") and true or false
    if down then
        rightWasDown = true
    elseif rightWasDown then
        rightWasDown = false
        local now = GetTime()
        if firstRightRelease ~= 0 and now - firstRightRelease <= DOUBLE_RIGHT_INTERVAL then
            firstRightRelease = 0
            if IsEnabled() and not ownLook then
                if GetSetting("gtmoveDoubleRightConfirm") == true then
                    ShowConfirm()
                else
                    mountStarted = false
                    SetMouseLooking(true)
                end
            end
        else
            firstRightRelease = now
        end
    end
end)

SyncDoubleRightWatch = function()
    if IsEnabled() and GetSetting("gtmoveDoubleRight") == true then
        firstRightRelease = 0
        rightWasDown = IsMouseButtonDown("RightButton") and true or false
        doubleRightWatch:Show()
    else
        doubleRightWatch:Hide()
        firstRightRelease = 0
        rightWasDown = false
    end
end

-- Chat input always stops mouse-look. Other panels pause it and resume only if GTMouse had started it.
local function StopMouseLookForUI()
    HideConfirm()
    resumeAfterUI = false
    if IsEnabled() and ownLook and IsMouseLooking() then SetMouseLooking(false, true) end
end

local watchedUIFrames = {}
local UI_PAUSE_FRAME_NAMES = {
    "WorldMapFrame", "GameMenuFrame", "CharacterFrame", "SpellBookFrame", "QuestFrame",
    "MerchantFrame", "FriendsFrame", "BankFrame", "MailFrame", "AuctionHouseFrame",
    "SettingsPanel", "VideoOptionsFrame", "InterfaceOptionsFrame", "CollectionsJournal",
    "EncounterJournal", "ProfessionsFrame", "GossipFrame", "PlayerChoiceFrame",
    "LootFrame", "TradeFrame",
}

local function AnyBlockingUIShown()
    for frame in pairs(watchedUIFrames) do
        if frame.IsShown and frame:IsShown() then return true end
    end
    return false
end

local function PauseForUI()
    if GetSetting("gtmoveAutoPauseUI") ~= true then return end
    HideConfirm()
    if ownLook and IsMouseLooking() then
        resumeAfterUI = true
        SetMouseLooking(false, true)
    end
end

local function ResumeAfterUI()
    if not resumeAfterUI then return end
    if GetSetting("gtmoveAutoPauseUI") ~= true or not IsEnabled() then
        resumeAfterUI = false
        return
    end
    if AnyBlockingUIShown() then return end
    resumeAfterUI = false
    SetMouseLooking(true, true)
end

local function WatchUIFrame(frame)
    if not frame or watchedUIFrames[frame] or not frame.HookScript then return end
    watchedUIFrames[frame] = true
    frame:HookScript("OnShow", PauseForUI)
    frame:HookScript("OnHide", function()
        C_Timer.After(0, ResumeAfterUI)
    end)
end

local function WatchKnownUIFrames()
    for _, name in ipairs(UI_PAUSE_FRAME_NAMES) do WatchUIFrame(_G[name]) end
    for i = 1, (NUM_CONTAINER_FRAMES or 13) do
        WatchUIFrame(_G["ContainerFrame" .. i])
    end
end

local function ScheduleResumeCheck()
    C_Timer.After(0, function()
        WatchKnownUIFrames()
        ResumeAfterUI()
    end)
end

WatchKnownUIFrames()
for _, name in ipairs({ "ChatEdit_ActivateChat", "ChatEdit_OnEscapePressed" }) do
    if type(_G[name]) == "function" then hooksecurefunc(name, StopMouseLookForUI) end
end
if type(_G.ShowUIPanel) == "function" then
    hooksecurefunc("ShowUIPanel", function(frame)
        WatchUIFrame(frame)
        if frame and frame.IsShown and frame:IsShown() then PauseForUI() end
    end)
end
if type(_G.HideUIPanel) == "function" then
    hooksecurefunc("HideUIPanel", ScheduleResumeCheck)
end
for _, name in ipairs({ "OpenAllBags", "ToggleBackpack" }) do
    if type(_G[name]) == "function" then
        hooksecurefunc(name, function()
            C_Timer.After(0, function()
                WatchKnownUIFrames()
                if AnyBlockingUIShown() then PauseForUI() end
            end)
        end)
    end
end
if type(_G.CloseAllBags) == "function" then hooksecurefunc("CloseAllBags", ScheduleResumeCheck) end
if type(_G.ToggleGameMenu) == "function" then
    hooksecurefunc("ToggleGameMenu", function()
        C_Timer.After(0, function()
            WatchKnownUIFrames()
            if GameMenuFrame and GameMenuFrame.IsShown and GameMenuFrame:IsShown() then
                PauseForUI()
            else
                ResumeAfterUI()
            end
        end)
    end)
end
if type(_G.CloseWindows) == "function" then hooksecurefunc("CloseWindows", ScheduleResumeCheck) end

-- mount auto-toggle: MountOn starts mouse-look only if it is not already on, and MountOff ends only what it started
local MountCheck

local function MountOn()
    if ownLook or not IsEnabled() then return end
    mountStarted = SetMouseLooking(true, true)
end

local function MountOff()
    if not mountStarted then return end
    mountStarted = false
    resumeAfterUI = false
    if ownLook then SetMouseLooking(false, true) end
end

local function SetEnabled(value)
    SetSetting("gtmoveEnabled", value == true)
    SyncDoubleRightWatch()
    if value == true then
        if MountCheck then MountCheck() end
    else
        resumeAfterUI = false
        HideConfirm()
        mountStarted = false
        if ownLook then SetMouseLooking(false, true) end     -- only GTMouse's own mouse-look; the player's own is left alone
    end
end

------------------------------------------------------------------------------------------------------------------
-- customizable player arrow on the HUD (FarmHud or GatherTimes)
------------------------------------------------------------------------------------------------------------------

-- FarmHud turns the minimap into the HUD, and the game draws its player arrow at a fixed size that addons cannot
-- change. While the red arrow is wanted, the game's arrow is swapped for a blank texture and the default arrow,
-- tinted see-through red, is drawn at the chosen size over the middle of the minimap.
local ARROW_BLANK = "Interface\\AddOns\\GTMouse\\Blank"
local ARROW_DEFAULT = "Interface\\Minimap\\MinimapArrow"
local ARROW_SIZE_MIN, ARROW_SIZE_MAX = 16, 128
local lastArrow                     -- the texture FarmHud / the game last set, restored when the red arrow ends
local arrowRed = false
local arrowStationaryElapsed = 0
local ARROW_FADE_SECONDS = 0.5

local arrowFrame = CreateFrame("Frame", nil, UIParent)
arrowFrame:EnableMouse(false)
arrowFrame:Hide()
local arrowTexture = arrowFrame:CreateTexture(nil, "OVERLAY")
arrowTexture:SetAllPoints()
arrowTexture:SetTexture(ARROW_DEFAULT)

local function ArrowSize()
    local size = tonumber(GetSetting("gtmoveArrowSize")) or DEFAULTS.gtmoveArrowSize
    return math.max(ARROW_SIZE_MIN, math.min(ARROW_SIZE_MAX, size))
end

local function LayoutArrow()
    local size = ArrowSize()
    arrowFrame:SetSize(size, size)
    arrowFrame:ClearAllPoints()
    arrowFrame:SetPoint("CENTER", Minimap, "CENTER")
    arrowFrame:SetFrameStrata("HIGH")          -- above the HUD map (FarmHud, or GatherTimes which puts the minimap at BACKGROUND)
    arrowFrame:SetFrameLevel(10)
end

-- Option gtmoveTargetArrow: the arrow points to the nearest READY node of GatherTimes instead of your facing.
-- TARGET_AXIS flips the east/west sign; if the arrow turns the wrong way round in game, change it to 1.
local TARGET_AXIS = -1
local function Atan2(y, x)
    if math.atan2 then return math.atan2(y, x) end
    if x > 0 then return math.atan(y / x) end
    if x < 0 then return math.atan(y / x) + (y >= 0 and math.pi or -math.pi) end
    return (y >= 0) and math.pi / 2 or -math.pi / 2
end

-- the direction of the nearest ready node, in the game's facing convention; checked twice a second
local targetCheckedAt, targetFacing = -1, nil
local function TargetFacing()
    if GetSetting("gtmoveTargetArrow") ~= true then return nil end
    local now = GetTime()
    if now - targetCheckedAt >= 0.5 then
        targetCheckedAt = now
        targetFacing = nil
        local GT = _G.GatherTimesAddon
        if GT and GT.NearestReadyVector then
            local ok, dx, dy = pcall(GT.NearestReadyVector)
            if ok and dx then targetFacing = Atan2(TARGET_AXIS * dx, dy) end
        end
    end
    return targetFacing
end

-- With a rotating minimap the arrow always points up, so it shows the target relative to your facing; otherwise
-- it shows the target (or your facing when no ready node is known) against north.
local function TurnArrow()
    local rotates = GetCVar and GetCVar("rotateMinimap") == "1"
    local facing = GetPlayerFacing and GetPlayerFacing() or 0
    local target = TargetFacing()
    local angle
    if target then
        angle = rotates and (target - facing) or target
    else
        angle = rotates and 0 or facing
    end
    arrowTexture:SetRotation(-angle)
end

local function UpdateArrowVisibility(elapsed)
    if not GetUnitSpeed then return end
    local speed = GetUnitSpeed("player") or 0
    if speed > 0.1 then
        arrowStationaryElapsed = 0
        arrowFrame:SetAlpha(GetOpacity("gtmoveArrowOpacity"))
        arrowFrame:Show()
        return
    end

    arrowStationaryElapsed = arrowStationaryElapsed + elapsed
    if GetSetting("gtmoveArrowHideStationary") ~= true then return end
    local delay = tonumber(GetSetting("gtmoveArrowStationaryDelay")) or 2
    local fade = math.max(0, 1 - math.max(0, arrowStationaryElapsed - delay) / ARROW_FADE_SECONDS)
    arrowFrame:SetAlpha(GetOpacity("gtmoveArrowOpacity") * fade)
    if fade <= 0 then arrowFrame:Hide() end
end

-- Turning the arrow needs a per-frame update, so this frame only runs while the red arrow is shown.
local arrowTurner = CreateFrame("Frame")
arrowTurner:Hide()
local turnElapsed = 0
arrowTurner:SetScript("OnUpdate", function(_, delta)
    turnElapsed = turnElapsed + delta
    if turnElapsed < 0.05 then return end
    local elapsed = turnElapsed
    turnElapsed = 0
    TurnArrow()
    UpdateArrowVisibility(elapsed)
end)

-- Our own calls are flagged, so they are never taken for the stock arrow. Calls by other addons are remembered,
-- blanks included: GatherTimes hides the arrow with a blank and expects to restore it. Red is kept while it is wanted.
local settingArrow = false
local stockArrow = ARROW_DEFAULT
local function SetArrow(texture)
    settingArrow = true
    Minimap:SetPlayerTexture(texture)
    settingArrow = false
end

if Minimap and Minimap.SetPlayerTexture then
    hooksecurefunc(Minimap, "SetPlayerTexture", function(_, texture)
        if settingArrow then return end
        if texture == ARROW_BLANK then
            if not arrowRed then
                stockArrow = lastArrow and lastArrow ~= ARROW_BLANK and lastArrow or stockArrow
            end
        else
            lastArrow = texture
            stockArrow = texture
        end
        if arrowRed then SetArrow(ARROW_BLANK) end     -- another addon changed it while red is wanted: hide it again
    end)
end

-- GatherTimes' HUD is a FarmHud-style map: it moves the minimap to UIParent, so the parent test below cannot see it.
local function GatherTimesHudActive()
    local gt = _G.GatherTimesAddon
    local hud = gt and gt.HUD
    if hud and hud.IsActive then
        local ok, on = pcall(hud.IsActive, hud)
        return ok and on == true
    end
    return false
end

local function FarmHudActive()
    if GatherTimesHudActive() then return true end
    local hud = _G.FarmHud
    if type(hud) == "table" and type(hud.IsShown) == "function" then
        local ok, shown = pcall(hud.IsShown, hud)
        if ok and shown then return true end
    end
    local cluster = _G.FarmHudMapCluster
    if cluster and cluster.IsShown and cluster:IsShown() then return true end
    local parent = Minimap and Minimap:GetParent()
    return parent ~= nil and (parent == _G.FarmHud or parent == cluster)
end

UpdateArrow = function()
    -- the centre-of-screen marker is for looking without a HUD; the red arrow is for looking with one
    local hud = ownLook and FarmHudActive() or false
    if ownLook and not hud and GetSetting("gtmoveCharMarker") == true then
        ShowCharMark()
    else
        HideCharMark()
    end
    if not (Minimap and Minimap.SetPlayerTexture) then return end
    local want = hud and GetSetting("gtmoveFarmArrow") == true
    if want then
        if not arrowRed then
            arrowRed = true
            arrowStationaryElapsed = 0
            arrowFrame:SetAlpha(GetOpacity("gtmoveArrowOpacity"))
            arrowFrame:Show()
            SetArrow(ARROW_BLANK)
        end
        local r, g, b = GetColor("gtmoveArrowColor")
        arrowTexture:SetVertexColor(r, g, b, 1)
        LayoutArrow()
        TurnArrow()
        arrowTurner:Show()
    elseif arrowRed then
        arrowRed = false
        arrowFrame:Hide()
        arrowTurner:Hide()
        SetArrow(stockArrow or lastArrow or ARROW_DEFAULT)
    end
end

local function RefreshArrowSettings()
    if arrowRed then
        arrowStationaryElapsed = 0
        arrowFrame:SetAlpha(GetOpacity("gtmoveArrowOpacity"))
        arrowFrame:Show()
    end
    UpdateArrow()
end

------------------------------------------------------------------------------------------------------------------
-- the one place settings are changed. Both menus call this, so side effects are the same everywhere.
------------------------------------------------------------------------------------------------------------------

local AFTER_CHANGE = {
    gtmoveFarmArrow = function() UpdateArrow() end,
    gtmoveCharMarker = function() UpdateArrow() end,
    gtmoveArrowSize = RefreshArrowSettings,
    gtmoveArrowColor = RefreshArrowSettings,
    gtmoveArrowOpacity = RefreshArrowSettings,
    gtmoveArrowHideStationary = RefreshArrowSettings,
    gtmoveArrowStationaryDelay = RefreshArrowSettings,
    gtmoveAutoPauseUI = function() if GetSetting("gtmoveAutoPauseUI") ~= true then resumeAfterUI = false end end,
    gtmoveMount = function() if MountCheck then MountCheck() end end,
    gtmoveDoubleRight = function() SyncDoubleRightWatch() end,
    gtmoveTargetArrow = function() UpdateArrow() end,
}

local api = {
    DEFAULTS = DEFAULTS,
    YAW_MIN = YAW_MIN, YAW_MAX = YAW_MAX, YAW_DEFAULT = YAW_DEFAULT,
    GetSetting = GetSetting,
    IsEnabled = IsEnabled,
    SetEnabled = SetEnabled,
    Toggle = ToggleMouseLooking,                  -- the key binding (Bindings.xml)
    GetSensitivityLevel = GetSensitivityLevel,
    SetSensitivityLevel = SetSensitivityLevel,
    GetYawSpeed = GetYawSpeed,
    SetYawSpeed = SetYawSpeed,
    YawToLevel = YawToLevel,
    GetColor = GetColor,
    GetOpacity = GetOpacity,
    UpdateArrow = UpdateArrow,
}

function api.ChangeSetting(key, value)
    if key == "gtmoveEnabled" then
        SetEnabled(value)
    else
        SetSetting(key, value)
    end
    if AFTER_CHANGE[key] then AFTER_CHANGE[key]() end
end

local PRESET_SETTING_KEYS = {
    "gtmoveFarmArrow", "gtmoveArrowSize", "gtmoveArrowColor", "gtmoveArrowOpacity",
    "gtmoveArrowHideStationary", "gtmoveArrowStationaryDelay",
}

local function NormalizePreset(name, source)
    local defaults = PRESET_DEFAULTS[name]
    if type(source) ~= "table" then source = defaults end
    local preset = {}
    local sensitivity = FiniteNumber(source.sensitivity) or defaults.sensitivity
    preset.sensitivity = RoundHalf(math.max(1, math.min(10, sensitivity)))
    for _, key in ipairs(PRESET_SETTING_KEYS) do
        local default, value = defaults[key], source[key]
        if type(default) == "boolean" then
            if type(value) == "boolean" then preset[key] = value else preset[key] = default end
        elseif type(default) == "table" then
            local color = {}
            for i = 1, 3 do
                local channel = type(value) == "table" and FiniteNumber(value[i]) or nil
                color[i] = channel and math.max(0, math.min(1, channel)) or default[i]
            end
            preset[key] = color
        else
            local number = FiniteNumber(value) or default
            local range = NUMBER_RANGES[key]
            if range then
                number = math.max(range[1], math.min(range[2], number))
                number = range[1] + math.floor((number - range[1]) / range[3] + 0.5) * range[3]
            end
            preset[key] = number
        end
    end
    return preset
end

local function PresetName(name)
    name = string.lower(strtrim(name or ""))
    for _, knownName in ipairs(PRESET_ORDER) do
        if name == knownName then return knownName end
    end
end

local function SavePreset(name)
    name = PresetName(name)
    if not name then
        print(PREFIX_ERR, "Choose gathering, travel, or combat.")
        return false
    end
    local snapshot = { sensitivity = GetSensitivityLevel() }
    for _, key in ipairs(PRESET_SETTING_KEYS) do
        local value = GetSetting(key)
        snapshot[key] = type(value) == "table" and { value[1], value[2], value[3] } or value
    end
    if type(GTMouseDB.gtmovePresets) ~= "table" then GTMouseDB.gtmovePresets = {} end
    GTMouseDB.gtmovePresets[name] = NormalizePreset(name, snapshot)
    GTMouseDB.gtmoveActivePreset = name
    print(PREFIX_OK, "Saved", name, "preset.")
    return true
end

local function ApplyPreset(name)
    name = PresetName(name)
    if not name then
        print(PREFIX_ERR, "Choose gathering, travel, or combat.")
        return false
    end
    local saved = type(GTMouseDB.gtmovePresets) == "table" and GTMouseDB.gtmovePresets[name] or nil
    local preset = NormalizePreset(name, saved)
    SetSensitivityLevel(preset.sensitivity, true)
    for _, key in ipairs(PRESET_SETTING_KEYS) do api.ChangeSetting(key, preset[key]) end
    GTMouseDB.gtmoveActivePreset = name
    if api.RefreshOptions then api.RefreshOptions() end
    Note("Preset: " .. name)
    return true
end

local function CyclePreset()
    local current = GTMouseDB.gtmoveActivePreset
    local index = 0
    for i, name in ipairs(PRESET_ORDER) do
        if name == current then index = i; break end
    end
    return ApplyPreset(PRESET_ORDER[index % #PRESET_ORDER + 1])
end

function api.AdjustSensitivity(delta)
    delta = FiniteNumber(delta)
    if not delta then return false end
    local level = math.max(1, math.min(10, GetSensitivityLevel() + delta))
    if not SetSensitivityLevel(level, true) then return false end
    Note(string.format("Sensitivity: %.1f/10", GetSensitivityLevel()))
    return true
end

function api.SensitivityUp() return api.AdjustSensitivity(0.5) end
function api.SensitivityDown() return api.AdjustSensitivity(-0.5) end
function api.CyclePreset() return CyclePreset() end
function api.SavePreset(name) return SavePreset(name) end
function api.ApplyPreset(name) return ApplyPreset(name) end

_G.GTMouse = api

------------------------------------------------------------------------------------------------------------------
-- Idle turn-off (option gtmoveIdleMinutes, 0 = off): while mouse-look is on, it ends after this many minutes with no
-- movement, no turning and no change of facing. Checked twice a second; the timer starts when mouse-look starts.
local idleWatch = CreateFrame("Frame")
local idleElapsed, idleFacing, idleLastActive = 0, nil, nil
idleWatch:SetScript("OnUpdate", function(_, delta)
    idleElapsed = idleElapsed + delta
    if idleElapsed < 0.5 then return end
    idleElapsed = 0
    local now = GetTime()
    if not (ownLook and IsMouseLooking()) then
        idleLastActive, idleFacing = nil, nil
        return
    end
    local facing = GetPlayerFacing and GetPlayerFacing() or nil
    local speed = GetUnitSpeed and GetUnitSpeed("player") or 0
    local turned = facing and idleFacing and math.abs(facing - idleFacing) > 0.01
    if not idleLastActive or speed > 0.1 or turned then idleLastActive = now end
    idleFacing = facing
    local minutes = tonumber(GetSetting("gtmoveIdleMinutes")) or 0
    if minutes > 0 and now - idleLastActive >= minutes * 60 then
        idleLastActive = nil
        SetMouseLooking(false, true)
        Note("Mouse-look turned off after " .. minutes .. " min without movement.")
    end
end)

-- slash commands
------------------------------------------------------------------------------------------------------------------

local function ShowHelp()
    print("GTMouse commands:")
    print("  /gtmouse - open the GTMouse menu")
    print("  /gtmouse toggle - toggle mouse-look")
    print("  /gtmouse on - start mouse-look")
    print("  /gtmouse off - stop mouse-look")
    print("  /gtmouse status - show whether GTMouse and mouse-look are on")
    print("  /gtmouse sensitivity - show mouse-look sensitivity")
    print("  /gtmouse sensitivity 1-10 - set sensitivity")
    print("  /gtmouse reset - restore default sensitivity")
    print("  /gtmouse preset gathering|travel|combat - apply a preset")
    print("  /gtmouse preset save gathering|travel|combat - save current settings")
    print("  /gtmouse preset cycle - apply the next preset")
    print("  Key bindings for toggle, sensitivity, and preset cycling are in /gtmouse.")
end

local function Slash(message)
    message = string.lower(strtrim(message or ""))
    local sensitivityArg = message:match("^sensitivity%s+(.+)$")
    local presetCommand, presetName = message:match("^preset%s+(%S+)%s*(%S*)$")
    if message == "on" or message == "enable" then
        if RequireEnabled() then
            mountStarted = false
            SetMouseLooking(true)
        end
    elseif message == "off" or message == "disable" then
        if RequireEnabled() then
            resumeAfterUI = false
            mountStarted = false
            SetMouseLooking(false)
        end
    elseif message == "toggle" then
        ToggleMouseLooking()
    elseif message == "" or message == "options" or message == "menu" or message == "config" then
        if api.ToggleOptions then
            api.ToggleOptions()
        else
            print(PREFIX_ERR, "GTMouse options window is unavailable.")
        end
    elseif message == "status" then
        print(PREFIX_OK, "GTMouse is", (IsEnabled() and "on." or "off."), "Mouse-look is", ownLook and "on." or "off.")
        print(string.format("Mouse-look sensitivity: %.1f/10", GetSensitivityLevel()))
        if GTMouseDB.gtmoveActivePreset then print(PREFIX_OK, "Active preset:", GTMouseDB.gtmoveActivePreset) end
    elseif presetCommand == "save" then
        SavePreset(presetName)
    elseif presetCommand == "cycle" then
        CyclePreset()
    elseif presetCommand then
        ApplyPreset(presetCommand)
    elseif message == "sensitivity" then
        print(PREFIX_OK, string.format("Mouse-look sensitivity is %.1f/10.", GetSensitivityLevel()))
    elseif sensitivityArg then
        SetSensitivityLevel(sensitivityArg)
    elseif message == "reset" then
        SetSensitivityLevel(DEFAULT_LEVEL)
    else
        ShowHelp()
    end
end

SLASH_GTMOUSE1 = "/gtmouse"
SLASH_GTMOUSE2 = "/gtm"
SlashCmdList.GTMOUSE = Slash

------------------------------------------------------------------------------------------------------------------
-- mounting
------------------------------------------------------------------------------------------------------------------

local restoreDone = false
local suppressInitialMount = false
MountCheck = function()
    if not IsEnabled() or GetSetting("gtmoveMount") ~= true then
        MountOff()
        return
    end
    if IsMounted and IsMounted() then
        if suppressInitialMount then
            suppressInitialMount = false
            return
        end
        MountOn()
    else
        MountOff()
    end
end

local watcher = CreateFrame("Frame")
watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
pcall(watcher.RegisterEvent, watcher, "PLAYER_MOUNT_DISPLAY_CHANGED")
watcher:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_ENTERING_WORLD" and not restoreDone then
        -- login or /reload: mouse-look always starts off, mounted or not. Mounting only turns it on from a mount or
        -- dismount after this point. A look left on by the previous session is turned off too.
        restoreDone = true
        suppressInitialMount = true
        if IsMouseLooking() and MouselookStop then MouselookStop() end
    end
    MountCheck()
end)

-- GTMouseSettings.lua : the "GTMouse" page in Options > AddOns. /gtm opens the standalone window.
local mouse = _G.GTMouse
if not mouse then return end
if not (Settings and Settings.RegisterVerticalLayoutCategory) then return end

local category = Settings.RegisterVerticalLayoutCategory("GTMouse")

local function AddBooleanOption(key, label, tooltip)
    local setting = Settings.RegisterProxySetting(category, "GTMOUSE_" .. string.upper(key),
        Settings.VarType.Boolean, label, mouse.DEFAULTS[key] == true,
        function() return mouse.GetSetting(key) == true end,
        function(value) mouse.ChangeSetting(key, value == true) end)
    Settings.CreateCheckbox(category, setting, tooltip)
end

local function AddNumberOption(key, label, minimum, maximum, step, tooltip)
    local setting = Settings.RegisterProxySetting(category, "GTMOUSE_" .. string.upper(key),
        Settings.VarType.Number, label, mouse.DEFAULTS[key],
        function() return mouse.GetSetting(key) end,
        function(value) mouse.ChangeSetting(key, value) end)
    Settings.CreateSlider(category, setting, Settings.CreateSliderOptions(minimum, maximum, step), tooltip)
end

-- Camera turn speed. It is stored as the game's CVars, so it is shared by all characters and is not switched off
-- with the master switch.
local setting = Settings.RegisterProxySetting(
    category,
    "GTMOUSE_MOUSE_LOOK_SPEED",
    Settings.VarType.Number,
    "Mouse-look sensitivity (all characters)",
    mouse.YAW_DEFAULT,
    mouse.GetYawSpeed,
    mouse.SetYawSpeed
)

local sliderOptions = Settings.CreateSliderOptions(mouse.YAW_MIN, mouse.YAW_MAX, 10)
sliderOptions:SetLabelFormatter(
    MinimalSliderWithSteppersMixin.Label.Right,
    function(value)
        return string.format("%.1f", mouse.YawToLevel(value))     -- the 1-10 scale of /gtmouse sensitivity
    end
)

Settings.CreateSlider(category, setting, sliderOptions,
    "How quickly the camera turns when using mouse-look. This is a game setting shared by all characters.")

AddBooleanOption("gtmoveEnabled", "Enable GTMouse",
    "Master switch. When off, the key binding, slash commands, automatic mouse-look and the red arrow do nothing. " ..
    "It is off by default; once turned on it stays on after reload or login.")
AddBooleanOption("gtmoveDoubleRight", "Double right-click turns mouse-look on",
    "Double-click the right mouse button within 0.4 seconds to start mouse-look.")
AddBooleanOption("gtmoveDoubleRightConfirm", "Ask Yes before double right-click starts",
    "When a double right-click starts mouse-look, show a small panel with a Yes button above your character first. " ..
    "Drag it to move it. Yes starts mouse-look; a left click outside the panel, or no answer after 6 seconds, cancels. " ..
    "Off: a double right-click starts mouse-look straight away.")
AddBooleanOption("gtmoveMount", "Turn on when mounted",
    "Turn mouse-look on when you mount and off when you dismount. It is never turned on by login or reload.")
AddBooleanOption("gtmoveAutoPauseUI", "Pause mouse-look while windows are open",
    "Pause GTMouse mouse-look when common game panels open, and resume it after they close if GTMouse started it.")
AddNumberOption("gtmoveNoteTop", "Notice position from top", 40, 400, 10,
    "Vertical position of mouse-look notices, in pixels.")
AddNumberOption("gtmoveNoteSecs", "Notice duration", 1, 10, 1,
    "How long mouse-look notices remain visible, in seconds.")
AddBooleanOption("gtmoveFarmArrow", "Player arrow on HUD",
    "While mouse-look is on and a HUD (FarmHud or the GatherTimes HUD) is showing, draw the player arrow.")
AddBooleanOption("gtmoveArrowHideStationary", "Fade arrow while stationary",
    "When enabled, fade the player arrow after standing still for the configured delay. It reappears when you move.")
AddBooleanOption("gtmoveCharMarker", "Character marker without a HUD",
    "While mouse-look is on and no HUD (FarmHud or the GatherTimes HUD) is showing, an animated ring marks the centre of the screen, where your character is.")
AddNumberOption("gtmoveArrowSize", "Player arrow size", 16, 128, 4,
    "Size of the player arrow on the HUD, in pixels.")
AddNumberOption("gtmoveArrowOpacity", "Player arrow opacity", 10, 100, 5,
    "Opacity of the player arrow on the HUD.")
AddNumberOption("gtmoveArrowStationaryDelay", "Stationary fade delay", 0, 10, 0.5,
    "Seconds to wait before fading the player arrow while stationary.")

Settings.RegisterAddOnCategory(category)

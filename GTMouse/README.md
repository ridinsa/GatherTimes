# GTMouse

Mouse-look with key controls, a customizable player arrow on FarmHud or the GatherTimes HUD, and a cursor trail.

## Features
- One toggle key for mouse-look (set in Key Bindings, category AddOns).
- Optional: double right-click to start mouse-look, with or without a Yes confirmation panel above the character.
- Optional: turn mouse-look on when you mount and off when you dismount.
- Pause mouse-look while common game panels are open, then resume it if GTMouse had started it.
- Quick sensitivity increase/decrease key bindings and Gathering, Travel, and Combat presets.
- HUD player arrow with adjustable size, colour, opacity, and optional fade while stationary.
- Cursor trail and spot, with colour and opacity options.
- Centre ring marking your character when no HUD is shown.

## Commands
- `/gtmouse` or `/gtm` opens the GTMouse window.
- `/gtmouse help` lists all commands.
- `/gtmouse preset gathering|travel|combat` applies a preset.
- `/gtmouse preset save gathering|travel|combat` saves the current sensitivity and arrow settings to a preset.
- `/gtmouse preset cycle` applies the next preset; bind "Cycle preset" for one-key switching.

## Settings
Open the window with `/gtm`, or use Options > AddOns > GTMouse. The master switch "Enable GTMouse" is **off by default**. Once turned on, it stays on after reload or login.

The standalone `/gtm` window groups controls into **Mouse & Controls** and **HUD & Cursor** tabs.
Mouse-look sensitivity is a game setting, so it applies to **all characters**.

## Notes
- GTMouse does nothing while the master switch is off.
- Opening common panels pauses mouse-look and closing them resumes it only if GTMouse had started it. Typing in chat stops it without resuming.
- Requires FarmHud or the GatherTimes HUD for the red arrow. Without either, the centre ring is shown instead.

## Version
0.26.8. See CHANGELOG.md for history.

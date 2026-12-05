# UI Reference

## Main window hierarchy

```text
GatherTimes main window
├── title / drag area / zone and resource filter
├── timer table and row actions
├── bottom navigation buttons
│   ├── Timers
│   ├── Nodes
│   ├── Nav
│   ├── Timing
│   └── Settings
├── minimap launcher / optional GTMouse shortcut / display controls
└── adjacent panel slot (one visible panel at a time)
    ├── Timers
    ├── Nodes
    ├── Nav
    ├── Timing
    ├── Settings: General / Display / Look / Tools
    ├── Minimize settings: bar / chips / XP / pings
    ├── Help
    └── Summary
```

Regular panels are registered by `UI\Panels\Panel*.lua`, created on first request, then hidden and reused. Opening Random Name closes a regular panel and vice versa. A broken panel builder is caught and shown as an error inside its panel rather than taking down core timers.

## Primary controls

| UI area | User-facing behavior |
|---|---|
| Timers | Select resource types, view remaining/ready state, use row actions and optionally set/clear TomTom waypoint. |
| Nodes | Browse supported resources and known/learned spawn points, configure per-node timer/color/sound/alerts, inspect/edit spot details and notes, manage learned data. |
| Nav | Configure route target/resource, time window, ready-only/stock options, route drawing, arrow, nearest-node selection and TomTom integration. |
| Timing | Adjust timer behavior, alert-related timing and session/timing controls; use reset/clear controls where presented. Exact labels/defaults are sourced in `PanelTiming.lua` and `Core\Config.lua`. |
| Settings > General | Ready alerts, display duration/ranges, health and maintenance alert behavior, zone clearing, unit tooltip delay and general feature switches. |
| Settings > Display | Language, map text sizing, font/display sizing and related rendering choices. Language selection applies after reload. |
| Settings > Look | UI style/font/scale and notification sounds, including whisper sound selection and preview. |
| Settings > Tools | Addon/dependency status, GatherMate2 import, auto-import, spawn clearing, spot export/import, debug report, timer/session reset and error log. |
| Minimize settings > Bar | Bar behavior, size, opacity, fade, docking and visibility. |
| Minimize settings > Chips | Bar/group mode, columns, group chips, urgency coloring/blink and idle visibility. |
| Minimize settings > XP | XP line, goal and alert presentation. XP details depend on Mini XP module. |
| Minimize settings > Pings | FPS/home/world latency, layer, durability and ping sound display. |
| Help | Scrolling usage and feature reference drawn from locale help tables. |
| Summary | Copyable session/summary text in a scrollable edit box. |

## Minimized bar

`UI\MiniBar.lua` supports a compact paged timer-chip bar and a separate group-chip view. The bar can be shown at startup, docked so top game frames move below it, faded on combat/mouse state, and configured for urgency colors/blinking. Optional fields include hero/pet XP, FPS, home/world latency, layer and durability. User controls include `/gt min` and `/gt dock`; `/gt dock debug` reports docking state.

## HUD and map UI

The built-in HUD uses minimap/map interaction, ring/overlay styling, tracking controls, unit hover/markers, route direction and HUD profiles. `HUDConfig.lua` organizes the settings into tabs including map, rings, style/readouts, behavior while on/off, Eagle Eye map and profiles. Controls and keybindings are exposed through HUD settings, `/gt hud`, `/gthud`, and `Bindings.xml`. Exact option names and saved state are implemented in `HUDConfig.lua`, `HUDSlash.lua`, and `HUDProfiles.lua`.

The Eagle map adds remote-view functionality for supported spells/classes. World map and minimap pins/text rely on HereBeDragons APIs; missing HBD is surfaced by diagnostics and degrades map-dependent capabilities.

## Notifications and auxiliary UI

- Alert styles: text, banner, toast and flash; maintenance notice and low-health warning are separate alert behaviors.
- Guild/friend notification: animated popup with voice/sound and player status details.
- Random Name: separate settings window with disguise toggles, generated/entered player and pet names, fake level options and group-name controls.
- Spot sharing: copy/paste text dialogs for export/import.
- Debug report: scrollable copyable report.
- Tooltips: shared styled tooltip, node item tooltips, spot details and GTTips delayed world-unit tooltip behavior.
- Auction house: optional scan button and status in supported auction UI.
- Minimap button and optional GTMouse button: opening/shortcut controls; absence of GTMouse is reported when clicked.

## Accessibility, localization and assets

The locale engine supports 14 saved language choices. Traditional Chinese aliases Simplified Chinese text; Latin American Spanish aliases Spain Spanish. Font choices use client-provided font files and selected language fallbacks; unavailable choices are removed. UI labels/translations are in `Locales\*.lua`; 11 TGA masks support minimap/HUD styling and 22 OGG files provide alert/notification sounds.

## Construction and visibility

Main panel frames are lazy-built and reused. HUD settings are initialized with the HUD; settings contents are built on first open where implemented. Minimized bar, minimap button, tooltip, map pins, popup and optional module frames are owned by their listed files. Hidden frames should not be assumed inactive unless their update script/event lifecycle is also disabled.

No visual redesign is proposed. UI dimensions, protected-frame behavior and all client-specific template support require in-game confirmation.

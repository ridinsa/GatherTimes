# Modules and Lifecycles

## Current module inventory

| Module / package | Entry point and responsibility | Initialization / activation | Dependencies and state |
|---|---|---|---|
| Core | `Core\Core.lua`, `Core\Events.lua`; namespace, slash commands, startup, event orchestration, diagnostics. | Main TOC loads definitions; `ADDON_LOADED` runs `GT.Startup()` once. | Shared `GatherTimesAddon` namespace; saved variables; WoW APIs. |
| Configuration and data | `Core\Config.lua`, `Data.lua`, `Util.lua`, `Compat.lua`; defaults, migrations, validation, node catalog, common helpers. | Main TOC; sanitized during startup. | `GatherTimesDB`; node catalog and realm/client APIs. |
| Gathering | `Gathering\*.lua`; detection, loot attribution, timers, alerts, learning, spawn registry/groups, skills, stats, import and AH scan. | Source loaded normally; event and operation work occurs through core events, user actions, and timer refresh. | Core config/data, WoW loot/map/skill/AH APIs, optional GatherMate2. |
| Navigation | `Navigation\Route.lua`, `Pins.lua`, `TomTom.lua`; map pins, route target and optional TomTom waypoints. | Definitions load normally; map/display/nav actions activate work. | Gathering spawn/timer state, HereBeDragons, optional TomTom. |
| Main UI | `UI\*.lua`; main frame, panels, widgets, tooltips, bar and docking. | Main UI initialization on startup; panel construction on first open and reuse thereafter. | Core namespace, locale, configuration, gathering/navigation/HUD interfaces. |
| HUD | `HUD\HUD.lua` plus HUD files; minimap interaction, tracking, overlay, profiles, settings and lifecycle. | `HUD.Init()` during core startup; update script is synchronized with active/dragging state. | Core event driver, map APIs/HBD, saved `GatherTimesDB.hud`; Eagle integration optional. |
| Random Name (`GatherTimes_Names`) | `HideUnitNames.lua`, `NameDisguiseFrame.lua`; disguise and controls. | Separate LoD package; registry loads when either the disguise or party/raid name hiding is enabled; `SetEnabled` controls disguise hooks. | `GatherTimesHUNDB`, GatherTimes namespace, game frame/CVar APIs. |
| Mini XP (`GatherTimes_XP`) | `MiniXP.lua`; XP/pet tracking, goal/history display and slash commands. | Separate LoD package now; registry loads when feature is wanted. | GatherTimes namespace/bar, XP events and saved XP state in `GatherTimesDB`. |
| Notifier (`GatherTimes_Notifier`) | `GuildPopup.lua`; friend/guild online/offline popup and sounds. | Separate LoD package now; loaded when notifier option is enabled. | Core message bridge, guild/friend roster APIs, shared addon settings/media. |
| Whisper (`GatherTimes_Whisper`) | `Whisper.lua`; sound on whisper events. | Separate LoD package now; loaded only while a sound other than Off is selected. | Core config and media; optional “Whisper Sound” interoperability. |
| Eagle map (`GatherTimes_Eagle`) | `HUDEagle.lua`; remote-view map behavior. | Separate LoD package now; registry loads after HUD settings when class/option permits. | `HUD` namespace, spell/aura APIs, HUD update/event flow. |
| Spot sharing (`GatherTimes_Share`) | `Share.lua`; export/import text UI and parser. | Separate LoD package now; loaded only when sharing is opened or text is imported. | Core namespace, spawn data, UI helpers. |
| Unit tooltip (`GTTips`) | `GTTips.lua`; delayed hide of world unit tooltip. | Separate LoD package now; wanted by default unless module switch is off. | Global `GatherTimesAddon`, `_cfg.tipSecs`, GameTooltip and UnitGUID. |
| Bundled libraries | LibStub, CallbackHandler, HereBeDragons and Pins. | Main TOC loads before Core utilities. | WoW frame/map APIs; may coexist with newer externally bundled library copies. |
| Localization | Locale engine, language data/help and supplemental string sets. | Main TOC loads every language file; startup trims unused tables. | Core namespace/config; localization files are data-oriented. |

## Current optional-package registry

`Core\Modules.lua` registry keys are `names`, `xp`, `notifier`, `whisper`, `eagle`, `share`, and `tips`. `GT.ModuleEnabled`, `ModuleWanted`, `ModuleLoaded`, `ModuleDiagnostics`, `LoadModule`, `LoadWantedModules`, `OpenShare`, `SetModuleEnabled`, and `ModulesSlash` expose the lifecycle.

Current loading groups are `early` before UI creation and `hud` after HUD settings are read. Share is loaded on first request. The module switch is stored in `GatherTimesDB._ui.modules`; loaded code is not dynamically unloaded. Random Name is prevented from being switched off while its active state still requires it. This behavior is a current-architecture fact, not the proposed target.

| Feature | Current loading method | Current initialization / activation | Target loading method |
|---|---|---|---|
| Core, config, gathering, UI and built-in HUD | Normal main TOC | Startup after `ADDON_LOADED`; frames and feature work are partly lazy/gated. | Normal main TOC; preserve ordered startup. |
| Random Name | Separate LoD addon, requested in `early` stage when wanted | Starts from its addon load; disguise state and refresh behavior are switch-controlled. | Definitions in main TOC; initialize/enable only when active or opened. |
| Mini XP | Separate LoD addon, requested in `early` stage when wanted | XP tracking and mini-bar integration; goals may make it wanted even if the button is hidden. | Definitions in main TOC; enable event/timer work only when XP state requires it. |
| Friend/Guild Notifier | Separate LoD addon, requested in `early` stage when option enabled | Registers notifier callbacks and roster work. | Definitions in main TOC; enable only while notifier is active. |
| Whisper sound | Separate LoD addon, requested in `early` stage when a non-Off sound is selected | Listens for whisper events; playback is delegated to standalone Whisper Sound if loaded. | Definitions in main TOC; register whisper events only while a sound is enabled. |
| Eagle map | Separate LoD addon, requested in `hud` stage when HUD option/class permit it | Extends HUD remote-view behavior. | Definitions in main TOC; activate only for supported remote-view conditions. |
| Spot sharing | Separate LoD addon, loaded by explicit open/import request | Creates export/import UI and runs import only while requested. | Definitions in main TOC; construct UI and start coroutine only on request. |
| Unit tooltip timer | Separate LoD addon, wanted by default unless module switch is off | Installs tooltip hooks; watcher runs only for a matching visible unit tooltip. | Definitions in main TOC; hooks guarded and watcher active only for eligible tooltip. |

## Target lifecycle for the one-TOC design

All module Lua files load normally from the main TOC. Each module should expose a predictable registration record:

| Phase | Contract |
|---|---|
| Register | Define stable module key, dependencies, defaults and public interface without side effects. |
| Initialize | Idempotently validate dependencies and create reusable, lightweight objects. Do not start polling merely because the file was loaded. |
| Enable | Register only needed events, start feature-specific timers, show required frames and attach guarded hooks. |
| Disable | Unregister module-owned events, cancel timers, detach/hide UI where possible, restore owned CVars/text, and clear runtime references. |
| Cleanup | Safe repeated operation; must not delete user data or shared core state. For hooks that WoW cannot remove, leave only an inert guarded wrapper. |

Maintain core ownership of shared configuration/data migrations and event dispatch, but avoid the core calling every module’s expensive update on every event. Modules subscribe to narrowly relevant events through an idempotent interface. Re-enabling must not duplicate events, timers, frames, or hooks.

## Responsibility boundaries and coupling

`Core\Events.lua` is currently a central integration point: it invokes gathering handlers, HUD handlers, auto-import, skill ETA, zone cleanup, notifier bridge and session save/restore. When restructuring, keep event interpretation centralized only where argument normalization or cross-feature ordering is required; dispatch feature-specific event payloads to their owning modules.

The main UI and modules share `GT` functions and globals intentionally. The migration must preserve APIs such as `GT.cfg`, `GT.nodes`, `GT.spawns`, `GT.HUD`, `GT.UI`, `GT.MiniXP`, `GT.LoadModule`-era command behavior, and `GatherTimesAddon` until callers are updated with compatibility shims. `GatherTimes` is the main frame global, so the addon namespace uses a different global name.

## Test and runtime caveats

The automated Lua tests cover selected data/timer/UI behavior; they do not prove hook lifecycle, client API availability, or all module enable/disable transitions. In-game verification is required for repeated toggles, `/reload`, combat, zone transitions, UI closing/reopening, and optional dependency absence.

# GatherTimes Architecture

## Scope and evidence

This blueprint covers the installed GatherTimes suite under `Interface\AddOns`: the main `GatherTimes` addon and seven sibling addons (`GatherTimes_Names`, `GatherTimes_XP`, `GatherTimes_Notifier`, `GatherTimes_Whisper`, `GatherTimes_Eagle`, `GatherTimes_Share`, and `GTTips`). The source reports version 0.26.5 and Interface 11509 among its declared client interfaces. Static inspection does not establish that every API behaves identically on every listed client family.

The documentation describes the current implementation separately from the requested future architecture. No Lua, XML, TOC, asset, or other original source file was changed for this documentation phase.

## Current architecture

`GatherTimes.toc` loads the main addon’s libraries, namespace and configuration infrastructure, translations, UI, gathering/navigation logic, HUD, event driver, and privacy integration in explicit order. `Core\Events.lua` coordinates startup and runtime events. Main-panel builders are registered in source files; regular panel frames and several settings frames are built on first use and then reused.

`Core\Modules.lua` coordinates seven separate Load-on-Demand addon folders. Their TOCs depend on GatherTimes. The registry loads features according to saved switches and usage: Random Name, XP, notifier, whisper sound, and Eagle map can be selected at startup; spot sharing loads when opened; unit tooltip timing is enabled unless switched off. Code already loaded by WoW is not unloaded by switching a module off; the module command documents that some changes take effect after `/reload`.

The main addon loads HereBeDragons libraries from its own `Libs` folder. GatherTimes also discovers or uses optional external integrations: HereBeDragons when available outside the bundle, GatherMate2 and its data for import, TomTom for waypoints, and other optional UI/addon globals where present. These are guarded or surfaced in diagnostics rather than assumed universally available.

## Current dependency diagram

```mermaid
flowchart TD
  TOC[GatherTimes.toc] --> LIBS[LibStub / CallbackHandler / HereBeDragons]
  TOC --> CORE[Core namespace, config, data, events, reports]
  TOC --> LOCALE[Locale engine and language tables]
  TOC --> UI[Main UI, panels, widgets, minimized bar]
  TOC --> GATHER[Detection, loot, timers, learning, stats]
  TOC --> NAV[Routes, map pins, TomTom adapter]
  TOC --> HUD[Minimap HUD and overlay]
  CORE --> GATHER
  CORE --> UI
  CORE --> HUD
  GATHER --> NAV
  GATHER --> UI
  HUD --> NAV
  MODULES[Core.Modules registry] --> NAMES[GatherTimes_Names: Random Name]
  MODULES --> XP[GatherTimes_XP: Mini XP]
  MODULES --> NOTIFY[GatherTimes_Notifier]
  MODULES --> WHISPER[GatherTimes_Whisper]
  MODULES --> EAGLE[GatherTimes_Eagle]
  MODULES --> SHARE[GatherTimes_Share]
  MODULES --> TIPS[GTTips]
  NAMES -. dependency .-> CORE
  XP -. dependency .-> CORE
  NOTIFY -. dependency .-> CORE
  WHISPER -. dependency .-> CORE
  EAGLE -. dependency .-> CORE
  SHARE -. dependency .-> CORE
  TIPS -. dependency .-> CORE
  EXT[Optional: GatherMate2 / data, TomTom, external HBD, LDB displays, GTBag, Whisper Sound, GTMouse] -. integration .-> CORE
```

The solid arrows represent load ordering or direct responsibilities visible in source. Dashed arrows represent optional integrations or addon dependencies, not mandatory runtime availability.

## Proposed architecture: one normally loaded addon

The requested target architecture removes internal addon-package loading as a mechanism. Retain one addon folder and one main TOC. Move or organize the seven sibling module sources beneath that folder, list every Lua/XML file in the main TOC, and load definitions in deterministic dependency order. Do not use `LoadOnDemand`, internal `LoadAddOn`, or separate packages to simulate lazy loading.

```text
GatherTimes/
  GatherTimes.toc
  Core/                 # namespace, module registry, events, config, migrations
  Shared/               # compatibility, data catalog, utilities, locale engine
  Modules/
    Gathering/           # detection, timers, learning, stats, imports, alerts
    Navigation/          # routes, pins, TomTom adapter
    HUD/                 # HUD, minimap, tracking, profiles, settings
    UI/                  # main frame, panels, bar, widgets, tooltips
    NameDisguise/        # current GatherTimes_Names
    MiniXP/              # current GatherTimes_XP
    Notifier/            # current GatherTimes_Notifier
    Whisper/             # current GatherTimes_Whisper
    EagleMap/            # current GatherTimes_Eagle
    SpotSharing/         # current GatherTimes_Share
    UnitTooltipTimer/    # current GTTips
  Locales/
  Libs/
  Media/
  Masks/
  Tests/
```

This is a destination plan, not a performed source reorganization. All current features have destinations in `FEATURE_PRESERVATION_CHECKLIST.md`.

Load all definitions through the TOC, then let an idempotent module registry call `Initialize` once and `Enable` only when the feature is active. Feature modules should own their events and processing; disabling should unregister their events, stop timers, hide or reuse frames, and clear transient references. For non-removable secure hooks, install a single guarded wrapper and make it a no-op while disabled. UI windows remain lazily constructed on first open. “Loaded” must not mean “continuously processing.”

Preserve `GatherTimesDB`, `GatherTimesHUNDB`, their key layouts, migrations, command names, options, UI behavior, and startup ordering. Keep the existing runtime safeguards around client-specific event registration and API availability. The eventual migration must validate settings and behavior on the actual 1.15.9 client before any old package TOCs are retired.

## Startup outline

1. The main TOC loads libraries, compatibility helpers, the shared namespace and module definitions.
2. The locale engine and locale tables load; the selected language is known after saved variables are available.
3. UI builders, gathering/navigation code, HUD definitions, and integrated feature definitions load in explicit order.
4. The central event frame receives `ADDON_LOADED` for GatherTimes and runs `GT.Startup()` once under a protected call.
5. Saved data is sanitized/migrated; required APIs and node data are checked; unused locale tables are released.
6. Window/HUD defaults are normalized, core UI is initialized, and active features are enabled. Feature-specific events begin only when needed.
7. Login/world events initialize delayed skill data and optional integrations; the timer refresh and active HUD update driver run as required.

See `INITIALIZATION_FLOW.md` for the detailed current and proposed lifecycle.

## Limits

No in-game profiling or runtime testing was performed for this documentation task. Event/API availability, combat lockdown behavior, map-coordinate correctness, secure-hook interactions, audio playback, and behavior under repeated zone/login transitions require validation in WoW Classic 1.15.9. The source checks include Lua 5.1 syntax, automated addon tests, XML parsing, and TOC source-path checks from the preceding audit; those results do not replace in-game verification.

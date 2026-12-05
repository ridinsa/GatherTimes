# Modularization Plan

## Constraints

- One `GatherTimes` addon folder and one main TOC.
- Every module’s code is listed and loaded normally by that TOC.
- Do not use `LoadOnDemand`, internal `LoadAddOn`, dynamic loading, or separate packages for lazy loading.
- Keep features dormant until enabled or invoked; lazy frame construction is still appropriate.
- Preserve commands, saved data, defaults, user interactions, localization, assets and external optional integrations.
- This file proposes a future change only; source is unchanged in the current phase.

## Proposed layout

```text
GatherTimes/
  GatherTimes.toc
  Bindings.xml
  Core/
    Bootstrap.lua
    Namespace.lua
    ModuleRegistry.lua
    Events.lua
    Config.lua
    Migrations.lua
    Diagnostics.lua
  Shared/
    Compat.lua
    Data.lua
    Util.lua
    Graphics.lua
    Localization/
  Modules/
    Gathering/{Init,Detection,Loot,Timers,Learning,Spawns,Groups,Stats,Skills,Alerts,Import,Auction}.lua
    Navigation/{Init,Routes,Pins,TomTom}.lua
    HUD/{Init,Core,Minimap,Overlay,Tracking,Profiles,Settings,Eagle}.lua
    UI/{Init,MainFrame,Panels,Widgets,MiniBar,BarDock,Tooltips}.lua
    NameDisguise/{Init,Engine,Settings}.lua
    MiniXP/{Init,Tracking,Goals,History}.lua
    Notifier/{Init,GuildPopup}.lua
    Whisper/{Init,Whisper}.lua
    SpotSharing/{Init,Share}.lua
    UnitTooltipTimer/{Init,Tooltip}.lua
  Locales/
  Libs/
  Media/
  Masks/
  Tests/
```

The suggested subfiles are organizational targets, not a mandate to split every current file. Keep a file intact if splitting it would create needless coupling; prioritize clear ownership and explicit load order.

## Main TOC ordering

1. Bundled libraries and compatibility primitives.
2. Namespace/constants/data and localization engine/data.
3. Configuration schema and migration/sanitizer.
4. Module registry and shared utilities.
5. Gathering data/logic, then navigation.
6. UI primitives and builders.
7. HUD core and its extensions.
8. Feature module definitions, all loaded normally.
9. Core startup/event dispatcher last among runtime definitions.
10. XML bindings as accepted by the client/TOC conventions.

Use the actual current dependencies to refine exact ordering; avoid cyclic top-level execution by modules registering callbacks/interfaces rather than immediately calling later modules.

## Module lifecycle and event ownership

Each module registers stable key, dependencies, configuration owner and interfaces. `Initialize` must be idempotent and cheap; it may create a reusable minimal frame but should not start background work by default. `Enable` registers narrowly scoped events and starts only required timers. `Disable` reverses those actions and restores modified game state. `Cleanup` clears transient state but never destroys saved data.

Core remains responsible for saved-data migrations, event payload compatibility, once-only startup and shared error reporting. Event owners handle subsystem logic. Store frame/timer handles so they can be unregistered/cancelled. Where an unremovable secure hook is required, install it once and check module state before any work.

## Lazy UI and feature gates

Keep all module definitions loaded, but:

- Build Settings, Help, Summary, sharing and name-disguise windows only at first open, then reuse.
- Do not scan units, update XP, refresh tooltips, animate popups or update the HUD when their owner feature is inactive.
- Register auction events only when auction scan is available/useful.
- Start the guild roster ticker only while notifier is enabled.
- Share import frame updates exist only during an import.
- Preserve countdown display refresh, but optimize its cadence only after profiling and regression tests.
- Keep UI hidden-state and event lifecycle separate; a hidden frame may still have an active script.

## Migration sequence

1. Freeze a source inventory and regression baseline; capture representative SavedVariables and module/UI behavior.
2. Introduce the registry/interface inside the current project without changing package loading, prove duplicate-init protection and dependency graph.
3. Move one optional source family at a time under `Modules`, preserve public `GT` entry points and add lifecycle wrappers.
4. Put every integrated source path in one TOC in verified order. Keep a temporary migration branch/copy of old package TOCs until tests confirm equivalence.
5. Replace `GT.LoadModule` semantics with feature activation (not physical loading), preserving `/gt module`, `/gt export`, `/gt import`, `/gt xp`, `/hun`, `/gttips` and saved switches. Document any necessary reload compatibility behavior.
6. Run syntax, automated, TOC, locale and static reference checks; test startup, enable/disable, repeated open/close, reload and combat in WoW Classic 1.15.9.
7. Only after acceptance, remove obsolete package metadata/folders in a separate reviewed change. Do not delete assets or saved fields without verified evidence.

## Risk controls and acceptance

The highest risks are changed TOC ordering, `GatherTimesAddon`/global access, duplicate command registration, hooks that cannot be detached, XP goal rendering when disabled, HUN saved-variable ownership, and changed event registration timing. Compare feature behavior against `FEATURE_PRESERVATION_CHECKLIST.md`; preserve defaults and key formats. Verify that disabled modules create no recurring CPU work, but do not claim memory unloading: WoW retains loaded Lua chunks.

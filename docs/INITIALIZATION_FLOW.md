# Initialization Flow

## Current flow

1. WoW reads `GatherTimes.toc` and loads bundled libraries first, followed by compatibility/core namespace and module registry.
2. Locale engine, all locale/help data, UI files, gathering/navigation logic and HUD files load in the explicit TOC order.
3. `Core\Events.lua` creates its event frame and registers core/gathering/HUD events; `Core\Privacy.lua` creates its login watcher.
4. `ADDON_LOADED` for other addons is forwarded to HUD; the GatherTimes event triggers `GT.Startup()` under `pcall`.
5. Startup validates/sanitizes `GatherTimesDB`, node catalog and required map APIs; failed startup marks `GT.ready=false` and reports the error.
6. Locale tables not in use are trimmed. Login server time is saved. `LoadWantedModules("early")` may load active Names, XP, Notifier or Whisper packages.
7. `_ui` defaults and ranges are normalized; skin is applied, old settings removed and session count incremented.
8. Main frame creation and `HUD.Init()` are attempted. The `hud` module stage then loads Eagle if its options/class allow it. UI restyle/refresh/font application follows.
9. On `PLAYER_ENTERING_WORLD`, the core forwards to HUD, warns about missing HBD, reapplies saved graphics, rechecks realm/Hardcore tag, restores session, schedules skill init and optional nearest TomTom update.
10. Runtime events route loot/detection, alerts, map invalidation, skill checks, zone actions and HUD updates. `PLAYER_LOGOUT` saves session, removes runtime frames/state, and retains intentional alert flags.
11. A one-second ticker calls `GT.RefreshTimers` when ready, using HUD performance step. HUD `OnUpdate` is attached only while HUD is active or tracking is being dragged.

Current optional package conditions and actual load mechanics are documented in `MODULES.md`. Code present in a LoD package is not loaded until Blizzard loads that addon; switching off an already-loaded package does not unload it.

## Proposed one-TOC flow

1. Main TOC loads every module’s definitions in deterministic order; no internal `LoadAddOn`, LoD metadata or dynamic file loading.
2. Definitions register module keys/dependencies and expose public interfaces without starting timers, scanning units or building full windows.
3. Bootstrap creates shared config/module registry and validates acyclic dependencies.
4. Core receives the addon-loaded event once, sanitizes SavedVariables and migrates schemas; startup failure is explicit and prevents half-initialized feature operation.
5. Initialize lightweight core and UI shell. Each module’s idempotent `Initialize` runs when its dependencies are ready, without enabling background work.
6. Registry computes each feature’s desired state from current SavedVariables and player/client capabilities; `Enable` only the needed modules.
7. Each enabled feature registers its own narrow event set and creates/reuses UI on demand. A feature disabled by the user unregisters events, stops timers, detaches update scripts and restores side effects.
8. World/zone/combat transitions are sent to relevant active modules only. Delayed tasks retain/cancel handles and check feature state before acting.
9. Logout saves owner data and removes transient frames/references; one-time initialization guards prevent duplicate state after reload.

## Initialization guarantees for the target

- Namespace/config definitions exist before any module body reads them.
- Public interfaces are registered before UI builders can invoke them.
- Module initialization is idempotent and dependency order is explicit.
- Module event/timer registrations have one owner and reversible handles.
- User data is migrated before any module writes new-format data.
- Missing optional integrations degrade safely and are visible in diagnostics.
- Opening/closing windows does not recreate duplicate frames or leave hidden update loops.

## Validation scenarios

Run first login, `/reload`, second character/realm, Hardcore state becoming available after initial load, open/close each panel repeatedly, toggle each feature repeatedly, enter/leave combat while bar/HUD active, change zones while auto-import/route is enabled, run import/export, and log out during active timers. Confirm no duplicate notifications, frames, events, or saved-state loss.

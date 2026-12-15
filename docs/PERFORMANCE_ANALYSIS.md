# Performance Analysis

## Evidence boundary

This is a source-based performance analysis, not a benchmark. No CPU/memory profiler was run in-game, so no numerical performance claim is made. Existing code includes some lifecycle gating; recommendations below preserve user-visible behavior and call for measurement before changing cadence.

## CPU work

| Work | Current behavior | Assessment |
|---|---|---|
| Timer refresh | One-second `C_Timer.NewTicker` in `Core\Events.lua`, calling `GT.RefreshTimers` when ready at selected HUD step. | Necessary for countdown/readiness. Profile with many saved spawns; optimize only with acceptance tests for countdown/alerts. |
| HUD update | Main event frame attaches `OnUpdate` only if HUD is active or tracking drag is active. | Good gating; ensure every state transition calls `GT.SyncHUDUpdate`. |
| Unit tooltip timer | `GTTips` checks at 0.1s accumulated intervals only while a world unit tooltip is active. | Scoped loop; verify watcher always hides on tooltip hide/invalid unit. |
| Name disguise | Event/secure-hook refreshes plus periodic safety refresh while enabled; no `OnUpdate` while disabled or standalone. | Keep event-first behavior; profile safety cadence and ensure it is not installed twice. |
| Mini XP | Module owns 2s and 3s tickers in addition to XP events. | Confirm each ticker is canceled or no-op when feature is disabled; avoid needless updates while bar is hidden if behavior allows. |
| Notifier roster | 60s roster ticker only while enabled, plus short-lived popup animation/timers. | Ticker starts and stops with the setting; the regression suite covers disabled startup, stop, and restart. |
| Share/GatherMate import | Coroutine stepped by frame update only while import running, then script removed. | Good bounded active-work pattern; test cancellation/error cleanup. |
| HBD pins | Bundled library owns map/minimap events/update machinery. | External library responsibility; do not duplicate update loops in GatherTimes. |
| Optional broker | 2s ticker only when broker display is loaded. | Low-frequency and conditional; verify no ticker if library/addon absent. |

## Memory and saved-data growth

- Spawn locations, timer arrays, learned samples, group data, sessions, zone yield and auction price caches persist across sessions. Sanitizers validate many structures; `MigrateRealm` drops parked timers older than six hours.
- Spawn IDs and transition counts are pruned through `GT.PruneSpotRefs`; group/transition tables are trimmed and validated.
- Locale engine drops unused language and help tables after startup, reducing retained text data.
- Main panels are constructed on demand and reused; do not recreate on every show/hide.
- Per-node text frames are cleared from timer records on logout/cleanup. Ensure world-map/minimap frame references are removed when nodes expire or are deleted.
- Runtime closures and module functions remain in memory once the TOC loads them. WoW does not generally unload arbitrary Lua modules; the new design should reduce work, not claim code-memory unloading.
- Do not introduce forced garbage collection. Avoid broad SavedVariables rewrites or repeated full-table serialization during active gameplay.

## Recommended measurement plan

1. Establish idle CPU/memory and active gathering baselines on WoW Classic 1.15.9 with only core features.
2. Repeat with HUD, XP, name disguise, notifier, whisper, and tooltip timer individually enabled.
3. Measure route/group calculation with representative small and large spawn datasets.
4. Inspect update scripts/ticker handles while windows are hidden, features disabled, and after repeated toggles.
5. Capture memory and SavedVariables size before/after long sessions, imports and repeated zone changes.
6. Change only one cadence/cache strategy at a time and run `FEATURE_PRESERVATION_CHECKLIST.md`.

## Safe optimization priorities

1. Keep event-driven work and conditional update scripts; eliminate duplicate event/timer registration.
2. Avoid repeated map/unit/API lookup in the same refresh pass when existing caches are valid.
3. Refresh only changed rows/labels when measurements show full UI refresh is expensive.
4. Bound any newly introduced history/cache and preserve existing migration semantics.
5. Do not throttle events that determine loot attribution, ready alerts, combat-safe frame operations or saved session correctness without a regression test.

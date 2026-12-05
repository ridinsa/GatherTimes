# Feature Preservation Checklist

Use this checklist as the regression gate for a future modularization. Check each item against current behavior and saved settings before accepting a move.

## Core and saved data

- [ ] Keep `/gt`, `/gathertimes`, and `/gthud` aliases and all existing subcommands.
- [ ] Preserve `GatherTimesAddon` namespace global and `GatherTimes` main-frame global distinction.
- [ ] Preserve account-wide `GatherTimesDB` and `GatherTimesHUNDB` declarations.
- [ ] Preserve `_cfg`, `_ui`, `hud`, `_char`, timer arrays, `_spawns`, `_spawnNext`, `_otherRealms`, `_session`, `_zoneYield`, `ahPrices`, module switches and unknown-key retention.
- [ ] Preserve DB version migration, realm/Hardcore partitioning, character key normalization and timer alert marker semantics.
- [ ] Preserve defaults, numeric clamps, migration behavior, localization selection and post-reload language application.
- [ ] Preserve error reporting, debug report, profiler, stats/yield/competition commands and `/gt module` status/toggle behavior.

## Gathering and navigation

- [ ] Keep supported herb/ore catalog, timers, timer readiness, loot/chat attribution and gather-cast association.
- [ ] Keep empty/taken node detection, learning modes, learned duration samples, spot notes and spawn IDs.
- [ ] Keep pins, text labels, map/minimap behavior, filters and item tooltips.
- [ ] Keep group counts, group membership, next-spot data, route optimization filters and route drawing.
- [ ] Keep alert styles, sounds, range/per-node controls, low-health/maintenance alerts and zone-clear option.
- [ ] Keep GatherMate2 manual/automatic import, coroutine behavior and data validation.
- [ ] Keep text export/import formats and validation; preserve share commands/dialogs.
- [ ] Keep session stats, zone yield and competition state/report/reset.
- [ ] Keep skill ETA, auction scan, item info and TomTom integration/absence fallback.

## UI, HUD and optional features

- [ ] Keep main frame, minimap button, five primary panels, all panel builders, close/toggle behavior and lazy frame reuse.
- [ ] Keep minimized paged bar and group view, item/chip options, urgency, XP, ping/layer/durability fields, fade and bar docking.
- [ ] Keep all HUD map/ring/tracking/overlay/hover/profile/settings behaviors, slash commands and keybindings.
- [ ] Keep Eagle Eye/Far Sight/Mind Vision behavior and class/feature gating.
- [ ] Keep Random Name player/pet/level/group-name options, chat/tooltip/nameplate/bag behavior, `/hun`, CVar restoration and `GatherTimesHUNDB` layout.
- [ ] Keep XP/pet tracking, rates, goals, history, alerts, battle estimates and `/gt xp` interface.
- [ ] Keep guild/friend popup and voice/sound selection.
- [ ] Keep whisper event behavior, sound selection/preview and standalone “Whisper Sound” interoperability.
- [ ] Keep GTTips delay, owner filtering, `/gttips` command and shared `tipSecs` setting.
- [ ] Keep graphics options and restoration behavior, locale fonts, UI skins, sounds and all masks/assets.

## Lifecycle and integration

- [ ] One main TOC lists every integrated Lua/XML source; no internal Load-on-Demand or `LoadAddOn`.
- [ ] Modules are defined/available after main addon load but do no recurring work unless enabled or required.
- [ ] Repeated Initialize/Enable/Disable calls do not duplicate events, tickers, frames, hooks or callbacks.
- [ ] Disable stops timers/update scripts and restores externally modified state; secure hooks become inert.
- [ ] Re-enable works without `/reload` where safely possible; irreversible hook changes are documented.
- [ ] Test absent HBD, TomTom, GatherMate2/Data, AceAddon, GTMouse and Whisper Sound.
- [ ] Test login, `/reload`, repeated open/close, combat enter/leave, zone transitions, death/ghost and different characters/realms.
- [ ] Verify user-visible text/layout, SavedVariables compatibility and addon error log against pre-change baseline.

## Required validation evidence

- [ ] Lua 5.1 syntax check for every Lua file.
- [ ] Existing and new focused tests pass.
- [ ] XML parses and every TOC source path exists.
- [ ] In-game smoke test on WoW Classic 1.15.9.
- [ ] CPU sampling while idle/active and with optional features disabled/enabled.
- [ ] No SavedVariables key loss on upgrade, downgrade simulation, realm change or Hardcore login.
- [ ] Review test results for every item above; mark untested behavior explicitly rather than assuming success.

# SavedVariables and Configuration

## TOC declarations

The main TOC declares account-wide `GatherTimesDB` and `GatherTimesHUNDB`. No TOC declares `SavedVariablesPerCharacter`. The seven sibling TOCs depend on GatherTimes and do not declare their own variables. Runtime state uses character/realm keys inside the account-wide tables.

## `GatherTimesDB` structure

| Key | Purpose / readers and writers |
|---|---|
| `_cfg` | Shared settings and node maps: enable/timer/color/sound/learning/alert settings, UI and route options, locale, graphics, XP and module settings. Initialized, normalized and cleaned by `Core\Config.lua`; many modules own subsets. |
| `_char["Name-Realm"]` | Per-character settings accessed via `GT.CharGet/CharSet`; key is character name plus realm (Hardcore realm tagging migration may normalize saved character keys). |
| `_otherRealms[realm][nodeKey]` | Parked timer data from other realms/game modes. Restored by realm migration when matching realm logs in. |
| `[nodeKey]` | Active timer arrays for supported node types. Entries carry mapID/x/y/time plus optional realm, spawn ID, quantity, learned/alert state. |
| `_dbVersion` | Saved layout migration stamp; current config file defines layout version 3. |
| `_spawns[nodeKey]` | Persistent spawn records with globally allocated `sid`, map position, hits/misses/last/loot time, note, and optional `nexts` transition map. |
| `_spawnNext` | Next spawn ID allocator. |
| `_session[characterKey]` | Session counts, other items and elapsed time for restoring current gathering session. |
| `_zoneYield` | Zone/item yield counters. Sanitized by Stats helper. |
| `ahPrices[realm]` | Auction scan timestamp and item prices; cache data is validated on load. |
| `privacyNamesPrev` | Temporary integration handoff for remembering/restoring prior privacy/name-module enabled state. |
| `_ui` | Main-window state: selected filter/item, position, scales, skin, minimized/bar/docking settings and optional module switches. Initialized by Events/Core. |
| `hud` | HUD configuration, profile data and per-character HUD state; owned by `HUDProfiles.lua` and HUD settings. |
| Unknown top-level keys | Deliberately retained by sanitizer for downgrade/newer-version compatibility. |

Top-level node keys are data-driven by `Core\Data.lua` and should not be hard-coded as an exhaustive list in a migration. Settings tables include item-keyed `enabled`, `timers`, `colors`, `sounds`, `learn`, `learnZone`; zone-keyed `compete`; string-keyed group caches; and character-keyed XP goal/history state.

## `GatherTimesHUNDB`

Owned by Random Name. It stores disguise enabled/group-name switches, bag-title and target-of-target behavior, fake player/pet names, fake levels and maximum level, migration marker, and saved CVar values as needed. Preserve keys and migration behavior. It is account-wide by TOC declaration even where the UI applies state to the current player.

## Defaults and migrations

`Core\Config.lua` initializes defaults in place and clamps/normalizes numeric values. Examples include `lang=enUS`, `autoLearn=false`, `detectEmpty=true`, screen alerts enabled, default route and minimap settings, tooltip delay default 1s, and capped alert/font/group parameters. Use the actual config file as authority; this document does not reproduce every slider boundary.

`CleanSavedKeys` removes named obsolete settings and malformed known data, but intentionally preserves unknown top-level and unknown node-type state. Realm migration partitions timer records by realm and Hardcore mode. Cleanup also validates sample lists, group references, spawn IDs, zone yields, sessions and auction price caches. Preserve data on downgrades; do not replace validation with “drop all unknown keys.”

## Current module-owned config families

- `_cfg`: core gathering, UI/display, alerts, map/navigation, stats/competition, graphics, sessions, XP, notification and module-related options.
- `_ui`: main-window layout/state and `modules` enable switches.
- `hud`: HUD geometry, modes, profiles, tracking and per-character HUD settings.
- `GatherTimesHUNDB`: Random Name feature settings.
- `GatherTimesDB._cfg.xpGoal` and related XP structures: Mini XP goal/session/history state.
- `GatherTimesDB._cfg.tipSecs`: GTTips delay; there is no separate `GTTipsDB` in the TOC/source inspected.

## Runtime-only state and caches

The addon also builds runtime lookup tables such as `GT.spawns`, `spawnBySid`, timer-to-frame references, HUD unit lists, item info, route state, sound throttles and event/feature state. Logout cleanup removes transient per-node frame/distance/group fields while deliberately retaining alert markers required to avoid repeat alerts after quick relog/reload.

## Preservation rules

Do not rename SavedVariables, shift account-wide data to per-character storage, remove unknown keys, change character key separators, or reset defaults without approval. Any future schema work must include backup-compatible migration tests and be validated using a copy of representative saved data. No live SavedVariables file was read as part of this source audit.

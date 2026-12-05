# Function Reference

## How to read this reference

The suite contains many local helpers, UI callbacks, and anonymous event handlers. Exact call graphs are partly dynamic (WoW dispatch, `SlashCmdList`, frame scripts, addon globals and callbacks), so “called by” below identifies the statically visible entry mechanism rather than claiming a complete runtime graph. Public functions are generally those attached to `GT`, `HUD`, `XP`, or an intentional WoW global. Most local helpers are private to the listed file and should move with that file unless their callers are first migrated.

## Core and persistence

| Function / API | Source | Purpose; called by | Dependencies / side effects |
|---|---|---|---|
| `GT.cfg`, `GT.CharGet`, `GT.CharSet` | `Core\Config.lua` | Read shared config / read-write character option; called by UI and modules. | `GatherTimesDB._cfg`, `_char`, character/realm APIs. Preserve key format. |
| `GT.SanitizeDB`, `GT.CleanSavedKeys`, `GT.MigrateRealm`, `GT.RecheckRealm`, `GT.PruneSpotRefs` | `Core\Config.lua` | Validate/migrate saved data, realm-partition timer records and remove dangling spawn references; startup/world event. | Mutates `GatherTimesDB`; layout version 3. |
| `GT.IsEnabled`, `GT.IsShown`, `GT.ViewMode`, `GT.Col`, `GT.CanReadyAlert`, `GT.PlayHerbSound` | `Core\Config.lua` | Tracking/display/alert policy and sound selection; called by gathering/UI. | `_cfg`, node catalog, distance/sound APIs. |
| `GT.Startup`, `GT.SyncHUDUpdate`, `GT.ClearFrames` | `Core\Events.lua` | Startup, active HUD driver synchronization, per-node frame cleanup. | `ADDON_LOADED`, `PLAYER_LOGOUT`, HUD/UI/timers; protected calls report errors. |
| `GT.ModuleEnabled`, `GT.ModuleWanted`, `GT.ModuleLoaded`, `GT.ModuleDiagnostics`, `GT.LoadModule`, `GT.LoadWantedModules`, `GT.OpenShare`, `GT.SetModuleEnabled`, `GT.ModulesSlash` | `Core\Modules.lua` | Current LoD package selection/loading and `/gt module`; called by startup, slash commands, settings. | `C_AddOns`/`LoadAddOn`, optional folder names, `_ui.modules`. Target blueprint replaces physical loading but preserves behavior. |
| `GT.WhisperSoundList`, `GT.WhisperSoundName`, `GT.PlayWhisperSound` | `Core\Modules.lua` | Sound options, saved selection, playback/preview. | Shared media and WoW sound API. |
| `GT.TR`, `GT.TRF`, `GT.IsLang`, `GT.Lang`, `GT.TextLang`, `GT.TrimLocales`, `GT.FontFile`, `GT.FontSize`, `GT.ApplyLangFont`, `GT.LocaleAudit` | `Locales\Locales.lua` | Translation lookup, format validation, font selection/application and locale audit. | Language tables, config and frame tree. |
| `GT.WarnMissingLibs` and helper diagnostics | `Core\Util.lua`, `Core\Report.lua` | Warn/report optional libraries and installed addon state. | LibStub, HereBeDragons and optional addon metadata. |
| `GT.ShowDebugReport` and report helpers | `Core\Report.lua` | Builds a copyable diagnostic report; slash/Tools UI. | Runtime state, addon/library probes. |
| `GT.Gfx.*` | `Core\Graphics.lua` | Applies/restores graphics settings and reports current choices. | Saved backups and client CVars; should preserve user state. |
| `GT` namespace and `/gt`, `/gathertimes`, `/gthud` handlers | `Core\Core.lua` | Public addon identity, defaults and main slash dispatch. | UI/HUD/module interfaces; these command aliases are compatibility-sensitive. |

## Gathering and navigation

| Function group | Source | Purpose / entry path | Inputs, side effects and dependencies |
|---|---|---|---|
| Node catalog and `GT.nodes`, `GT.order` | `Core\Data.lua`, `Locales\Nodes.lua` | Defines resource types and localized labels; loaded before config/timer logic. | Node IDs, defaults, category ordering. |
| Loot parsing/handling (`GT.ParseLootChat`, `GT.HandleItem`, cast/loot context helpers) | `Gathering\Loot.lua`, `Core\Events.lua` | Normalize loot chat/window and gather attempt signals into recognized item events. | Event payloads, item links/IDs, inventory/loot APIs; updates timers, spawn learning and stats. |
| Detection helpers and `GT` detection callbacks | `Gathering\Detect.lua`, `ItemInfo.lua` | Match observed game text/items to supported nodes. | Locale strings, node/item catalog and cached item information. |
| Timer/spawn lifecycle (`GT.RefreshTimers`, registration/removal helpers, timer profiling) | `Gathering\Timers.lua`, `Spawns.lua` | Advance timer states, register observed coordinates, manage spawn IDs and display-ready state. | Server time, map positions, SavedVariables, map pin/text frame cleanup. |
| Learning/group helpers (`GT.Learn*`, group lookup/rebuild/pruning) | `Gathering\Learn.lua`, `Groups.lua`, `Spawns.lua` | Learn respawn samples, node group membership and next-spot probabilities. | `_cfg.learn`, `learnZone`, `groupCounts`, `groupStore`, `spawns`; sanitization limits data. |
| Alert API (`GT.FireReadyAlert`, `GT.FireReadySound`, maintenance/health handlers) | `Gathering\Alerts.lua` | Render timed notices, play sounds and apply alert policies. | Config, UI frames, health/system events and timer driver. |
| Map/minimap text and pin routines | `Gathering\TextTimers.lua`, `Navigation\Pins.lua` | Create/update/remove text labels and map pins for timers/spawns. | HBD and map canvas; functions reuse per-node frame references. |
| Route and TomTom methods (`GT.UI.RouteOptimizer`, route/waypoint functions) | `Navigation\Route.lua`, `TomTom.lua` | Select eligible route targets and manage external waypoints. | Timer/spawn groups, map API, optional TomTom. |
| `GT.SaveSession`, `GT.RestoreSession`, stats formatting and zone-yield functions | `Gathering\Stats.lua` | Persist/restore session counts and elapsed time; generate stats/yield summaries. | `_session`, `_zoneYield`, character/zone keys. |
| Competition API / `GT.CompetitionSlash` | `Gathering\Competition.lua`, `Core\Core.lua` | Track/find zone competition and expose alert/reset/report commands. | Zone-change and world-entry events; `_cfg.compete`. |
| `GT.InitSkillEta`, `GT.CheckSkillEta` and skill helpers | `Gathering\SkillEta.lua`, `Skills.lua` | Calculate gathering-skill ETA/availability from skill events and delayed login state. | Skill APIs; `SKILL_LINES_CHANGED`, `CHAT_MSG_SKILL`. |
| `GT.ImportGatherMate2`, `GT.AutoImportGatherMate2` | `Gathering\Import.lua` | Import known GatherMate nodes, optionally once per zone/session. | AceAddon/GatherMate2/GatherMate2_Data; coroutine runner, saved spawn data. |
| Auction scan helpers | `Gathering\AuctionScan.lua` | Add scan control to Auction UI and cache prices. | Auction house events/APIs; realm-keyed `ahPrices`. |

## UI and HUD entry points

| Function group | Source | Purpose / called by | Notes |
|---|---|---|---|
| Main frame methods (`GT:CreateMainFrame`, `GT:ShowPanel`, `GT:HidePanels`, minimize/toggle methods) | `UI\MainFrame.lua`, `Panels.lua` | Main buttons, slash command and panel controls. | Frames and settings in `_ui`; construction is reused/lazy per panel. |
| Panel builders registered as `GT.panelBuilders.<name>` | `UI\Panels\Panel*.lua` | Build Timers, Nodes, Nav, Timing, Settings, Minimize, Help and Summary content. | Builder callbacks bind to config and module APIs; lazy panel construction. |
| `GT.UpdateMiniBar` and bar/group/fade/dock helpers | `UI\MiniBar.lua`, `BarDock.lua` | Refresh compact timer/chip UI and dock related game frames. | `_ui`, `_cfg`, active timer data and WoW layout/combat APIs. |
| Widget/style/skin/tooltip helpers | `UI\Widgets.lua`, `Style.lua`, `Skin.lua`, `Tip.lua`, `TooltipSkin.lua`, `Dropdown.lua` | Shared UI construction and presentation. | WoW widget APIs and current locale/font. Move with shared UI layer. |
| `HUD.*` methods (`Init`, `OnEvent`, `OnUpdate`, `IsActive`, settings/set/profile/tracking methods) | `HUD\HUD.lua`, `HUD*.lua` | Core events, HUD UI, slash and binding actions. | `GatherTimesDB.hud`, player/map APIs and `GT.SyncHUDUpdate`; update loop is gated by active/dragging state. |
| `HUD.Eagle*` methods | `GatherTimes_Eagle\HUDEagle.lua` | Eagle/remote-view detection, preview, zoom and size behavior. | HUD state, spell/aura APIs and HUD update path. |

## Optional-package APIs

| Function / API | Source | Purpose and callers |
|---|---|---|
| `GT:ShowNameDisguiseFrame`, Name API methods (`Apply`, `IsEnabled`, `SetGroupNames`, `GetDB`, `AddListener`, etc.) | `GatherTimes_Names\NameDisguiseFrame.lua`, `HideUnitNames.lua` | Main-frame button/settings, hooks, `/hun`; affects text regions, tooltip/chat and optional bag UI. |
| XP goal/history and bar methods (`XP.GoalBoxText`, `XP.UpdateGoalBar`, `XP.LineText`, `XP.ShowTip`, `XP.SetOn`, `XP.Reset`, `XP.Slash`) | `GatherTimes_XP\MiniXP.lua` | Mini-bar, goal/settings panel and `/gt xp`; uses XP events and saved history. |
| `GT.ShowGuildPopup`, `GT.OnGuildOnlineMessage`, guild voice/roster helpers | `GatherTimes_Notifier\GuildPopup.lua`, `Core\Events.lua` | Friend/guild notifications bridged from system messages/roster state. |
| `GT.ExportSpots`, `GT.ParseSpotText`, `GT.ImportSpots`, `GT.ImportSpotsReport`, `GT.ShowExportSpots`, `GT.ShowImportSpots` | `GatherTimes_Share\Share.lua` | Settings/slash UI and import coroutine. |
| `GT` tooltip timer slash handler | `GTTips\GTTips.lua` | `OnTooltipSetUnit`, `OnHide`, `/gttips`; exposes delay in shared config. |
| Whisper event callback | `GatherTimes_Whisper\Whisper.lua` | `CHAT_MSG_WHISPER` and optional `CHAT_MSG_BN_WHISPER`; calls shared sound API. |

## Callers, side effects and move-safety

Functions attached to `GT`/`HUD`/`XP` are cross-file interfaces; move them only with call-site updates or stable compatibility wrappers. Local functions in the source files above are generally private implementation details. WoW callbacks are invoked by registered events, frame scripts, timers, secure hooks or slash registries; those edges are not ordinary Lua call sites. Before moving a function, search for both direct symbol references and string/global registrations, then test startup order and module toggles.

This reference prioritizes stable public interfaces and function families rather than reproducing every local closure in every UI builder. `FILE_INVENTORY.md` and the source files are the authoritative location index; unresolved call relationships require IDE/static call-graph tooling or runtime tracing.

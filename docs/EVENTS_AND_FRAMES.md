# Events, Frames, Hooks and Timers

## Event inventory

Events listed below are statically registered or dispatched in the inspected source. Some registrations are attempted under `pcall` because events vary by client. Several event handlers are anonymous closures; they are identified by their owning frame/module.

| Event(s) | Owner | Purpose / conditions |
|---|---|---|
| `ADDON_LOADED` | `Core\Events.lua` core frame | Runs `GT.Startup()` for GatherTimes; other addon loads are forwarded to HUD for minimap-button rescans. |
| `CHAT_MSG_LOOT`, `LOOT_OPENED`, `LOOT_CLOSED`, `UNIT_SPELLCAST_SENT` (player) | Core frame | Loot item recognition, loot-context tracking and gather-attempt association. |
| `UI_ERROR_MESSAGE`, `CHAT_MSG_SYSTEM` | Core frame | Normalize game/error text, detect maintenance messages and forward friend/guild presence text. |
| `PLAYER_ENTERING_WORLD`, `PLAYER_LOGOUT` | Core frame | Realm recheck, session restore/save, HUD lifecycle, library warning, graphics reapply and runtime-frame cleanup. |
| `UNIT_HEALTH` (player where `RegisterUnitEvent` is supported) | Core frame | Low-health alert checks; falls back to general event registration if needed. |
| `MINIMAP_UPDATE_TRACKING`, `PLAYER_MOUNT_DISPLAY_CHANGED`, `PLAYER_REGEN_DISABLED`, `PLAYER_REGEN_ENABLED`, `PLAYER_UPDATE_RESTING` | Core frame → HUD | HUD tracking/ring state, combat/resting changes and navigation cleanup. |
| `ZONE_CHANGED`, `ZONE_CHANGED_INDOORS`, `ZONE_CHANGED_NEW_AREA` | Core frame → HUD/gathering | Invalidate spawn pins/unit lists, optional zone timer clear/import, city waypoint cleanup and HUD update. |
| `PLAYER_TARGET_CHANGED`, `PLAYER_FOCUS_CHANGED`, `GROUP_ROSTER_UPDATE`, `NAME_PLATE_UNIT_ADDED`, `NAME_PLATE_UNIT_REMOVED`, `UPDATE_MOUSEOVER_UNIT` | Core frame → HUD | Invalidate cached unit/marker list. |
| `UNIT_AURA`, `UNIT_SPELLCAST_CHANNEL_START`, `UNIT_SPELLCAST_CHANNEL_STOP`, `UNIT_SPELLCAST_SUCCEEDED`, `UNIT_SPELLCAST_INTERRUPTED` (player) | Core frame → HUD/Eagle | Aura, spell/channel and remote-view changes. |
| `SKILL_LINES_CHANGED`, `CHAT_MSG_SKILL` | Core frame | Skill ETA updates; registration is defensive on builds that omit an event. |
| `AUCTION_HOUSE_SHOW`, `AUCTION_HOUSE_CLOSED`, `AUCTION_ITEM_LIST_UPDATE`, `AUCTION_HOUSE_BROWSE_RESULTS_UPDATED`, `AUCTION_HOUSE_BROWSE_RESULTS_ADDED`, `REPLICATE_ITEM_LIST_UPDATE` | `Gathering\AuctionScan.lua` frame | Add/drive/stop auction scan UI and cached pricing. Browse results drive the browse scan; the other two drive the older full-scan modes. |
| `PLAYER_ENTERING_WORLD`, `ZONE_CHANGED_NEW_AREA` | `Gathering\Competition.lua` frame | Initialize/roll zone competition tracking. |
| `PLAYER_TARGET_CHANGED`, `UPDATE_MOUSEOVER_UNIT`, `PLAYER_ENTERING_WORLD`, `ZONE_CHANGED_NEW_AREA` | `UI\MiniBar.lua` layer frame | Refresh layer-related minimized-bar data. |
| `PLAYER_REGEN_ENABLED`, `PLAYER_LOGOUT`, `DISPLAY_SIZE_CHANGED` | `UI\BarDock.lua` frame | Safe bar-dock restoration/position synchronization. |
| `PLAYER_LOGIN` | `Core\Privacy.lua` frame | Deferred integration check/registration for privacy/name helper. |
| `PLAYER_LOGIN` | `Core\Broker.lua` frame | Register/update optional broker display only when the display library is available. |
| `CHAT_MSG_WHISPER`, `CHAT_MSG_BN_WHISPER` (attempted) | `GatherTimes_Whisper\Whisper.lua` | Play configured sound; Battle.net event may not exist on some clients. |
| `PLAYER_XP_UPDATE`, `PLAYER_LEVEL_UP`, pet XP/level/battle events and related XP events | `GatherTimes_XP\MiniXP.lua` event frame | Update XP rates/goals/history and pet/battle tracking; exact registered set is source-specific and client-sensitive. |
| Name/character/UI events in `GatherTimes_Names\HideUnitNames.lua` | Name module event frame | Refresh disguised text/levels and synchronize combat, character, group, nameplate and bag-title state. Registrations are individually guarded. |
| HBD zone/world events | Bundled `HereBeDragons-2.0.lua` frame | Track zone/map coordinate context for map-position helpers. |
| `CVAR_UPDATE`, `MINIMAP_UPDATE_ZOOM`, `PLAYER_LOGIN`, `PLAYER_ENTERING_WORLD` | Bundled HBD Pins update frame | Refresh minimap/world-map pin transforms. |

The broad list of XP and name-module events above intentionally describes the owning subsystem rather than asserting an exhaustive event-argument contract. Verify exact client event arguments against the target client.

## Frames and UI objects

| Frame family | Creation / parent | Scripts or responsibility |
|---|---|---|
| Core event frame | `Core\Events.lua`, unnamed | Registers core and HUD-related events, dispatches handlers, and hosts a conditionally attached HUD `OnUpdate`. |
| Main window and minimap button | `UI\MainFrame.lua`, UIParent/Minimap | Main controls, title/zone, item filter, panel buttons, minimize and addon integrations. |
| Panel frames | `UI\Panels.lua`, children of main frame | One panel per registered builder; built on first open, hidden/reused when closed. |
| Table/list/widget frames | `MainTable.lua`, `Widgets.lua`, `Dropdown.lua`, panel builders | Timer rows, node/spawn rows, sliders, menus, edit boxes and scroll areas. Primarily event/click driven. |
| Minimized bar and group view | `UI\MiniBar.lua` | Timer chips, page/group frames, XP line, pings/layer/durability readouts and pointer controls. Some display elements use narrow event drivers. |
| Bar dock frame | `UI\BarDock.lua` | Adjusts top-frame positioning and reconciles protected changes after combat. |
| Alert frames | `Gathering\Alerts.lua` | Text/banner/toast/flash and health/maintenance presentation; temporary visible state. |
| Minimap/world-map timer labels and spawn pins | `Gathering\TextTimers.lua`, `Navigation\Pins.lua`, HBD Pins | Per-node labels/pins reused and cleared by `GT.ClearFrames`; attached to map/minimap. |
| Route pin | `Navigation\Route.lua` | World-map canvas route target/line. |
| HUD frames | `HUD\HUD*.lua` | Full-screen/map overlay, rings, unit hover marker, tracking menu/button, key watcher and auto-gather state. HUD update script is gated by `GT.SyncHUDUpdate`. |
| Auction scan frame/button/runner | `Gathering\AuctionScan.lua` | Auction UI button and scan event/coroutine driver. |
| Import runner | `Gathering\Import.lua` | Frame-based coroutine stepping for large imports; work stops when coroutine finishes. |
| Privacy/name frames | `Core\Privacy.lua`, name module | Deferred optional integration and event/safety refresh frame. |
| Name-disguise settings window | `GatherTimes_Names\NameDisguiseFrame.lua` | Lazily shown settings window; reuses frame and attaches OnShow/OnHide behavior. |
| Guild popup | `GatherTimes_Notifier\GuildPopup.lua` | Popup animation/update frame and delayed show/hide callbacks. |
| Tooltip timer watcher | `GTTips\GTTips.lua` | Hidden unless matching unit tooltip is shown; 0.1s elapsed accumulator while active. |
| Whisper frame | `GatherTimes_Whisper\Whisper.lua` | Whisper event receiver; event-only. |
| Eagle map state | `GatherTimes_Eagle\HUDEagle.lua` | Extends HUD behavior; no independent always-on frame established by static inspection. |
| Share import driver | `GatherTimes_Share\Share.lua` | Temporary frame `OnUpdate` stepping parser/import coroutine; removes its script at completion. |
| Bundled library frames | `Libs\HereBeDragons\*.lua` | Library-managed zone events and map pin update loop. |

Frames are often created dynamically by builders; exact anonymous frame counts depend on opened panels, loaded optional packages, map pin data and user settings. See `FILE_INVENTORY.md` for every construction source.

## Timers and update loops

| Driver | Cadence / activation | Work and lifecycle |
|---|---|---|
| Core timer ticker | `C_Timer.NewTicker(1, ...)` in `Core\Events.lua` | Accumulates seconds and calls `GT.RefreshTimers` at HUD-selected performance step when core startup succeeded. It is the central countdown/ready-state refresh. |
| HUD `OnUpdate` | Attached only while HUD active or tracking drag is active | Calls `HUD.OnUpdate`; detached by `GT.SyncHUDUpdate` when inactive. Errors are reported once until a successful update. |
| Name disguise safety refresh | `OnUpdate` assigned only while enabled and not standalone, plus event/hook refreshes | Safety net for text/UI regions; source comments explicitly avoid an idle loop while disabled. |
| Unit tooltip watcher | 0.1s threshold, only while unit tooltip is shown | Checks same GUID / cursor departure and hides after `tipSecs`. |
| XP tickers | 2s and 3s in MiniXP module | Update rates/goal-related state while that optional code is loaded; profile exact work and disabled behavior before redesign. |
| Guild roster ticker | 60s only while the notifier setting is enabled and roster APIs exist | Starts with the notifier, is cancelled when the setting is disabled, and rechecks the setting before delayed startup; popup animations and hides use short `C_Timer.After` callbacks. |
| Import coroutines | Frame `OnUpdate` only while import is active | Yields during large imports and removes update script on completion/error. |
| Name/bag refresh delays | `C_Timer.After` on UI changes and selected delayed searches | One-shot retries for frame/bag discovery and text refresh; do not form permanent polling. |
| Core login delays | 4s skill init; 3s auto-nearest waypoint; short one-shots | Allow client skill/bag/map state to settle before optional initialization. |
| Broker ticker | 2s only when broker display is loaded | Refreshes broker text. |
| HBD update machinery | Library-owned timer/update | Maintains map and minimap pin coordinate transformations. |

## Hooks and callbacks

- Name disguise uses `hooksecurefunc` and `HookScript` for character/nameplate/tooltip/bag UI updates. WoW secure hooks are not generally removable; callbacks must remain guarded and restoration must be tested.
- `GTTips` hooks `GameTooltip.OnTooltipSetUnit` and `OnHide`; its callback filters tooltip owner to world unit tooltips and leaves GatherTimes-owned marker tooltips alone.
- UI controls bind `OnClick`, `OnShow`, `OnHide`, `OnEnter`, `OnLeave`, text-change and key handlers. These are local frame callbacks, not global event registrations.
- Notifier and import callbacks use short one-shot timers; route and UI actions invoke TomTom under protected calls.

## Lifecycle concerns

Recheck that disable paths detach feature-owned scripts, stop tickers if supported, unregister events and restore side effects. Existing design sometimes intentionally relies on reload for fully stopping loaded code. The proposed architecture should track each event/timer handle, make `Enable`/`Disable` idempotent, and keep permanent shared hooks inert when their feature is off.

# File Inventory

The installed suite contains 219 files across 12 addon folders: 141 Lua, 12 TOC, 3 XML, 22 OGG, 16 TGA, 21 Markdown and 4 extensionless LICENSE files. Purposes are inferred from filenames, TOC order and source. No addon folder or asset was removed during this cleanup.

## Main addon source

| File(s) | Type | Purpose / module | Dependencies |
|---|---|---|---|
| `GatherTimes\GatherTimes.toc` | TOC | Main client metadata, SavedVariables, optional dependency declarations and ordered file list. | WoW addon loader. |
| `GatherTimes\Bindings.xml` | XML | HUD/Eagle keyboard bindings. | HUD slash/actions and WoW binding loader. |
| `GatherTimes\CHANGELOG.md`, `GatherTimes\LICENSE` | Markdown, license | Release history and project license. | None. |
| `GatherTimes\Core\Compat.lua`, `Core\Core.lua`, `Core\Modules.lua`, `Core\Events.lua`, `Core\Privacy.lua` | Lua | Compatibility helpers, namespace/slash commands, module registry, startup/event dispatcher, privacy integration. | WoW APIs; optional sibling packages in current architecture. |
| `GatherTimes\Core\Config.lua`, `Core\Data.lua`, `Core\Util.lua`, `Core\Graphics.lua`, `Core\Report.lua`, `Core\Broker.lua` | Lua | Defaults/sanitization/migrations, node data, utilities, graphics options, diagnostics, optional broker display. | SavedVariables, libraries, client APIs. |
| `GatherTimes\Gathering\Alerts.lua`, `AuctionScan.lua`, `Competition.lua`, `Detect.lua`, `Groups.lua`, `Import.lua`, `ItemInfo.lua`, `Learn.lua`, `Loot.lua`, `SkillEta.lua`, `Skills.lua`, `Spawns.lua`, `Stats.lua`, `TextTimers.lua`, `Timers.lua` | Lua | Gathering detection, alerts, auctions, competition, group/spawn learning, import, item mapping, loot, skill ETA, stats, map labels and timers. | Core/data; optional GatherMate2/Auction APIs/HBD. |
| `GatherTimes\Navigation\Pins.lua`, `Navigation\Route.lua`, `Navigation\TomTom.lua` | Lua | Map/minimap spawn pins, route optimizer and TomTom adapter. | Gathering state, HBD, optional TomTom. |
| `GatherTimes\HUD\HUD.lua`, `HUDApply.lua`, `HUDAutoGather.lua`, `HUDConfig.lua`, `HUDFrames.lua`, `HUDLifecycle.lua`, `HUDMinimap.lua`, `HUDOverlay.lua`, `HUDPins.lua`, `HUDProfiles.lua`, `HUDSet.lua`, `HUDSlash.lua`, `HUDTracking.lua`, `HUDUnitHover.lua` | Lua | HUD core, rendering, settings, minimap overlays, pins, profiles, tracking, auto-gather, unit hover and lifecycle. | Core events/config and WoW map/frame APIs. |
| `GatherTimes\UI\BarDock.lua`, `Dropdown.lua`, `MainFrame.lua`, `MainTable.lua`, `MiniBar.lua`, `Panels.lua`, `SpotMenu.lua`, `Style.lua`, `Skin.lua`, `Tip.lua`, `TooltipSkin.lua`, `Widgets.lua` | Lua | Main UI, minimized/group bar, panel framework, dock, menus, controls, tooltips, skins. | Core/config/localization and panel builders. |
| `GatherTimes\UI\Panels\PanelHelp.lua`, `PanelMinimize.lua`, `PanelNav.lua`, `PanelNodes.lua`, `PanelSettings.lua`, `PanelSummary.lua`, `PanelTimers.lua`, `PanelTiming.lua` | Lua | Builders for each UI panel and its controls. | UI framework; associated feature APIs. |
| `GatherTimes\Locales\Locales.lua`, `Nodes.lua`, `Coverage.lua`, `Missing.lua`, `GatherExtra.lua`, `XPExtra.lua` | Lua | Translation engine, node labels, translation coverage/missing reports and supplemental strings. | Locale engine and module strings. |
| `GatherTimes\Locales\deDE.lua`, `deDE_help.lua`, `esES.lua`, `esES_help.lua`, `frFR.lua`, `frFR_help.lua`, `idID.lua`, `idID_help.lua`, `itIT.lua`, `itIT_help.lua`, `jaJP.lua`, `jaJP_help.lua`, `koKR.lua`, `koKR_help.lua`, `ptBR.lua`, `ptBR_help.lua`, `ruRU.lua`, `ruRU_help.lua`, `suID.lua`, `suID_help.lua`, `zhCN.lua`, `zhCN_help.lua` | Lua | Translated UI and help datasets for the languages declared in locale engine. | `Locales.lua`; selected tables retained at runtime. |
| `GatherTimes\Libs\LibStub\LibStub.lua`, `Libs\CallbackHandler-1.0\CallbackHandler-1.0.lua`, `Libs\HereBeDragons\HereBeDragons-2.0.lua`, `Libs\HereBeDragons\HereBeDragons-Pins-2.0.lua` | Lua library | Bundled library bootstrap and map/pin utilities. | WoW API; can coexist with external library copies. |
| `GatherTimes\Media\SoundList.lua` | Lua | List of selectable packaged sound media. | Media files and Core config. |
| `GatherTimes\Tests\run.lua` | Lua | Standalone regression tests for selected saved-data/timer/UI logic. | Lua 5.1 test harness. |

## Images and sounds

| File(s) | Type | Purpose / module | Dependencies |
|---|---|---|---|
| `GatherTimes\Masks\a00.tga`, `a01.tga`, `a02.tga`, `a03.tga`, `a04.tga`, `a05.tga`, `a06.tga`, `a07.tga`, `a08.tga`, `a09.tga`, `a10.tga` | TGA | HUD/minimap mask assets. | UI texture paths in HUD code. |
| `GatherTimes\Media\Alarm.ogg`, `Bamboo.ogg`, `BB.ogg`, `Bell.ogg`, `breaking glass.ogg`, `Chimes.ogg`, `Doorbell.ogg`, `Echo.ogg`, `Haciu.ogg`, `Iphone.ogg`, `Meteor.ogg`, `Nokia.ogg`, `Postman.ogg`, `Postman2.ogg`, `Pssst.ogg`, `Signal.ogg`, `Sims.ogg`, `Telegram.ogg`, `Tururu.ogg`, `Water.ogg` | OGG | Selectable node/ping/alert sounds. | `Media\SoundList.lua`. |
| `GatherTimes\Media\Windows.ogg`, `Xbox.ogg` | OGG | Additional notifier/whisper sound choices. | Module registry sound list. |

No standalone font, model, or video assets were found in the addon tree; font choices use WoW client font files. No other XML/template file exists beyond `Bindings.xml`.

## Separate current optional addon packages

| File(s) | Type | Purpose / module | Dependencies |
|---|---|---|---|
| `GatherTimes_Names\GatherTimes_Names.toc`, `GatherTimes_Names\HideUnitNames.lua`, `GatherTimes_Names\NameDisguiseFrame.lua` | TOC, Lua | Random Name disguise engine and settings window. | TOC depends on GatherTimes; `GatherTimesHUNDB`; client frame/CVar APIs. |
| `GatherTimes_XP\GatherTimes_XP.toc`, `GatherTimes_XP\MiniXP.lua` | TOC, Lua | Mini XP, goal, pet and history feature. | TOC depends on GatherTimes; XP/bar APIs. |
| `GatherTimes_Notifier\GatherTimes_Notifier.toc`, `GatherTimes_Notifier\GuildPopup.lua` | TOC, Lua | Friend/guild status popup and voice/sound. | TOC depends on GatherTimes; roster/system events. |
| `GatherTimes_Whisper\GatherTimes_Whisper.toc`, `GatherTimes_Whisper\Whisper.lua` | TOC, Lua | Whisper sound listener. | TOC depends on GatherTimes; sound APIs. |
| `GatherTimes_Eagle\GatherTimes_Eagle.toc`, `GatherTimes_Eagle\HUDEagle.lua` | TOC, Lua | Remote-view/Eagle map HUD feature. | TOC depends on GatherTimes; HUD and spell APIs. |
| `GatherTimes_Share\GatherTimes_Share.toc`, `GatherTimes_Share\Share.lua` | TOC, Lua | Spot text export/import. | TOC depends on GatherTimes; core spawn data/UI. |
| `GTTips\GTTips.toc`, `GTTips\GTTips.lua`, `GTTips\README.md` | TOC, Lua, Markdown | Unit tooltip delay implementation, TOC and user documentation. | TOC depends on GatherTimes; source and README use `GatherTimesAddon` and `_cfg.tipSecs`. |
| `GTBag\GTBag.toc`, `GTBag\Loader.lua`, `GTBag_Core\GTBag_Core.toc`, `GTBag_Core\*.lua` | TOCs, Lua, XML | Standalone bag addon; a small always-loaded entry registers `/gtbag`, while the bag UI and functionality are in the dependent load-on-demand core. | GTBag_Core depends on GTBag; saved state is in `GTBagDB`. |
| `GTFriendsHealthMonitor\GTFriendsHealthMonitor.toc`, `GTFriendsHealthMonitor.lua` | TOC, Lua | Friend health sharing, monitoring, alerts and map pins. | Depends on GatherTimes; account and per-character saved variables are declared in the TOC. |
| `GTMouse\GTMouse.toc`, `GTMouse.lua`, `GTMouseOptions.lua`, `GTMouseSettings.lua` | TOC, Lua, XML | Mouse-look controls, key bindings, player arrow and GatherTimes/FarmHud integration. | Standalone; settings are saved per character. |

## Documentation produced for this analysis

| File | Type | Purpose | Dependencies |
|---|---|---|---|
| `GatherTimes\README_ARCHITECTURE.md` | Markdown | Current architecture, dependency diagram, single-TOC proposal and startup overview. | Other documentation references. |
| `GatherTimes\FEATURES.md` | Markdown | Feature behavior and implementation mapping. | Source inventory. |
| `GatherTimes\MODULES.md` | Markdown | Current modules and proposed lifecycle. | Source inventory and feature map. |
| `GatherTimes\FUNCTIONS.md` | Markdown | Public API and function-family reference; static/dynamic-call limitations are stated in the document. | Source files. |
| `GatherTimes\EVENTS_AND_FRAMES.md` | Markdown | Event, frame, hook, callback and timer ownership. | Source files and TOC. |
| `GatherTimes\UI_REFERENCE.md` | Markdown | UI hierarchy and interactions. | UI source files. |
| `GatherTimes\SAVEDVARIABLES.md` | Markdown | Saved data, defaults, migrations and state ownership. | TOC and config/source files. |
| `GatherTimes\DEPENDENCIES.md` | Markdown | Internal and external dependency map. | TOCs and source files. |
| `GatherTimes\FILE_INVENTORY.md` | Markdown | Complete suite inventory and purpose mapping. | All installed addon folders. |
| `GatherTimes\MODULARIZATION_PLAN.md` | Markdown | Proposed one-TOC, normally loaded module organization. | Architecture and preservation docs. |
| `GatherTimes\ISSUES_AND_IMPROVEMENTS.md` | Markdown | Confirmed discrepancies, risks and profiling recommendations. | Static source review. |
| `GatherTimes\FEATURE_PRESERVATION_CHECKLIST.md` | Markdown | Future restructuring regression checklist. | Feature catalog. |
| `GatherTimes\INITIALIZATION_FLOW.md` | Markdown | Current and target startup/lifecycle sequences. | TOCs and event/core source. |
| `GatherTimes\PERFORMANCE_ANALYSIS.md` | Markdown | Source-based CPU/memory assessment and measurement plan. | Runtime drivers and data structures. |

## Duplication, redundancy and disposition

- No source file is classified as unused solely from its filename. Locale coverage/helper files and bundled libraries are listed in the TOC or referenced by current code.
- The sibling module TOCs are necessary for the current LoD architecture; under the requested target, they are candidates for retirement only after their Lua sources are integrated into the single main TOC and verified.
- `OBSOLETE_CFG` in `Core\Config.lua` contains repeated obsolete names. The repetition is harmless but redundant; do not alter source in this documentation-only phase.
- Asset naming and possible unused individual sounds/masks require reference search and in-game visual/audio testing before removal. Nothing is marked safe to delete.

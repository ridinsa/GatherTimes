# Dependency Map

## Internal module relationships

```mermaid
flowchart LR
  Compat --> Core
  Libs --> Util
  Data --> Config
  Locales --> UI
  Config --> Gathering
  Core --> Gathering
  Core --> UI
  Core --> HUD
  Gathering --> Navigation
  Gathering --> UI
  Navigation --> HUD
  UI --> HUD
  ModulesRegistry --> OptionalModules
  OptionalModules --> CoreNamespace
  OptionalModules --> Config
```

This is a responsibility map, not a precise per-function DAG. `Core\Events.lua` is the central runtime coordinator and shares callbacks with gathering/HUD/optional packages. Detailed source ownership is in `FILE_INVENTORY.md` and `FUNCTIONS.md`.

## TOC and package dependencies

| Package/file | Declared dependency or load order |
|---|---|
| `GatherTimes\GatherTimes.toc` | Explicitly orders bundled libraries, compatibility/core, locale engine/data, UI, gathering/navigation, HUD, then `Core\Events.lua` and `Privacy.lua`. `Core\Events.lua` must follow all functions it dispatches. `HUD.lua` precedes HUD extensions. |
| Main TOC optional dependencies | `HereBeDragons`, `GatherMate2`, `GatherMate2_Data`, `TomTom`. These are optional, not required TOC dependencies. |
| Seven sibling module TOCs | `Dependencies: GatherTimes`, `LoadOnDemand: 1`; runtime registry keys in `Core\Modules.lua` map to folder/addon names. |
| `GatherTimes_Names` | Requires GatherTimes namespace and uses the separately declared `GatherTimesHUNDB`. |
| `GatherTimes_XP` | Requires GatherTimes namespace/UI/minibar/config. |
| Notifier, Whisper, Eagle, Share, GTTips | Require GatherTimes globals, settings and/or subsystem APIs as indicated in `FEATURES.md` and `FUNCTIONS.md`. |

The requested future design removes all internal sibling-package loading: list these source files in a single TOC and retain only genuine external optional integrations.

## Libraries and external integrations

| Dependency | Required? | Use / fallback |
|---|---|---|
| LibStub | Bundled | Library registry used to locate HBD and AceAddon when available. |
| CallbackHandler-1.0 | Bundled | Support library for embedded library callback behavior. |
| HereBeDragons-2.0 / Pins-2.0 | Bundled; external copy may also satisfy lookup | Map positions and minimap/world-map pins. The addon warns if neither bundled nor external library is usable; map distance/pins/routes degrade. |
| GatherMate2 and GatherMate2_Data | Optional | Source of imported herb/mining spawn locations. Import checks for the addon/library and can load data package on explicit import. |
| TomTom | Optional | Waypoints/arrow integration; route target remains available in GatherTimes without TomTom. |
| AceAddon-3.0 | Optional external library (normally from GatherMate2 ecosystem) | Retrieves GatherMate2 addon object for import and status reporting. |
| LibDataBroker-1.1 | Optional external library; not bundled | Creates a timer feed only when available; the 2s text ticker runs only if a broker display addon is loaded. |
| Broker display addons | Optional (`Titan`, `TitanClassic`, `Bazooka`, `ChocolateBar`, `StatBlockCore`, `FuBar`) | Diagnostic detection and demand for the LibDataBroker text feed. |
| Whisper Sound | Optional external addon | If loaded, GatherTimes Whisper module yields sound playback ownership to it. |
| GTMouse | Optional external addon | Main UI shortcut opens its settings if `_G.GTMouse` exists. |
| GTBag | Optional external integration through `_G.GTBagAPI` | Privacy callback coordinates session-gold masking and name-disguise state. |
| Other addons in report probe list | Diagnostic only | Report may list installed/loaded state; not automatically functional dependencies. |
| WoW client APIs | Runtime platform | Events, map/unit/loot/skill/AH/CVar/frame/sound APIs. Exact 1.15.9 contract requires in-game verification. |

## Shared namespace and data interfaces

The addon namespace is `_G.GatherTimesAddon` because the main frame itself uses global `GatherTimes`. Shared interfaces include `GT.cfg`, `GT.nodes`, `GT.order`, `GT.spawns`, `GT.UI`, `GT.HUD`, localization functions, timer/loot APIs and module bridges. Global `GatherTimesDB` and `GatherTimesHUNDB` are TOC SavedVariables. Optional module TOCs depend on the main addon, so source must not execute before these globals are available.

## Missing or optional dependency behavior

HBD absence is explicitly detected and warned about. TomTom absence is reported and limits external waypoint display only. GatherMate2 absence is reported when import is requested. Module load failures are caught and reported by `Core\Modules.lua`. Whisper Sound and GTMouse are optional interoperability checks.

No circular TOC dependency is declared. Cross-subsystem calls do create runtime coupling; the future module registry should declare dependency keys explicitly and reject cycles during development/test rather than relying on folder ordering alone.

# Issues and Improvements

Static inspection only; no in-game reproduction or profiling was performed for this documentation phase.

## Confirmed findings

| Severity | Finding and evidence | Impact | Recommendation / risk |
|---|---|---|---|
| Informational | `Core\Modules.lua` declares `/hun` stub and `GatherTimes_Names\HideUnitNames.lua` later replaces it with the module handler. | Intentional lazy-command bridge, but ordering/overwrite behavior is non-obvious and regression-sensitive. | Preserve the handoff or provide an equivalent always-available command bridge in the single-TOC design. |
| Informational | Module disable says loaded code stops completely after `/reload`; WoW does not unload arbitrary Lua and secure hooks cannot be removed. | Runtime work may remain until reload; the code documents this limitation. | Proposed architecture should implement guarded `Disable` paths and inert hook wrappers, with reload as fallback only for irreversible changes. |

## Fixed findings

- The Random Name module is now wanted when either `hideAll` or `groupNames` is enabled, so saved party/raid name hiding is restored after login.
- The GTTips README now matches the actual dependency, saved setting and `/gttips` command behavior.
- The main TOC comment now includes all seven load-on-demand packages.
- Duplicate obsolete-setting names were removed from `Core\Config.lua`.
- The Notifier roster ticker now starts only while enabled, is cancelled when disabled, and rechecks the setting before delayed startup.

## Potential risks requiring investigation

| Severity | Status | Area | Why it matters / next evidence |
|---|---|---|---|
| Medium | Needs target-client test | API and event compatibility | The TOCs list multiple client interface numbers and source defensively registers varying events. Confirm each used API/event signature on WoW Classic 1.15.9; static files cannot establish runtime availability. |
| Medium | Needs profiling | Timer/HUD/XP update cost | Core countdown ticker is one second; XP has 2s/3s tickers; HBD owns map update machinery. Measure CPU with all optional features off/on and representative spawn counts before altering cadence. |
| Medium | Needs interaction test | Secure hooks, name disguise and combat | Hook-based name/level/CVar changes, bar docking and HUD tracking may interact with Blizzard UI or other addons. Test combat transitions and restoration after disable/reload. |
| Medium | Needs client test | Map pins/routes/coordinate accuracy | Map APIs, HBD and TomTom are optional/version-sensitive. Validate on current Era 1.15.9 zones, world map, minimap zoom and indoor transitions. |
| Low | Needs asset reference audit | Individual OGG/TGA usage | No asset is identified as unused without tracing all dynamic paths and testing. Do not remove based on filename alone. |
| Low | Needs focused tests | Optional module lifecycle | Test repeated enable/disable/reload and duplicate event/timer prevention, especially XP goals and Whisper Sound ownership. The Notifier ticker lifecycle is covered by a regression test. |

## Performance and memory opportunities

- The HUD `OnUpdate` is already attached only when active or tracking drag is active; retain this lifecycle.
- Main panel construction is lazy and reused. Keep builders side-effect free until opened.
- GTTips polls only while a world unit tooltip is active; preserve that scope and validate cursor departure behavior.
- Name disguise uses event/hooks plus a safety `OnUpdate` only while enabled. Profile safety cadence and ensure all disable paths clear the update script.
- XP tickers should be checked for feature-state gating; if module code remains loaded with XP disabled, ensure timers do no work unnecessarily.
- Core 1s timer refresh serves countdown/ready behavior. Any slower cadence changes user-visible timing and require explicit acceptance tests.
- Saved-data sanitizer intentionally retains unknown data for downgrade safety; do not trade that for aggressive deletion.

## No confirmed exploitable or catastrophic defect

This was not a security review or runtime audit. Static source analysis alone cannot certify stability, compatibility, absence of all bugs, memory bounds, or CPU performance. No speculative issue is labeled a confirmed defect.

## Update: compatibility check, CPU report and docs

- Compatibility: `Core\\CompatCheck.lua` checks at load that the client has the APIs and events GatherTimes uses. `/gt compat` lists anything missing. This addresses the API and event risk above, but only for names the check lists; it cannot prove a function behaves as expected.
- CPU and memory: `Core\\Perf.lua` adds `/gt perf`, using the same client counters GTFriendsHealthMonitor uses. `/gt profile` still covers the timer loop only.
- Timer audit: `docs\\TICKER_AUDIT.md` lists every recurring timer and update loop with its gating. The countdown ticker in `Core\\Events.lua` is the first item to measure.
- GTTips README: rechecked against its TOC and Lua. It matches, so the earlier inconsistency is closed. Its README now also covers the default state, where the delay is set, and what it costs.
- GTBag README: repeated phrase removed.
- Not verified in game: all of the above. The tests cover the logic with fake client functions only.

# Recurring work: static audit

This is a static reading of the source in this package: every timer, ticker and OnUpdate script was read and its gating noted.
Nothing here is measured. Before changing any cadence, measure in game with `/gt perf` (CPU and memory per add-on) and
`/gt profile start`, `/gt profile report` (time inside the timer loop), while the add-on is idle.

## Work that runs without the player doing anything

| Where | Cadence | When it runs | Notes |
|---|---|---|---|
| Core/Events.lua, countdown ticker | 1 s; calls `GT.RefreshTimers` (less often when `HUD.PerfTimerStep` asks) | From login, always | The ticker itself has no visibility check. What `RefreshTimers` costs was not audited in this pass. First candidate to measure. |
| Core/Broker.lua | 2 s | Only when a data-broker display addon is loaded | Gated. |
| Gathering/Detect.lua, soft-target indicator | 0.25 s | Starts when the indicator is first shown; cancelled when it hides (line 527) | Gated. |
| Navigation/TomTom.lua, nearest target | 5 s, one timer at a time | While TomTom nearest mode is on; the old timer is cancelled first | Gated. |
| Core/Events.lua, HUD update | every frame | Only while the HUD is active or being dragged (`GT.SyncHUDUpdate`) | Gated. |
| HUD/HUDPins.lua driver | every frame | Only between `StartDriver` and `StopDriver` | Gated. |
| UI/MiniBar.lua refresh | once a second; every frame only while a chip is blinking | The frame runs only while the bar is shown | Gated by design (comment at line 1913). |
| UI/MainFrame.lua fade | once a second | Only while the main window is shown | Gated by visibility. |
| UI panels (Timing, Settings, Nav, Nodes) | per frame or per second | Only while the panel is shown; WoW does not run OnUpdate on hidden frames | Check each panel's per-frame work when measuring. |
| Gathering/Alerts.lua | per frame | Only during an alert's short animation | Ends when the alert hides. |
| GTTips (GTTips.lua) | 0.1 s | Only while a world unit tooltip is showing | Gated. |
| GatherTimes_Notifier roster | 60 s | Only while the guild notifier is on | Per docs/FEATURES.md. |
| GTBag | no repeating ticker found; one-shot `C_Timer.After` calls only | - | Nothing recurring. |
| XP tickers (2 s and 3 s) | - | - | NOT AUDITED: GatherTimes_XP is not in this package. |

## Items to act on

1. The countdown ticker in Core/Events.lua runs from login whether or not any window is visible. Measure it while idle first (`/gt perf`, then `/gt profile`). If the idle cost matters, skip `RefreshTimers` when no visible surface needs it (main window, bar, HUD, alerts). That change must keep countdowns and READY states correct, so test timers close to zero before shipping it.
2. These folders are listed in the TOC but are not in this package, so their work cannot be audited: GatherTimes_XP, GatherTimes_Names, GatherTimes_Whisper, GatherTimes_Eagle, and GTMouse.

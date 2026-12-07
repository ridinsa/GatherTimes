# GatherTimes

## 0.26.5 (2026-12-07)
- HUD: smoother unit hover and Blizzard-style blips; Eagle hover defaults to Auto.
- UI: dropdowns stay on top and close on outside clicks; Eagle label and hover-key controls are hidden.
- Fixes: secret-value safety, auction and tooltip compatibility, and XP tracking/history.
- Package: GTFriendsHealthMonitor is bundled in GatherTimes.zip.

## 0.26.4 (2026-12-05)
- New: GTH button in the main window opens or closes the GTFriendsHealthMonitor window (shows a message if that addon is not installed).
- Change: the session gold number is removed from the main window.
- New: the item shown first is in gold text in the item dropdown.
- New: click an item's name in the item dropdown (not its check box) to make it the first item in the main window, the minimized bar and the Groups frame.
- Change: in the item dropdowns (main window, minimized bar, Groups frame) only the check box ticks an item; a click on its text does nothing.
- New: "Bag items: this zone only" (Minimize > Chips, on by default): the bag icons and counts show only ticked items with spots in your zone.

## 0.26.3 (2026-12-02)
- New: Eagle map auto-fit zoom, label modes (hidden / ready only / all) and your own arrow.
- New: chasing-mobs distance list under the HUD (/gthud chase).
- New: item icons on group chips and map pins (can be switched off).
- Change: Eagle map, HUD and minimized bar use less CPU and memory.
- Cleanup: unused code removed.

## 0.26.1 (2026-11-29)
- New: item dropdown search box, All / None buttons and colour marks.
- New: G / B buttons switch between the bar and the Groups frame.
- New: < > buttons set chips per line in the Groups frame.
- New: GTTips module (unit tooltip hides after a set time).
- New: Bar mode: Normal bar or Groups frame.
- New: Groups frame shows bag items, gold and fps / ping; can be dragged.
- New: "+N more" lists the groups that are not on the bar.
- Change: Groups frame tidied up; refused client events noted in debug output.
- Change: timer-loop profiler messages can be translated.
- Change: bag space warning removed.
- Fix: HUD map tooltips no longer lag behind the cursor.
- Fix: "<" strip shows every ticked item.
- Cleanup: unused code, settings and translations removed.

## 0.26.0 (2026-11-27)
- Change: mouse-look moved to the GTMouse addon.
- New: hover key: Auto (default), Ctrl, Shift or Always.
- Fix: HUD map tooltips no longer blink.
- Fix: HUD no longer fights GTMouse over the player arrow.

## 0.25.4 (2026-11-25)
- New: pin clustering by resource; learned ready window in tooltips.
- New: whisper sound option.
- Change: Settings > Look tidied into "Notifications and sounds".
- Fix: Hardcore characters keep their own session and settings.

## 0.25.3 (2026-11-23)
- Fix: mouse-look no longer turns on after a reload.

## 0.25.2 (2026-11-22)
- New: GTBag bundled.
- New: GTMove as a load-on-demand module.

## 0.25.1 (2026-11-19)
- New: competition detector and auction price scan.
- Fix: goal strip, Eagle detection and duplicate timers.

## 0.25.0 (2026-11-18)
- New: clear timers on zone change; load-on-demand modules; GatherMate2 import.
- Change: less CPU and memory use.

## 0.24.9 (2026-11-16)
- New: hover tooltips on HUD and Eagle maps.

## 0.24.8 (2026-11-15)
- New: compact map; HUD turns off in cities.

## 0.24.7 (2026-11-13)
- New: Friend / Guild Notifier.

## 0.24.6 (2026-11-12)
- New: Performance and Pings tabs; XP goals and history.

## 0.24.5 (2026-11-11)
- New: skill ETA; best node (gold per hour); taken spot detection.

## 0.24.4 (2026-11-11)
- Fix: no yellow ping circle on HUD map click.

## 0.24.3 (2026-11-10)
- New: hide target-of-target in combat.

## 0.24.2 (2026-11-08)
- New: Eagle map; HUD rings in yards; LibDataBroker feed.

## 0.24.1 (2026-11-07)
- New: graphics quality slider (/gt gfx).

## 0.24.0 (2026-11-06)
- New: hero and pet XP on the minimized bar (/gt xp).

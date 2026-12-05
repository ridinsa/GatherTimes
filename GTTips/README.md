# GTTips

GTTips is a load-on-demand module of GatherTimes. The game's tooltip for a mob, NPC or player stays visible while
the cursor is on that unit, then hides after the configured delay.

- `/gttips` shows the current delay and whether the module is enabled
- `/gttips 1` sets the delay to 1 second (0 to 60)
- `/gt module tips off` prevents the module from loading after `/reload`
- `/gt module tips on` enables it again

The delay is saved account-wide in `GatherTimesDB._cfg.tipSecs`. GTTips requires the GatherTimes addon; it cannot be
installed or used by itself.

# GTTips

GTTips is a load-on-demand module of GatherTimes. While the cursor is on a mob, NPC or player, the game's tooltip stays up.
When the cursor leaves the unit, the tooltip hides after a delay.

- On by default. Set the delay in **Settings > General**, under "Unit tooltip hides after" (0 to 60 seconds; 0 hides it at once).
- `/gttips` shows the current delay and whether the module is on.
- `/gttips 1` sets the delay to 1 second (0 to 60).
- `/gt module tips off` turns the module off. It takes effect after `/reload`.
- `/gt module tips on` turns it on again.
- Cost: the module checks the cursor every 0.1 seconds, and only while a world unit tooltip is showing. Otherwise it does nothing.

The delay is saved account-wide in `GatherTimesDB._cfg.tipSecs`. GTTips requires the GatherTimes add-on and cannot be used on its own.

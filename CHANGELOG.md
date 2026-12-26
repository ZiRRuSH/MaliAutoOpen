# MaliAutoOpen Changelog

## 0.1.1
- `/mao status` no longer lists the early probe results. `/mao probe` is still there for troubleshooting.
- The shared MaliInput is now version 2: if one addon's task errors, the other addons still get their turn. The newest copy loaded runs for every addon.
- Internal: combat and channel checks look for hidden ("secret") values before using them, and the bundled Mali Lite is 1.0.1 (one comment changed).

## 0.1
- First release. Opens containers you loot from mobs on your next key press or world click, one per input, out of combat.
- Only loot that drops from a mob counts. Fishing, nodes and containers opened from containers are ignored.
- The first time a new kind of container drops, a small window asks whether to open those automatically. Nothing unanswered is opened.
- Options: "On key presses", "On world clicks", "Sync with MaliFishing", "Show minimap button", and a Containers menu (A to Z, tick to open, right-click to forget).
- Shares inputs with other Mali addons through MaliInput.
- A line at login says how to open the options (`/mao`).
- New seashell icon.

## Testing builds

### 0.1-test4
- New seashell icon, in the Mali Games style, for the window headers, the prompt, the minimap button and the addon list.
- The options section is now called "Containers to open".
- Font guard: text is repainted through the game font the first time each window opens, and once a second after login, so no label can come up blank.
- A line at login says how to open the options (`/mao`), for anyone who turned the minimap button off.
- The options window no longer polls twice a second. It updates the moment an answer changes. Sorting the container list looks up each name once instead of on every comparison.
- Housekeeping: the old master-switch setting is removed from saved data, and some duplicated code is gone.

### 0.1-test3
- Cleaner options window: one section, "Open containers", with "On key presses" and "On world clicks". The old master switch is gone; installing the addon is the switch. With both off it still learns containers and syncs.
- The Known containers window is replaced by a Containers menu in the options window. It lists every container A to Z with a tickbox (ticked opens, unticked leaves), stays open while you tick, and scrolls with the wheel or a draggable bar.
- Containers waiting for your answer sit at the top of the menu under their own heading. Left-click opens them, right-click leaves them.
- Right-click a container to forget it, so you'll be asked about it again. "Tick all" and "Untick all" at the top.
- The MaliFishing row says "not found" when MaliFishing isn't installed.
- Hint text under the key and click switches, and a tidier status badge.

### 0.1-test2
- Only loot that drops from a mob earns a credit. Fishing, nodes and containers opened from containers are ignored, using where each item came from in the loot window.
- The first time a new kind of container drops, a small window asks whether to open those automatically. Nothing unanswered is opened. It waits for combat to end and for the loot window to close.
- New Known containers window to change an answer or forget one.
- New minimap button, with a "Show minimap button" switch.
- `/mao credit` for testing without farming, and `/mao status` now shows what the last loot window was.

### 0.1-test1
- First testing build. Opens containers you loot from mobs on your next key press or world click, one per input, out of combat.
- Shares inputs with other Mali addons through MaliInput, and can count its openings in MaliFishing's Containers data.
- `/mao probe` checks which way this client lets an addon open a container, so the final design can use the one that works.

# MaliAutoOpen Changelog

## 0.1.2
- Chat messages now start with **mAutoOpen:** instead of MaliAutoOpen:, in two colors. Only the name in chat changes. The addon, its commands and its windows keep their names.
- The minimap button's tooltip has new colors to match the other Mali addons, and the counts now read "Waiting: 3" and "Need an answer: 1".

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

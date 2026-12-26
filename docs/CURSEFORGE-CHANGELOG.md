## MaliAutoOpen 0.1.1

### Changed
- **Cleaner `/mao status`:** the early probe results are gone from it. `/mao probe` is still there if you ever need it for troubleshooting.
- **Shared MaliInput 2:** if one Mali addon's task ever errors, the other addons still get their turn. The newest copy loaded runs for every addon.

### Under the hood
- Combat and channel checks now look for hidden ("secret") values before using them.

Found a bug or something off in game? Leave a comment.

## MaliAutoOpen 0.1

First release. Tired of clam shells filling up your bags? MaliAutoOpen opens the containers you loot from mobs, one per key press or click, out of combat.

- **You choose what gets opened.** The first time a new kind of container drops, a small window asks once. Change any answer later in the Containers menu.
- **Only mob loot.** Fishing, nodes, containers inside containers and locked boxes are left alone.
- **Stays out of the way.** Nothing opens in combat, while typing, or with a loot, vendor, mail, bank, auction or trade window up.
- **Plays nicely with other Mali addons** through the shared MaliInput queue.
- **Sync with MaliFishing:** optional, adds the containers it opens to MaliFishing's Containers data.
- `/mao` opens the options, with a reminder at login.

Found a bug or something off in game? Leave a comment.

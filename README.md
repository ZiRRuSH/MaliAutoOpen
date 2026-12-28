# 🐚 MaliAutoOpen

![Version](https://img.shields.io/badge/version-0.1.1-8a4fd0) ![WoW Forever](https://img.shields.io/badge/WoW-Forever-4a2a5e) ![License: MIT](https://img.shields.io/badge/license-MIT-1f7a45)

**Tired of clam shells filling up your bags?**

Kill a few murlocs and half your bags are clams, every one a task and click away from a bit of clam meat. Opening them by hand mid-grind is a chore, and leaving them means a bag full of clutter.

MaliAutoOpen opens them for you, along with any other lootable containers you get off mobs while on the grind. Loot a container and it's opened on your next key press or click, one at a time, out of combat. You never stop to open up clams again.

## ⚡ Setup is easy

Install it and play. The first time a new kind of container drops from a mob, a small window asks whether to open those automatically. Say yes, and from then on they're opened on your next key press or click in the world. `/mao` opens the options if you prefer to disable the minimap icon.

## 🐚 What it does

*   **You choose what gets opened.** The first time a container drops from a mob, you're asked once (outside of combat), with its icon. Your answers are kept in the Containers menu, where you can change them any time.
*   **Opens what you just looted.** Only containers that dropped from a mob are opened, one per key press or click. Fishing, nodes, containers inside containers and anything already in your bags stay shut, and locked boxes are left alone.
*   **Stays out of the way.** It never opens anything in combat, while you're typing, with an item on your cursor, or with a loot, vendor, mail, bank, auction or trade window up.
*   **Plays nicely with other Mali addons.** Key presses and clicks are shared with MaliShards through MaliInput, so the two never fight over the same input (MaliShards uses the same method to automate shard management, the API creates a queue to make sure there's no conflicts and ensure every action we intend to automate occurs).

## ⚙️ Options

*   **On key presses** and **On world clicks:** pick which inputs open a container. With both off it still learns containers and syncs.
*   **Sync with MaliFishing:** on by default when MaliFishing is installed. The containers it opens count toward the Containers data in MaliFishing's Data Browser. Mob-dropped clams are the same clams you fish up, so you get more samples for free. Untick it if you'd rather keep them apart.
*   **Show minimap button:** turn the minimap button off if you'd rather use `/mao`.
*   **Containers:** a menu of every kind you've answered for, A to Z, with a tickbox to open or leave it. Right-click one to forget it.

## ⌨️ Commands

*   `/mao` : open the options
*   `/mao status` : what's waiting, and what the last loot window held
*   `/mao credit` : for troubleshooting. Counts the first container in your bags as freshly looted, so you can try it without farming
*   `/mao probe` : for troubleshooting. Checks how this game client lets an addon open a container

`/maliautoopen` works too. A line at login reminds you of `/mao`, handy if you turn the minimap button off.

## 🛠️ Troubleshooting

**Nothing opens?** Make sure **On key presses** or **On world clicks** is ticked in `/mao`. It also waits for combat to end and for any loot, vendor, mail, bank, auction or trade window to close, and it won't open while you're channeling, typing or holding an item on your cursor. `/mao status` shows what's waiting.

**A container stayed shut?** Only loot that dropped from a mob is opened. Fishing, nodes, containers inside containers, locked boxes and anything already in your bags are left alone. If you told it to leave that kind, tick it again in the Containers menu.

**Chat says the game blocked openings?** Another addon may be using that key press or click. With a container in your bags and out of combat, type `/mao probe` and leave a comment with what it says.

🐛 Found a bug or something off in game? Leave a comment.

## 💜 Credits

ZiRRuSH · Mali Gnosis · Malignosis

- 🔤 **[Inter](https://github.com/rsms/inter)** by The Inter Project Authors, used under the SIL Open Font License 1.1. The license ships in `media/Inter-OFL.txt`.
- The add-on icon and the icons in `media/icons` were made for the Mali family of add-ons and fall under this add-on's MIT License.

MaliAutoOpen is a fan-made add-on, not affiliated with or endorsed by Blizzard Entertainment.

## 📜 License

MIT License. See `LICENSE.md` for the full terms. Use it, change it, share it; just keep the copyright and license notice with it.

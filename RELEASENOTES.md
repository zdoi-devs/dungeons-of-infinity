This is the first public release of Zelda: Dungeons of Infinity since the source code was released by the original developer, Justin Bohemier.
The community received the source code and a handful of stewards have taken it upon themselves to continue a Community Edition of the game, making quality-of-life improvements, getting it running on a modern codebase, and bringing it to as many platforms as reasonably possible.

# Core Values
- **Preservation**: The source code as originally provided is available on the [Archive.org page](https://archive.org/details/dungeons-of-infinity-src-1.2.1), including its original structure and files that are omitted from the maintained Git repository.
- **Stable version**: The Git repository has a dedicated [`stable/1.2.1` branch](https://github.com/zdoi-devs/dungeons-of-infinity/tree/stable/1.2.1), corresponding to the version we received. This branch is organized in a community-maintained format for preservation. The original version compiles with GameMaker **IDE 2024.13.1.193 / Runtime 2024.13.1.242**.
- **Ongoing maintenance**: The maintained version will be ported to and maintained on the latest version of GameMaker. The goal is to keep the existing source functional and maintainable. Once [GMRT](https://gamemaker.io/en/blog/gmrt-update) is released, we will work on updating the codebase to run on that framework. Until then it will compile with [GMS2](https://gamemaker.io/en/blog/lts-2026-release).
- **Mods/New content**: There are plans to add Mod support but for now, the focus is on preservation. Any explicitly-new content should ideally be developed as a mod pack, or otherwise as a fork of this repository, rather than being mixed into the preserved source.
- **AI tools**: AI may help with the code, but it must not take over development. Art, music, writing, maps and design are made by people, and a person makes, understands and tests every change. See [AI tools](https://github.com/zdoi-devs/dungeons-of-infinity/blob/main/CONTRIBUTING.md#ai-tools) for what we accept.

We cannot control what people do in their own forks, but **we ask everyone to respect Justin's original vision and keep the creative work human-made**.

*Thanks to everyone helping keep this project alive!*

May your dungeon-diving be successful and may the odds be ever in your favor.

# Changes
- Settings in `options.ini` can now be changed through the game's options menu.
- Added "Speedrunning Mode", a new option, which has the following effects when enabled:
  - Crystals on the bottom left of the HUD are replaced with the in-game timer.
  - The right-side HUD has timers for time spent on each floor and some non-important information has been removed.
  - If the game has been beaten once in this update, floor timers are replaced with a comparison against your overall time in your best run at the end of the floor.
    - If you're ahead of your overall best time and ahead of best time's floor time, the floor's text will be light green.
    - If you're ahead of your overall best time and behind of best time's floor time, the floor's text will be dark green.
    - If you're behind of your overall best time and ahead of best time's floor time, the floor's text will be light red.
    - If you're behind your overall best time and behind of best time's floor time, the floor's text will be dark red.
    - Your best ever time on a floor is also saved and the floor's timer text will be gold if you do get a new best ever time.
    - The "stats" screen now has a Sum of Best Floors stats which displays the sum of your best floor times.
    - Agahnim's textboxes are removed.
    - Most of the trading sequence textboxes in the village are removed.
    - Pezo's dialogue is removed.
    - The end screen now displays a text showing the game's version.
- Added "Equip on Hover", a new option, which allows you to equip items by simply hovering on them when enabled, like in A Link to The Past.
- You can now equip the Bomb Bag, which equips the Bombs (compatible with the Equip on Hover option).
- Added a "Cheats" tab which has numerous options to mess around with cheats:
  - Ability to give yourself an infinite amount of health, arrows, bombs and rupees.
  - Ability to give yourself the maximum sword, glove, shield and tunic.
  - Ability to give yourself items such as pendants, quiver, bags and more.
	
# Bug fixes
- Stats are now fetched properly.

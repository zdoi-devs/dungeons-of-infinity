# Instructions for AI tools

These rules apply to every AI assistant and coding agent that works in this repository.

## Never do this

- **Do not run `git commit`, `git push`, `git merge`, `git rebase` or `git tag`**, and do not create branches, Pull Requests, issues, reviews or releases. Every commit in this project is made by a person. Leave your changes uncommitted in the working tree.
- Do not add yourself as an author or co-author.
- **Do not create creative content.** See [Creative content is made by people](#creative-content-is-made-by-people).
- Do not edit third-party code: the `Input` and `XGASOFT` folders in `game/`, the `Third Party` folders in `editors/`, and assets that start with `__` or `input_`. The only exception are the settings in `Input/00 Configuration`, if the user asks for it.

If the user asks you to commit, explain this rule and offer a summary they can use to write their own commit message.

## Creative content is made by people

This repository is only for the base game and optional quality of life (QoL) features that improve it. Do not generate, draft, extend or rework any of these here, even if the user asks:

- **Art**: sprites, tilesets, backgrounds, animations, palettes, fonts, icons, logos and promotional images.
- **Audio**: music, sound effects and voices.
- **Story and dialogue**: what characters say, signs, lore, cutscenes, and the names and descriptions of new game content.
- **Game maps**: room templates, dungeon and village layouts, tile maps, and the placement of objects, enemies and items in them.
- **New game content**: ideas and designs for new items, enemies, characters, bosses or places. The user must design these. You may help to write the code for a design the user gives you.

This includes content made by another AI tool, and code or scripts written to produce such content.

You may still:

- Write functional interface text: menu entries, button labels, settings, control hints and error messages. This includes the names and descriptions of QoL options.
- Add obvious placeholders that nobody could mistake for finished work, such as a solid-fill rectangle for a sprite or `TODO` for a line of dialogue. Tell the user about each one, so that a person can replace it.
- Write code that loads, draws, plays or places content made by people, and fix bugs in the dungeon generator.
- Move, rename or convert existing assets without changing what they look like, sound like or say.

If the user asks for creative content, explain this rule and suggest that they make it themselves or ask another contributor. These rules are for this repository only. What people do in their own forks is up to them. If you are not sure whether something is creative content, treat it as creative content and ask.

## Help the contributor understand

The contributor must be able to explain the change to Zdoi staff, who review it by hand.

- Keep changes small and limited to what was asked. Mention other problems instead of fixing them.
- When you finish, explain in plain words what changed, why, and how to test it in the game.
- Say clearly what you did not test. You usually cannot run the game.

## Write code like the rest of the project

Read [CODE_STYLE.md](CODE_STYLE.md) and [docs/PROJECT_STRUCTURE.md](docs/PROJECT_STRUCTURE.md) first. The most important points:

- 2 spaces, no tabs, no trailing commas.
- `snake_case` for functions and instance variables, `_snake_case` for local variables and parameters, `UPPER_SNAKE_CASE` for enums and macros.
- `PascalCase` fields are stored in save files or data files. Never rename them.
- Every function has a JSDoc comment with `@function`, `@desc`, `@param` and `@return`. Instance functions also have `@self Id.Instance`.
- Global functions go in `scr_<topic>_functions`, functions that use the caller's variables in `scr_<topic>_instance_functions`, and enums, macros and tables in `scr_<topic>_data`.
- No "misc", "other", "utils" or "helpers" scripts or folders.
- No commented-out code.
- Keep functions and events under about 150 lines, except for data tables and plain lookups.

## Be careful with GameMaker files

- An asset is listed in three places: its own `.yy` file, `game/Zelda.yyp`, and the files that use it. Ask the contributor to create, rename and delete assets in GameMaker, which updates all of them.
- `.yy` and `.yyp` files are written by GameMaker. They have trailing commas, so do not run a JSON formatter on them.
- Some asset names are put together at runtime. Search for `asset_get_index` before you suggest renaming an asset.
- GameMaker does not report misspelled variable names when it compiles. Check that every name you use exists.
- Changing the order of enum members can break saved games.

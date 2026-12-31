# Code style

All code in `game/` and `editors/` follows this guide. New code must look like the code around it. If the guide and the code disagree, please point it out in your Pull Request.

- [Example](#example)
- [Formatting](#formatting)
- [Names](#names)
- [Comments](#comments)
- [Documentation (JSDoc)](#documentation-jsdoc)
- [Scripts](#scripts)
- [Events](#events)
- [Folders](#folders)
- [Editor settings](#editor-settings)

Third-party code follows only the [formatting](#formatting) rules. That covers the `Input` and `XGASOFT` folders in `game/`, the `Third Party` folders in `editors/`, and assets that start with `__` or `input_`. `SPC Player` in `game/` is an unchanged copy of another project and keeps that one's formatting too. All of it keeps its own names, comments and license notes. See [third-party libraries](docs/PROJECT_STRUCTURE.md#third-party-libraries) before you change it.

## Example

```gml
/// @function drop_spare_items(_items, [_max_count])
/// @desc Drops items next to the caller, starting with the first one.
/// @self Id.Instance
/// @param {Array} _items Classes of the items to drop
/// @param {Real} [_max_count] Most items to drop
/// @return {Real} Number of dropped items
function drop_spare_items(_items, _max_count = 3) {
  var _dropped = 0;

  // Statements have a space before the parenthesis, function calls do not.
  for (var i = 0; i < array_length(_items); i++) {
    if (_dropped >= _max_count)
      break;

    var _inst = item_spawn(_items[i], x, y, ITEM_FROM.ENEMY, ITEM_SPAWN_TYPE.DROP_SHORT, floor_level);

    // Wrap after operators.
    if (_inst != noone &&
      _inst.floor_level == floor_level) {
      _dropped++;
    }
  }

  return _dropped;
}
```

## Formatting

- Indent with **2 spaces**. Never use tabs.
- **No trailing commas** in arrays, structs, enums or arguments.
- Put the opening brace on the same line, and `else` on the line of the closing brace.
- Put a space between a statement and its parenthesis (`if (`, `for (`, `switch (`, `with (`), but not between a function and its arguments (`item_get(`).
- Structs have spaces inside the braces, arrays do not:

  ```gml
  var _position = { x: 16, y: 32 };
  var _sizes = [8, 16, 32];
  ```

- Only the innermost block may leave out its braces, and only if it is a single statement on its own line:

  ```gml
  if (paused)
    exit;
  ```

- Wrap long lines **after** operators. Wrap ternaries **before** `?` and `:`.
- Aim for 80 columns in comments and about 120 in code. Data tables may be wider if that keeps their columns aligned.
- End statements with a semicolon and files with an empty line.
- Write one statement per line. The only exception are script tables such as `db_script[# ...]`, where one line is one row of the table.
- Use `&&`, `||` and `!` instead of `and`, `or` and `not`, and `==` to compare.

## Names

| What | Style | Example |
|------|-------|---------|
| Functions | `snake_case`, topic first | `inventory_find_item` |
| Instance variables, global variables, struct fields | `snake_case` | `travel_speed`, `global.paused` |
| Local variables and parameters | `_snake_case` | `_room_index` |
| Loop counters | single letter | `i`, `j` |
| Enums and their members | `UPPER_SNAKE_CASE` | `ITEM_CLASS.HEART_PIECE` |
| Macros | `UPPER_SNAKE_CASE` | `CAM_W` |
| Assets | prefix + `snake_case` | `obj_enemy_rat` |

Asset prefixes:

| Prefix | Asset | Prefix | Asset |
|--------|-------|--------|-------|
| `obj_` | Object | `rm_` | Room |
| `spr_` | Sprite | `seq_` | Sequence |
| `snd_` | Sound effect | `path_` | Path |
| `mus_` | Music | `shd_` | Shader |
| `fnt_` | Font | `ts_` | Tile set |
| `scr_` | Script | | |

- Use whole words: `_direction_count`, not `_dirCnt`. These short forms are common in the project and fine to use: `inst`, `obj`, `spr`, `pos`, `dir`, `vx`/`vy` (speed), `w`/`h` (size), `tmid` (tilemap id).
- Name booleans so they read as a question or state: `is_visible`, `can_shoot`, `paused`.
- An enum member must not have the same name as a macro. GameMaker replaces macros everywhere, even inside enums.
- Use an enum or a macro instead of an unexplained number.

### Names in PascalCase

Some fields are written in `PascalCase`, such as `Amount`, `Owns`, `SaveData` and `Prefs`. **These names are stored in save files or read from data files.** If you rename one, old saves stop working. A name is spelled the same way everywhere, so fields such as `Index`, `X` and `W` are also written like this where nothing is saved. Use `PascalCase` for new names only if they are stored in a file.

### Names that are built from text

A few assets are looked up by a name put together at runtime:

```gml
sprite_index = asset_get_index("spr_curtain_" + string_lower(Location));
```

GameMaker does not notice if such an asset is missing. Before you rename or delete an asset, search the project for `asset_get_index`.

## Comments

- Start with `//` and a space. Begin sentences with a capital letter. Use periods if there is more than one sentence.
- Explain **why** the code does something, or what is surprising about it. Do not repeat what the code already says.
- Add inline comments to every part that takes time to understand: formulas, bit codes, special cases, workarounds, and code that depends on the order of things.

  ```gml
  // Bad: Add 1 to the index
  _index++;

  // Good: Skip the first slot, it always holds the sword
  _index++;
  ```

- Do not commit commented-out code. Git remembers old versions.
- Do not write your name or the date in a comment. Git records both.

## Documentation (JSDoc)

**Every function needs a JSDoc comment**, including functions that are defined inside events and constructors. GameMaker shows it while you type, and Feather uses it to find mistakes. The only exception are small anonymous functions that are passed straight to another function.

```gml
/// @function food_hearts(_item_index)
/// @desc Returns how many hearts a food heals.
/// @param {Real} _item_index Variant of the item
/// @return {Real} Number of hearts
```

| Tag | When | Notes |
|-----|------|-------|
| `@function` | always | Name and parameters. Optional parameters go in `[brackets]`. |
| `@desc` | always | One or two sentences. Start with a verb: "Returns...", "Checks whether...", "Creates...". |
| `@constructor` | constructors | |
| `@self Id.Instance` | the function uses variables of the calling instance | |
| `@param {Type} _name` | for every parameter | Say what it means, its unit, and special values such as `-1`. |
| `@return {Type}` | if it returns a value | Mention special results such as `noone`. |

Common types: `Real`, `Bool`, `String`, `Array`, `Struct`, `Function`, `Any`, `Enum.ITEM_CLASS`, `Id.Instance`, `Id.DsList`, `Id.TileMapElement`, `Asset.GMObject`, `Asset.GMSprite`, `Asset.GMSound`.

Update the comment when you change the function. A wrong comment is worse than none.

## Scripts

Scripts are split by **topic** and by **kind**. The name tells you both:

| Script | Contains | Folder |
|--------|----------|--------|
| `scr_<topic>_data` | Enums, macros, global tables and the functions that fill them | `Scripts/Data` |
| `scr_<topic>_functions` | **Global** functions. They work the same no matter who calls them. | `Scripts/Global` |
| `scr_<topic>_instance_functions` | **Instance** functions. They read or change variables of the instance that calls them. | `Scripts/Instance` |

To choose between global and instance, ask: *does the function use a variable that belongs to the caller, such as `x`, `state` or `image_index`?* If so, it is an instance function and needs `@self Id.Instance`. If it only uses its parameters, local variables and `global.` variables, it is a global function.

- Never create a script for "other", "misc", "utils" or "helpers". Name the topic. If no topic fits, add a new one.
- Macros that the whole project needs are in `define_global_macros`.
- Code that only one event needs belongs in that event. Make a function when two places need the same code, or when a name makes a long event easier to read.
- Try to keep functions and events **under about 150 lines**. If one grows longer, move steps that have a clear purpose into functions with a name that says what they do, such as `dungeon_grid_step_zoom()`. Data tables and plain lookups, such as a `switch` that only returns values, may be longer.

## Events

- The first line of every event names the object and event. Create events describe the object, alarms say what they do:

  ```gml
  /// @description obj_enemy_rat Create Event - Rat
  /// @description obj_enemy_rat Step Event
  /// @description obj_enemy_rat Alarm 0 Event - Change state
  ```

- Set up every instance variable in the Create event.
- If the object has a parent, call `event_inherited()` first, unless you replace the parent's event on purpose.
- Keep drawing in Draw events and game logic in Step events.

## Folders

Every asset goes in the folder of its type, then into the folder that describes what it is for. See the [project structure](docs/PROJECT_STRUCTURE.md).

- Folder names use `Title Case` in the GameMaker project.
- Sprites, objects and scripts of the same thing use the same folder names.
- **No "misc", "other", "new" or "temp" folders**, neither in the game nor in the rest of the repository.

## Editor settings

- **GameMaker**: in the preferences of the code editor, set the tab size to 2 and turn on converting tabs to spaces. Keep Feather turned on.
- **Visual Studio Code** (for JSON, Markdown and scripts): use the [shared settings](https://github.com/zdoi-devs/dungeons-of-infinity/tree/ce-unstable/.vscode). VS Code offers to install the recommended extensions when you open the repository. One of them, *Nifty Team Settings*, applies `settings.shared.json`.
- **Prettier** (for JSON, Markdown, YAML and scripts): the rules are in `.prettierrc.json`, and VS Code uses them for *Format Document*. JSON is also formatted when you save. Prettier does not support GML, and `.prettierignore` keeps it away from the files that GameMaker writes.

# Project structure

This page explains how the GameMaker project in `game/` is organized and how the game runs. Read it before your first change. The rules for writing code are in the [code style](../CODE_STYLE.md).

## Folders

These are the folders you see in GameMaker's asset browser:

```
Objects/
  Actors/            Player, enemies, bosses, NPCs, items, projectiles
  Effects/           Short-lived visuals: explosions, sparkles, splashes
  Globals/           One of each: game, camera, renderer, music, debug overlays
  Level/             Doors, switches, traps, shops, lights, walls, liftable objects, arcades, the mines
  Parents/           Objects that others inherit from
  Screens/           Title, intro, menus, credits
  UI/                HUD, map, inventory, dialogue
Scripts/
  Data/              Enums, macros and tables
  Global/            Functions that work the same for every caller
  Instance/          Functions that use the variables of the calling instance
Sprites/             Same layout as Objects, plus Collision Masks and Tile Sets
Sounds/              Music and Sound Effects
Rooms/  Fonts/  Paths/  Sequences/  Shaders/  Tile Sets/  Notes/
Input/  XGASOFT/     Third-party libraries. See below.
SPC Player/          Plays SNES music and sound effects. See below.
```

`Data`, `Global` and `Instance` are divided into the same areas: Audio, Bosses, Data Structures, Dungeon, Enemies, Items, Level, Math, Minigames, NPCs, Player, Rendering, Session, System and UI. An area is left out where it would be empty.

### Enemy folders

Enemies are grouped by how they behave, with the same folders for objects and sprites:

| Folder | Enemies that... |
|--------|-----------------|
| `Airborne` | fly, float or drop from above |
| `Burrowing` | hide in the ground |
| `Generators` | stay in place and create projectiles or other enemies |
| `Jumping` | move in jumps |
| `Soldiers` | are soldiers, with their weapons |
| `Statues` | look like statues until they wake up or open |
| `Traps` | are hazards rather than creatures |
| `Walking` | walk or slide over the floor |
| `Unfinished` | have sprites and data, but no code yet |

### Third-party libraries

| Library | Where | What it does |
|---------|-------|--------------|
| Input | `Input/` in `game/` | Keyboard, mouse and gamepad controls |
| SPC Player | `SPC Player/` in `game/` | Emulates the sound chip of the SNES to play `.spc` files. It comes from [GMEXT-SPC](https://github.com/mysterypaintwo/GMEXT-SPC), so change it there and copy it over |
| GML+ and Xzip | `XGASOFT/` in `game/` | Extra functions, and compressed archives |
| SNAP | `Third Party/` in `editors/room-template-parser/` | Copies of structs |
| Retro Palette Swapper | `Third Party/` in `editors/dungeon-editor/` | Palette swaps |

Do not change how a library works. Fix problems in our own code, or report them to the author. Settings for Input are the exception: they are in `Input/00 Configuration`, and are meant to be edited.

The layout of these files was changed to match our formatting, so a new version from the author looks different in Git. To update a library, import the new version in GameMaker, restore our settings in `Input/00 Configuration`, and put the update in a Pull Request of its own.

### Editors

`editors/dungeon-editor/` and `editors/room-template-parser/` are separate GameMaker projects. They use the same folders, names and code style as the game. The fields they save are read by the game, so never rename a field written in `PascalCase` in only one place.

Both editors find the repository through their own project file, so run them from GameMaker. They write straight to `game/datafiles/data/`: the dungeon editor to `data_d`, and the room template parser to `data_r`. [Level editors](LEVEL_EDITORS.md) explains how to use them.

### Finding code

| You want to change... | Look in... |
|-----------------------|------------|
| How often something appears | `scr_spawn_chance_data` |
| What an enemy can do, and in which levels it appears | `scr_enemy_data` |
| The behavior of one enemy | its object, e.g. `obj_enemy_rat` |
| Behavior that all enemies share | `obj_enemy`, `scr_enemy_*` |
| Any text the player can read | `datafiles/data/text.xlsx`. See [Text](#text) |
| Item prices and effects | `scr_item_functions`, `scr_item_instance_functions` |
| Link's states and movement | `obj_link`, `scr_link_*` |
| Level generation | `scr_dungeon_*`, `scr_room_template_*` |
| What is placed in a room | `scr_special_object_instance_functions`, `scr_forced_special_object_instance_functions` |
| Menu pages | `obj_menu` (title), `obj_menu_game` (pause), `scr_menu_*` |
| Saved games and settings | `scr_user_functions`, `scr_user_instance_functions` |

## How the game runs

1. **`rm_init`** creates `obj_init`. It reads `options.ini`, loads all text with `text_init()`, sets up the window and calls `init_game()`, which loads the templates and fills all data tables.
2. **`rm_title`** shows the title screen.
3. **`rm_menu`** shows the title menu. The player picks a user, a character, challenges and starting gear.
4. **`rm_dungeon`** is where the game is played. Its creation code creates the global objects: `obj_render`, `obj_music`, `obj_hud`, `obj_link`, `obj_camera` and `obj_game`.
5. `obj_game` calls `dungeon_init_level()`, or restores the saved run. Every level is built inside `rm_dungeon`. There is no GameMaker room for each level.

### Levels

A level is made from two kinds of data files:

- **Dungeon templates** (`data_d`) describe the layout of a level: which rooms exist and how they connect. They are made with the dungeon editor in `editors/dungeon-editor/`.
- **Room templates** (`data_r`) describe the inside of a room: walls, stairs, water and the places where objects may appear. They are drawn in Tiled (`data/room-templates/`) and converted with `editors/room-template-parser/`.

The generator picks a dungeon template, chooses a room template with matching doors for each room, and flips or rotates it if needed. Then it draws the tiles and creates the objects.

`global.level` holds the current level, and `global.level.Rooms` its rooms. The macro `CURRENT_ROOM` stands for `global.level.Rooms[_room_index]`, so it needs a local variable or parameter named `_room_index`.

### Floors

A room can have two floors, `UPPER` and `LOWER`. Most layers exist twice, such as `Objs_Upper` and `Objs_Lower`. Objects store their floor in `floor_level`, and only touch things on the same floor. Use the `obj_collision*` functions instead of `place_meeting`, because they check the floor.

### Positions and height

Objects that can jump or be thrown have three positions:

- `x` and `y_base` are where the shadow is. Use them for collisions.
- `z` is the height above the ground.
- `y` is where the sprite is drawn. It is calculated from `y_base` and `z`.

Change the vertical position with `obj_set_y()`, so that all three stay correct.

### Pausing

`global.paused` stops the game while menus and dialogues are open. Every Step event of a moving object has to respect it. These macros do that:

| Macro | Use it in |
|-------|-----------|
| `PAUSE_CHECK` | enemies. Also stops them while they are stunned, frozen and so on. |
| `PAUSE_OBJ` | other objects with alarms |
| `PAUSE_IMAGE_EXIT` | objects without alarms |
| `PAUSE_IMAGE` | objects that only animate |

### Drawing

`pixel_render()` starts the shader that adds lighting, palette swaps and color tints. `pixel_render_dim()` does the same for objects that Link's lamp shines on. Call `shader_reset()` when you are done. `obj_render` draws the finished picture to the screen.

With the *ALttP Lighting* option (`global.alttp_lighting`), the shader does not darken anything and lights have no effect. `lighting_draw_darkness()` darkens the whole room instead, depending on how many torches are lit in it. While none are, only Link's lamp shines. Torches that are usually lit (`is_usually_lit` in `obj_torch`) start unlit. Each torch the player lights goes out after some time, except those of a puzzle. `burning_torches` of the room keeps their times, which only run while Link is in that room. With the better lamp, a lit torch in an adjacent room makes a dark room one level brighter until Link leaves it. Some rooms are always brighter (`min_lit_torches`), and each lit torch adds to that. The game freezes while the brightness changes (`global.lighting_is_freezing`). Between rooms, if one of them is dark, the screen fades to black and back instead of scrolling, and Link walks in place.

### Dialogue

A conversation is a small program stored in a grid named `db_script`. Each row is one step, such as `DB_SCRIPT_CODE.DIALOGUE`, `IF_GOTO` or `END`. `obj_dialogue_box` runs it. For a single message, use `msg_box()`.

### Sound

All sound goes through the functions in `scr_sound_functions`. Do not call `audio_play_sound()` and the like directly:

```gml
sound_play(SND_SECRET);
rain = sound_play(SND_RAIN, true, 0.3); // Looped, at 30% volume
sound_set_gain(rain, 0, 1000);
sound_stop(rain);                       // Or sound_stop(SND_RAIN) for all that play it
```

`scr_sound_data` has a name for every sound. It also lists the *players*, which are the ways a sound can be played. `scr_sound_asset_functions` is the one for sound assets (WAV, OGG and MP3), `scr_sound_spc_functions` the one for sound effects from SPC files (Super Nintendo music files), and `scr_sound_spc_song_functions` the one for songs from them. `sound_play()` uses the SPC players for every sound in `datafiles/data/sounds.json`, and the asset player for the others. A player for another format needs the same functions and an entry in `global.sound_players`. Nothing that plays sounds has to change.

To add a sound, import it into `Sounds` and add its name to `scr_sound_data`. For an SPC file, add it to `datafiles/spc/` (lowercase and without spaces, as GameMaker renames it that way on some systems) and to the Included Files in GameMaker, and describe the sound in `sounds.json` instead of importing one:

```json
"snd_door_unlock": {"Length": 0.65, "Parts": [
  {"File": "zelda3/sfx/3-14.spc", "Gain": 2.35},
  {"File": "zelda3/sfx/3-15.spc", "Gain": 2.35, "Delay": 0.16, "Length": 0.27, "Centered": true},
  {"File": "zelda3/sfx/3-15.spc", "Gain": 2.35, "Delay": 0.27, "Centered": true}
]}
```

- `Length`: seconds until the sound is over. When looped, it starts over each time this has passed, unless it has a `Repeat`.
- `Repeat`: seconds after which it starts over when looped, if that is not its `Length`. The values from *A Link to the Past* are a number of frames divided by 60.0988.
- `Endless`: `true` if the SPC file loops by itself, such as rain. When looped, it just plays on instead of starting over.
- `Parts`: the SPC files that make up the sound. They all start together, unless they have a `Delay` in seconds. If there are more than eight voices, later parts win.
- `Gain`: volume. 1 is as loud as the file, 2 is twice the amplitude. The `Gain` at the top of the file applies to everything, sound assets included. It leaves room for a song and several effects at full volume, so raising it can make them clip, or overflow the echo they share, which cracks.
- `MasterGain`: only at the top of the file, in decibels. It makes everything louder after the sound chip, so it does not affect the echo. To change how loud the game is, change this and not `Gain`. A limiter keeps it from clipping, but if it has to work often, loud moments sound squashed.
- `Pitch` and `Speed`: 1 if left out. 0.5 is an octave lower, or half as fast.
- `Length` of a part: seconds after which only this part ends, counted from the start of the sound.
- `Centered` of a part: `true` to always play it in the center. Other parts come from the left, center or right, depending on where on the screen the instance is that plays them.
- `Echo` of a part: `false` if it never uses the echo of the song.

Songs have entries of their own under `Songs`. Only one SPC song can play at a time, and a new one replaces it:

- `Gain`: as above.
- `Start`: seconds of the SPC file to skip.
- `Length`: seconds until the song is over if it is not looped. SPC files contain their intro and loop by themselves, so a song needs only one entry.
- `FadeOut`: how many seconds before that it starts to fade.
- `Background`: an SPC sound effect that repeats while the song plays. `Channel` is one that the song does not use.
- `EffectEcho`: `false` if sound effects get no echo during this song.
- `Echo`: changes the echo of the song, and so that of sound effects during it. Whatever is left out stays as the song has it.

```json
"Echo": {"Level": 100, "VolumeLeft": 40, "VolumeRight": 40, "Feedback": 50, "Delay": 4, "Filter": [127, 0, 0, 0, 0, 0, 0, 0], "ChannelsOn": [0], "ChannelsOff": [5, 6]}
```

- `Level`: how loud the echo is, from 0 to 100 percent of what it would be.
- `VolumeLeft`, `VolumeRight`, `Feedback`: from -128 to 127, as the Super Nintendo has them.
- `Delay`: from 0 to 15, in steps of 16 ms.
- `Filter`: the eight values of the filter that every repeat passes through, from -128 to 127.
- `ChannelsOn`, `ChannelsOff`: the channels, from 0 to 7, that always or never go to the echo.

The sound test in the repository of the SPC extension (`source/zdoi_sound_test`) plays everything in `sounds.json` the way the game does. You can change all of these values there while you listen, and save them to the file.

Sound effects use the echo of the song that is playing, as on the Super Nintendo. `Centered`, `Echo` and `EffectEcho` follow what *A Link to the Past* does. To choose for a single sound, give `sound_play()` a pan and an echo:

```gml
sound_play(SND_SECRET, false, 1, 1, 0, SPC_SFX_ECHO_ON); // In the center, with echo
```

No sound overlaps itself: `sound_play()` stops the old one first. If two objects play the same looped sound, only the last one is heard. A looped sound stays where it started, so call `sound_update_pan()` every step if its object moves, and end it with `sound_finish()` to let it ring out.

Sound effects from SPC files play on channels of their own, so the song keeps all of its notes. With the *SFX Cuts Off BGM* setting (`global.sfx_cuts_bgm`, off by default) they take over some of the song's channels instead, as on a Super Nintendo, which has only eight for both.

Songs that change with the level are started with `music_play()`.

### Text

All text that the player can read is in one Excel workbook, `game/datafiles/data/text.xlsx`. The game loads it when it starts. Each row is one text, and each language has its own column. The *Read Me* tab explains the columns and the special characters.

In code, use the key of the row, never the text itself:

```gml
msg_box(text_get("curse.task_completed"));
draw_text(_x, _y, text_get("ending.total_time", [_time])); // Fills in {0}
```

- Tables in `scr_*_data` store keys, because scripts run before the workbook is loaded. Call `text_get()` where the text is used.
- Write whole sentences with placeholders instead of joining parts, so that they can be translated.
- `text_get_lines()` reads numbered rows: `<key>.1`, `<key>.2` and so on.
- Villagers and signs in room templates use the ID of their object in Tiled: `npc.<name>.<id>.dialogue.<number>`, `npc.<name>.<id>.response.<number>` and `sign.room.<id>`. The workbook replaces the text in Tiled. The game only uses the text in Tiled if the workbook has no row for the object.
- Text that only appears while `DEBUG` is on stays in the code.

To add a language, write its name in the first empty header cell of every tab, and set `Language` in `options.ini` to that name. Texts without a translation use the `ENG` column. The fonts are sprites, so they need new images for letters that English doesn't have.

## Save data

The game writes `Users` (all user slots and saved runs) and `options.ini` to GameMaker's save folder.

**Existing saves must keep working.** Fields that are saved are written in `PascalCase`, and must not be renamed. Saved lists such as preferences and stats use enums as positions, so only add new members at the end. Update `user_verify_integrity()` when you add a field, so that older saves get it too.

## Example: adding an enemy

1. Create the sprites in the matching folder of `Sprites/Actors/Enemies`, named `spr_enemy_<name>...`.
2. Create `obj_enemy_<name>` in the same folder of `Objects/Actors/Enemies` with `obj_enemy` as its parent. A simple enemy to learn from is `obj_enemy_rat`.
3. Add it to `enemies_init_data()` with its energy, attack, reactions to weapons and levels.
4. Add its sprites to `enemy_update_sprite()`.
5. Add it to the lists in `spawn_enemies()`.
6. Test it in a level where it can appear. Try the sword, bombs and rods on it, open a menu while it moves, and lead it next to water, holes and walls.

*Before you start: new content usually belongs in a mod or a fork. See [Contributing](../CONTRIBUTING.md).*

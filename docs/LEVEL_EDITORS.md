# Level editors

The levels of the game are random, but they are put together from parts that people made. This page explains the two tools that make those parts, and the rules a part has to follow so that the generator can use it.

- [How the parts fit together](#how-the-parts-fit-together)
- [Before you start](#before-you-start)
- [Dungeon editor](#dungeon-editor)
- [Rules for dungeon templates](#rules-for-dungeon-templates)
- [Room templates in Tiled](#room-templates-in-tiled)
- [Room template parser](#room-template-parser)
  - [Image of all room maps](#image-of-all-room-maps)
- [Rules for room templates](#rules-for-room-templates)
- [Test your changes](#test-your-changes)
- [Problems and causes](#problems-and-causes)

## How the parts fit together

| Part | Answers | Made with | Saved in |
|------|---------|-----------|----------|
| **Dungeon template** | Which rooms are there, how are they connected, and what is each room for? | Dungeon editor | `game/datafiles/data/data_d` |
| **Room template** | What does the inside of one room look like, and where may things appear? | Tiled, then the room template parser | `data/room-templates/*.json`, then `game/datafiles/data/data_r` |

When a level starts, the game:

1. Picks a dungeon template of the right class, and flips or rotates the whole dungeon.
2. Decides for each room which class of room template it needs. See [which class a room uses](#which-class-a-room-uses).
3. Tries the room templates of that class in random order, in every allowed flip and rotation, until the doors, the section and the zones fit.
4. Draws the room and fills it with objects and enemies.

A dungeon template does not choose a room template. It only sets the conditions, so every room needs at least one room template that can meet them.

## Before you start

- Open the projects in GameMaker and run them from there. They find the repository through their own project file.
- **Both tools overwrite the data files of the game.** Commit your work first, so that you can go back.
- Room templates need [Tiled](https://www.mapeditor.org/). See [tools](../tools/README.md) for the version.

## Dungeon editor

Project: `editors/dungeon-editor/Dungeon Editor.yyp`

The grid shows the whole dungeon, with up to 8x8 cells. The large room shows the doors of the selected room.

**There is no autosave.** Press `Ctrl` + `S` to save. `Esc` closes the editor without saving, after a question. Press `Y` or `N` to answer.

### Dungeons

| Control | What it does |
|---------|--------------|
| Castle, Basement, Jails, ... | Opens another class of dungeons |
| `<` `>`, `<<` `>>`, `\|<` `>\|` | Goes 1 dungeon, 10 dungeons, or to the first or last dungeon |
| New Dungeon | Adds an empty dungeon at the end of the class |
| Del Dungeon | Deletes the open dungeon, after a question |
| `^` `v` `<` `>` (as a cross) | Moves the whole dungeon by one cell |
| Indexes | Shows the index of each room instead of its content |
| Mouse wheel, middle mouse button | Zooms and moves the grid. Reset View goes back |

### Rooms

| Control | What it does |
|---------|--------------|
| 1x1, 1x2, 2x1, 2x2 | Sets the size of new rooms, as width x height |
| Click a free cell | Adds a room |
| Click a room | Selects it |
| Del Room | Deletes the selected room, and the doors that lead to it |

### Doors

Every room has 24 door positions, numbered clockwise. The lower floor uses the same places as the upper floor, plus 12.

| Side | Upper floor | Lower floor |
|------|-------------|-------------|
| Top, from left to right | 11, 12, 1 | 23, 24, 13 |
| Right, from top to bottom | 2, 3, 4 | 14, 15, 16 |
| Bottom, from left to right | 7, 6, 5 | 19, 18, 17 |
| Left, from top to bottom | 10, 9, 8 | 22, 21, 20 |

| Control | What it does |
|---------|--------------|
| Left-click an empty position | Adds a door, and the matching door in the next room. If there is no room yet, a room is added too |
| `Ctrl` + left-click | Adds a door without adding a room. Use it for the entrance and exit |
| Left-click the selected door | Changes its status: open, closed, locked, entrance, exit |
| Right-click a door | Deletes the door on both sides |
| Lower Floor | Shows positions 13 to 24 |

Nothing happens if the two rooms can't connect at that position. This can happen next to rooms that are two cells wide or high.

### Sections

A section is a part of the room that is separated by rails or by colored switch blocks. The buttons show the 30 shapes, and only those that fit the size of the room. [Sections.jpg](design/Sections.jpg) shows their numbers.

Click a shape to put it in the room, then choose rails or one of the two block colors. Sections 25 to 30 have no such choice. *Del Sct* removes the section.

### Special objects

A room can have one special object. Click its button again to remove it. If a section is active (green), the object goes into the section. Otherwise it goes into the main part of the room.

The editor only offers the objects that the open class supports:

| Class | Key | Crystal | Door switch | Enemy trap | Warp | Special room | Boss | House | Jail, jail key |
|-------|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Castle | x | | | | | x | | | |
| Basement | x | | x | | | x | | | |
| Jails | x | | x | x | | x | x | | x |
| Cat/Sew | x | x | x | x | | x | | | |
| Boss/Ruins | x | x | x | x | x | x | x | | |
| Aghanim | x | x | x | x | x | x | | | |
| Special | | | | | | x | | x | |

A special room becomes a shop, treasure room, fairy room and so on. The game picks which one.

To set where a warp leads, select the room with the warp, click *Set Warp*, then click the room it leads to. *Clear Warp* removes the destination.

### Quick tests

The keys `F1` to `F4` are free for your own tests while you work on the editor. A key without a test shows a message. To use one, open the Create event of `obj_main` and give the key a function:

```gml
test_actions[0] = function() { // F1
  show_debug_message(json_stringify(global.data_dungeons[global.dungeon_class][global.dungeon_index]));
};
```

This example writes the open dungeon to the output window of GameMaker. To use more keys, add more entries: `test_actions[4]` is `F5`, and so on. Don't commit your tests.

## Rules for dungeon templates

The editor does not check these rules. All templates of the first six classes follow the first two.

- **Three entrances and three exits.** The dungeon is flipped or rotated, and levels start at the bottom or at the top in turns. Add an entrance on the bottom, left and right side of the dungeon, and an exit on the top, left and right side. The game uses the pair that fits and ignores the others.
- **Three boss rooms** in the classes Jails and Boss/Ruins, one behind each exit, for the same reason.
- **One key for each locked door.** The Jails class is an exception, because it also has jail keys.
- **A closed or locked door is only set on one side.** Set the status in the room where Link should find the door shut, and leave the other side open.
- **A closed door needs a way to open it.** Think about the order in which Link can reach the keys and switches.
- **2x2 rooms only work in the Special class.** The other classes have no room templates of that size.

### The Special class

The game uses these dungeons by their index, so **never delete or reorder them**:

| Index | Level |
|-------|-------|
| 0 | Start |
| 1 | Aghanim's last level |
| 2 | Village |
| 3 | Mines |
| 4 | Save room |

They are never flipped or rotated. The village and the mines also tie single rooms to a position on the grid, see `room_struct_pick_special_object` in the game.

## Room templates in Tiled

Files: `data/room-templates/Room Templates <class>.json`

There is one file for each class of room templates, and each file holds many rooms next to each other. All files use the tileset `RoomTemplateTileset.json`, with the pictures from `Tiled Objects/`. The pictures only show what an object is. The game draws its own tiles.

There used to be a separate room editor in `editors/template-editor/`. It was removed because it was never finished: it could not save or load rooms, and Tiled does its job. You can still find it in the first commit, `f81022b4`.

### Classes

| File | Used for | Room sizes |
|------|----------|------------|
| Main Upper | Rooms with doors on the upper floor only | [Halves](#halves) of 1x1 and 1x2 |
| Main Lower | Rooms with doors on the lower floor only | [Halves](#halves) of 1x1 and 1x2 |
| Stairs | Rooms with doors on both floors | 1x1. 1x2 and 2x1 are possible, but there are none yet |
| Jails | Rooms with a jail or a jail key | 1x1, 1x2, 2x1 |
| Obstacles | Rooms with blocks, moving floors or spike blocks | 1x1 |
| Sections | Rooms that are built around a section | 1x1 |
| Special | Shops, treasure rooms, fairy rooms and so on | 1x1 |
| Other | Boss, start, save and other unique rooms | Any |
| Village, Mines | The rooms and houses of these levels | Any |

### Which class a room uses

The game checks these from top to bottom:

1. A special object decides for special rooms, jails, jail keys, houses and bosses.
2. A 1x1 room with a section above 20 uses *Sections*. With a section from 1 to 20 and rails, this happens by chance.
3. Otherwise the doors decide: upper floor only is *Main Upper* or by chance *Obstacles*, lower floor only is *Main Lower*, and both floors is *Stairs*.

The code is in `dungeon_create_struct_room`.

### Layers

- **`Rooms`** is always the first layer. It has one rectangle for each room. One grid cell of the dungeon is 256x256 pixels.
- The other layers hold the objects, such as `WallsUpper`, `Water` or `Doors`.
- The **`Sections`** group holds the places where the game may put things, such as `Enemies`, `Pots`, `Treasures` or `Crystals`. The game picks from them at random, so add more places than a room needs. The classes Special, Other, Village and Mines don't have this group.

**Never add, delete, rename or reorder layers in Tiled only.** The parser finds them by their position. The order is written down in the creation code of `rm_main` in the parser, and in `room_templates_load` in the game.

### Add a room

It is easiest to copy a similar room with all its objects, and to change the copy.

1. Draw a rectangle for the room in the `Rooms` layer, in the size of the room.
2. In the classes Obstacles, Special, Other, Village and Mines, set its *Class* (called *Type* in older versions of Tiled) to the sub class, such as `Blocks`, `Shop` or `House`. The names are in the `switch` of `room_templates_parse`.
3. Add the properties the room needs. See [below](#properties-of-a-room).
4. Place the objects on their layers. Keep to the 8x8 grid, and only rotate by 90 degrees.
5. **Give every object a property named `Room`** of the type *object* that points to the rectangle of its room. After you copy a room, change it for every object of the copy.

Doors have to be at the exact place of one of the 24 door positions. They are listed in `data_init_door_coordinates` in the parser. Add a door everywhere a door could be, not only where you want one. The game only builds the doors that the dungeon needs, and a room with more possible doors fits in more places.

### Halves

Rooms in *Main Upper* and *Main Lower* are only drawn as their top half: 256x128 pixels for a 1x1 room, and 256x256 for a 1x2 room. The parser flips halves and joins them in pairs, so a few halves become many rooms. A 2x1 room is a rotated 1x2 room.

Each half needs two objects on the layer `SplitConnections`. They mark where the walls meet the other half. Two halves are only joined if both objects are at the same place.

### Properties of a room

| Property | Classes | Meaning |
|----------|---------|---------|
| `Symetry` | Main, Stairs, Jails | See the table below. The name is misspelled in all files, so keep it that way |
| `Split_MainSectionIDs` | Main | Sections that can be used in this half, as four numbers. See [below](#sections-in-a-half) |
| `BuiltInSection` | Sections | Number of the section the room is built around |
| `SwitchBlock` | Sections | The section can also have switch blocks |
| `NoBossAdjacent` | Main | Don't use the room next to a boss room |
| `NoFlyingEnemies`, `NoJumpingEnemies` | Stairs, Sections | Keep these enemies out of the room |
| `ForceWallTheme`, `ForceFloorTheme` | Other, Village, Mines | Always use this theme. `ForceFloorTheme_Upper` and `_Lower` set one floor |
| `House_MapGridX`, `House_MapGridY` | Village, Mines | Grid position of the house in the dungeon template |

Properties without a value only need to exist.

| `Symetry` | Main | Stairs, Jails |
|-----------|------|---------------|
| `0` | Not symmetrical. Two halves with `0` are joined twice, and the second time one half is also mirrored | Not symmetrical |
| `1` | Symmetrical from left to right | The same. The game doesn't mirror the room, as it would look the same |
| `2` | Fully symmetrical | Not used |
| `-1` | Not symmetrical, but the half must not be mirrored, because its connections would no longer fit | Not used |

### Sections in a half

The `Sections` group of *Main Upper* has five groups: `Main`, and one for each family of sections. Sections of the same family can be turned into each other by flipping and rotating.

The four numbers of `Split_MainSectionIDs` belong to the last four groups. `1,2,9,17` means that the objects in `1-3-6-8` are made for section 1, those in `2-4-5-7` for section 2, and so on. `0` means that the half has no section of that family.

Objects in the group `Main` are used if the room has no section.

### Zones

An object on the layer `Zones` marks an area that Link can only reach from certain doors, for example because water or spikes divide the room. A zone holds every door that it touches.

The game uses zones to avoid rooms with areas that are cut off. At most one zone may be left without a door, and only if there is a reason to go there, such as a key, crystal, warp or bonus treasure. Set the *Class* of a zone to `NoObjects` if it must always have a door.

Rooms without divided areas don't need zones.

### Properties of objects

| Property | On | Meaning |
|----------|----|---------|
| `DoorsFrom`, `DoorsTo` | Carpets | Door positions that the carpet connects, separated by commas |
| `NoDecor` | `WallsUpper` | No decoration on this wall |
| `NoPrisoner` | `Jails` | The jail stays without a prisoner |
| `LavaPit` | Pits and their walls | The pit is filled with lava |

There are more, mostly for single rooms. Search the game for the name of a property to see what it does.

### Hookshot targets

`HookshotTarget` is a solid block that the hookshot can pull Link to. Put it on the layer `Objs`, which only the classes Jails, Special, Other, Village and Mines have. It can be resized.

- It only pulls Link if the QoL option *Hookshot Pulls Link* is on. Otherwise it is a normal block. A player can also be without the hookshot, so never make a target the only way to go on.
- Link stops right in front of it. Leave at least 2x2 tiles of floor there, or he falls into the hole that he was pulled over.
- The hookshot reaches about 110 pixels.

## Room template parser

Project: `editors/room-template-parser/Room Templates.yyp`

Save your files in Tiled as JSON, then run the project. It shows *Parsing...*, writes `data_r` and closes by itself. There is nothing to click.

It reads all files, and for each room it:

1. Collects the objects of the room and makes their positions relative to it.
2. Joins the [halves](#halves).
3. Works out for every flip and rotation which doors the room can have, and which zones they lead to. [Room Transforms.jpg](design/Room%20Transforms.jpg) shows the flips and rotations.

`data_r` is made by the parser. Never edit it by hand, because the next run overwrites it. **Always commit it together with the Tiled files.**

### Image of all room maps

The parser and the game can both save an image with the maps of all 1x1 rooms of *Main Upper*, after the halves are joined. Use it to check at a glance which room shapes there are. It is turned off by default.

1. Open `scr_room_template_data` in the project you want to use, and turn on the macro:

   ```gml
   #macro ROOM_TEMPLATE_SAVE_IMAGE_SHEET true
   ```

2. Run the project. The parser saves the image after it wrote `data_r`, and the game saves it while it starts.
3. Open `TemplateSheet.png` in the save folder of that project. On Windows, this is a folder in `%LOCALAPPDATA%`.
4. **Set the macro back to `false` before you commit.**

Each project has its own macro, so turning it on in one does not change the other. The image from the parser shows the rooms you just parsed. The image from the game shows the rooms in the `data_r` that the game loaded.

## Rules for room templates

- Every combination of doors in the dungeon templates needs a room template that fits. Rooms with many possible doors help the most.
- Don't draw anything that only makes sense in one direction, unless the class is never turned:

  | Class | The game may |
  |-------|--------------|
  | Main Upper, Main Lower, Obstacles, Sections | flip and rotate the room |
  | Stairs | flip the room, but not rotate it |
  | Jails | mirror the room from left to right |
  | Special, Other, Village, Mines | only use it as it is drawn |

- Keep the way between all doors free, or use zones.

## Test your changes

1. Check in Git which data files changed.
2. Start a new game, and play the levels that use your class:

   | Dungeon class | Levels |
   |---------------|--------|
   | Castle | Castle |
   | Basement | Castle Basement |
   | Jails | Castle Jails |
   | Cat/Sew | Catacombs, Sewers |
   | Boss/Ruins | Lanmola's Lair, Ruins, Water Temple, Moldorm's Lair |
   | Aghanim | Aghanim, first fight |

3. Start the level several times. The template, its rotation and the rooms are different each time.

If you set the macro `DEBUG` of the game to `true`, the error message says which dungeon template and which room has no room template that fits.

## Problems and causes

| Problem | Likely cause |
|---------|--------------|
| The parser says *Room ID not found* | An object has no `Room` property. Use the ID in the message to find it in Tiled |
| The parser crashes | A layer was added, removed or moved, `Room` points to something that isn't a room, or the *Class* of a room is missing or misspelled |
| An object is in the wrong room, or far outside | Its `Room` property still points to the room it was copied from |
| A room never appears in the game | Its doors are not exactly at a door position, or its zones have no doors |
| The game says that a room has no suitable template | No room template has all the doors that the room needs, in its size and with its section |

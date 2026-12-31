# Zelda: Dungeons of Infinity

Source code and development assets for Dungeons of Infinity and its editors, all developed originally by Justin Bohemier and maintained by the fan community.

# ZDOI Discord Server
https://discord.gg/2FY2G63VXa

## Layout

```
game/                      GameMaker project for the game (Zelda.yyp)
editors/
  dungeon-editor/          GameMaker project: edits dungeon layouts (data_d)
  room-template-parser/    GameMaker project: converts Tiled JSON to data_r
data/
  room-templates/          Tiled room template maps (*.json) + "Tiled Objects" images
  sample-saves/            Example save/user data for testing
art/                       Art sources, one folder per subject (characters, items, tileset, title, ...)
  reference/               Sprite sheets and screenshots used as reference
docs/                      Project structure, game manual sources, design diagrams, screenshots, reference material
licenses/                  Licenses of the source code and artwork
resources/                 Files and scripts for building and releasing
tools/                     List of external tools (binaries not included)
```

## Contributing

| Read this | To learn |
|-----------|----------|
| [Contributing](CONTRIBUTING.md) | What we accept, and how to submit it |
| [Code style](CODE_STYLE.md) | How to format, name and document code |
| [Project structure](docs/PROJECT_STRUCTURE.md) | Where things are, and how the game works |
| [Level editors](docs/LEVEL_EDITORS.md) | How to make dungeons and rooms for the level generator |
| [Branches](BRANCHES.md) | How a change gets into a release |
| [Building](BUILDING.md) | How to run the game from source |
| [Instructions for AI tools](AGENTS.md) | What AI tools may and may not do here |

# Original Archives
The original version of this repo is separately hosted at the sites below, if you need them for any reason:

* Archive.org: https://archive.org/details/dungeons-of-infinity-src-1.2.1
* Personal Mirror: https://castie.ddns.net/zdoi/dungeons-of-infinity-1.2.1-src.zip

## GameMaker versions

These are the versions each project was last saved and built with (taken from
each `.yyp` file's `MetaData.IDEVersion`; runtime pairings from GameMaker's
release feed). For preservation purposes, I'm documenting them as v1.2.1/stable before we update and maintain the main branch.

| Project | IDE | Runtime | Last shipped build |
|---------|-----|---------|--------------------|
| `game/Zelda.yyp` | 2024.13.1.193 | 2024.13.1.242 | v1.2.1.0 (Windows) |
| `editors/dungeon-editor/Dungeon Editor.yyp` | 2024.13.1.193 | 2024.13.1.242 | Windows, VM |
| `editors/room-template-parser/Room Templates.yyp` | 2024.13.1.193 | 2024.13.1.242 | Windows, VM |

The old room template editor (`editors/template-editor/`, IDE 2023.11.0.121, runtime 2023.11.0.157) was removed because it was never finished, and rooms are made in Tiled instead. Its files are still in the first commit, `f81022b4`.

Older versions of Game Maker can be downloaded from https://releases.gamemaker.io/.

# Windows
## Run from Release
- Get [latest release](https://github.com/zdoi-devs/dungeons-of-infinity/releases). Use the Windows executable, ending in `windows-amd64.zip`.

## Build from Source
- Get [GameMaker](https://gamemaker.io)
- Get the [latest source](https://github.com/zdoi-devs/dungeons-of-infinity) from `main` for the latest released code and `ce-stable` for the latest stable code.
  - Other branches are not guaranteed to be stable.
- File `->` Open Project, select `game/Zelda.yyp`
  - Build `->` Run

Every build also copies the `VERSION` macro from `define_global_macros` to `resources/app/manifests/app_version.txt`, so only change the version in the macro. `game/pre_build_step.bat` does this on Windows, and `game/pre_build_step.sh` on macOS and Linux.

# Linux
- Get [Steam](https://store.steampowered.com)
- Get [latest release](https://github.com/zdoi-devs/dungeons-of-infinity/releases). Use the Windows executable, ending in `windows-amd64.zip`.
- Add `Dungeons of Infinity.exe` as a "non-Steam game."
  - Open Settings, select the Compatibility tab, and select the latest one. "Experimental" has worked in the past.
  - *This process has been recommended from the Metroid Prime Origins community.*

# Android
- We do not yet have reliable instructions for mobile versions of the game.

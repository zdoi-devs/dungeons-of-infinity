/// @function gurus_get_type()
/// @desc Returns the color of the Guru bars for the current level.
/// @return {Real} Frame of the Guru sprite
function gurus_get_type() {
  switch (global.level.Index) {
    case DUNGEON_LEVEL.WATER_TEMPLE:
      return 1;

    case DUNGEON_LEVEL.MOLDORMS_LAIR:
    case DUNGEON_LEVEL.AGHANIM1:
      return 2;
  }

  return 0;
}

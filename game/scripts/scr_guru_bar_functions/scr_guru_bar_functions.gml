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

/// @function guru_get_offset_alttp(_ratio, _index)
/// @desc Returns how far a fireball is from the center of its Guru bar along one axis, in whole pixels like in A
/// Link to the Past. The inner fireballs are rounded down, so the bar is not perfectly straight.
/// @param {Real} _ratio Cosine or sine of the angle
/// @param {Real} _index Index of the fireball, from 0 for the innermost to 3
/// @return {Real} Distance in pixels
function guru_get_offset_alttp(_ratio, _index) {
  var _outer_distance = floor(GURU_BAR_RADIUS * abs(_ratio) + 0.5);
  return sign(_ratio) * ((_outer_distance * (_index + 1)) div 4);
}

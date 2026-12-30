/// @function map_direction_pendant_active()
/// @desc Checks whether the Pendant of Direction reveals the map. It does not work in the starting area,
/// whose map was not designed to be revealed.
/// @return {Bool} True if the whole map is visible
function map_direction_pendant_active() {
  return pendant_check(PENDANT.DIRECTION) && global.level.Index != DUNGEON_LEVEL.START;
}

/// @function map_get_coordinate_small(i)
/// @desc Converts a room coordinate to the small map.
/// @param {Real} i X or y position in room pixels
/// @return {Real} Coordinate on the small map
function map_get_coordinate_small(i) {
  // Translates a real-world coordinate (x or y) to the relative small map coordinate
  return round(i / 32);
}

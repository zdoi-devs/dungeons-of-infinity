/// @function on_stairs(_x, _y)
/// @desc Checks whether a position is on stairs.
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @return {Real} Direction the stairs face, or DIR_NONE
function on_stairs(_x, _y) {
  var _tiles_y = global.level.Rooms[global.current_room_index].forced_theme == -1 ? LEVEL_TILES_Y + 2 : (6 + global.level.Rooms[global.current_room_index].forced_theme * 6);
  if (collide_tile_block(global.tmid_walls_lower, _x, _y, 54, _tiles_y, 2, 4))
    return DIR_TOP;
  if (collide_tile_block(global.tmid_walls_lower, _x, _y, 56, _tiles_y, 2, 4))
    return DIR_BOTTOM;

  return DIR_NONE;
}

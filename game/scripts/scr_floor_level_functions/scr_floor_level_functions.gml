/// @function get_floor_level_string()
/// @desc Returns the name of a floor. Pass either a floor level (LOWER, UPPER or UPPER_LOWER), or an x
/// and y position.
/// @return {String} "Lower" or "Upper", as used in layer names
function get_floor_level_string() {
  // Return the string for floor level based either on macro ID value, or x/y position

  if (argument_count == 1) {
    // Argument is floor level macro ID (UPPER, UPPERLOWER, LOWER)
    var _floor_level = argument[0];
    return _floor_level == LOWER ? "Lower" : "Upper";
  } else if (argument_count == 2) {
    // Arguments are x/y position
    var _x = argument[0];
    var _y = argument[1];

    // Return either "Upper" or "Lower" depending if floor tile exists on upper floor at x,y
    if (tilemap_get_at_pixel(global.tmid_floor_upper, _x, _y) != 0)
      return "Upper";
    else
      return "Lower";
  }
}

/// @function get_floor_level_id()
/// @desc Returns a floor level. Pass either a floor name ("Lower" or "Upper"), or an x and y position.
/// @return {Real} LOWER or UPPER
function get_floor_level_id() {
  // Returns the floor_level value from the string or position

  if (argument_count == 1) {
    // Argument is floor level str
    var _floor_level = argument[0];
    return _floor_level == "Upper" ? UPPER : LOWER;
  } else if (argument_count == 2) {
    // Arguments are x/y position
    var _x = argument[0];
    var _y = argument[1];

    // Return either "Upper" or "Lower" depending if floor tile exists on upper floor at x,y
    if (tilemap_get_at_pixel(global.tmid_floor_upper, _x, _y) != 0)
      return UPPER;
    else
      return LOWER;
  }
}

/// @function get_floor_level_tmid(_tm_string, _x, _y)
/// @desc Returns the tilemap that belongs to the floor at a position.
/// @param {String} _tm_string Layer name without its floor suffix (e.g. "Tiles_Walls")
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @return {Id.TileMapElement} The tilemap
function get_floor_level_tmid(_tm_string, _x, _y) {
  // Returns the Upper or Lower TMID for a point x,y for TM string name.

  var _floor_level_str = get_floor_level_string(_x, _y);

  return layer_tilemap_get_id(layer_get_id(_tm_string + "_" + _floor_level_str));
}

/// @function draw_floor_trim(_wall_level, _x, _y, _tile_x, _tile_y)
/// @desc Draws the shaded edge where the floor meets a wall.
/// @param {Real} _wall_level 0 for the upper floor, 1 for the lower floor
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Real} _tile_x X position of the tile
/// @param {Real} _tile_y Y position of the tile
function draw_floor_trim(_wall_level, _x, _y, _tile_x, _tile_y) {
  var _floor_layer, _water_layer;
  if (_wall_level == 0) {
    _floor_layer = global.tmid_floor_upper;
    _water_layer = global.tmid_water_upper;
  } else {
    _floor_layer = global.tmid_floor_lower;
    _water_layer = global.tmid_water_lower;
  }

  if (tilemap_get_at_pixel(_floor_layer, _x, _y) != 0) {
    tilemap_set_at_pixel(_floor_layer, get_tile_id(_tile_x, _tile_y), _x, _y);
    // Clear any blood or bones that may have been drawn in floor draw function which would be on water layer above
    tilemap_set_at_pixel(_water_layer, 0, _x, _y);
  }
}

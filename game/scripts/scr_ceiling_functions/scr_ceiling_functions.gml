/// @function dungeon_draw_ceiling(_tile_id, _tile_x, _tile_y, _min_tile_x, _min_tile_y, _max_tile_x, _max_tile_y)
/// @desc Fills the ceiling around the rooms with a recursive flood fill.
/// @param {Real} _tile_id Tile index in the tileset
/// @param {Real} _tile_x X position of the tile
/// @param {Real} _tile_y Y position of the tile
/// @param {Real} _min_tile_x Left tile where the fill stops
/// @param {Real} _min_tile_y Top tile where the fill stops
/// @param {Real} _max_tile_x Right tile where the fill stops
/// @param {Real} _max_tile_y Bottom tile where the fill stops
function dungeon_draw_ceiling(_tile_id, _tile_x, _tile_y, _min_tile_x, _min_tile_y, _max_tile_x, _max_tile_y) {
  // fill-in ceiling using recursive flood fill algorithm. 3rd and 4th arguments are boundaries where filling stops.

  tilemap_set_at_pixel(global.tmid_tiles_ceiling, _tile_id, _tile_x * 8, _tile_y * 8);

  tilemap_set_at_pixel(global.tmid_walls_lower, 0, _tile_x * 8, _tile_y * 8);
  tilemap_set_at_pixel(global.tmid_walls_upper, 0, _tile_x * 8, _tile_y * 8);

  if (_tile_x + 1 < _max_tile_x && tilemap_get_at_pixel(global.tmid_walls_upper, (_tile_x + 1) * 8, _tile_y * 8) == 0 && tilemap_get_at_pixel(global.tmid_tiles_ceiling, (_tile_x + 1) * 8, _tile_y * 8) == 0)
    dungeon_draw_ceiling(_tile_id, _tile_x + 1, _tile_y, _min_tile_x, _min_tile_y, _max_tile_x, _max_tile_y);

  if (_tile_x - 1 > _min_tile_x && tilemap_get_at_pixel(global.tmid_walls_upper, (_tile_x - 1) * 8, _tile_y * 8) == 0 && tilemap_get_at_pixel(global.tmid_tiles_ceiling, (_tile_x - 1) * 8, _tile_y * 8) == 0)
    dungeon_draw_ceiling(_tile_id, _tile_x - 1, _tile_y, _min_tile_x, _min_tile_y, _max_tile_x, _max_tile_y);

  if (_tile_y + 1 < _max_tile_y && tilemap_get_at_pixel(global.tmid_walls_upper, _tile_x * 8, (_tile_y + 1) * 8) == 0 && tilemap_get_at_pixel(global.tmid_tiles_ceiling, _tile_x * 8, (_tile_y + 1) * 8) == 0)
    dungeon_draw_ceiling(_tile_id, _tile_x, _tile_y + 1, _min_tile_x, _min_tile_y, _max_tile_x, _max_tile_y);

  if (_tile_y - 1 > _min_tile_y && tilemap_get_at_pixel(global.tmid_walls_upper, _tile_x * 8, (_tile_y - 1) * 8) == 0 && tilemap_get_at_pixel(global.tmid_tiles_ceiling, _tile_x * 8, (_tile_y - 1) * 8) == 0)
    dungeon_draw_ceiling(_tile_id, _tile_x, _tile_y - 1, _min_tile_x, _min_tile_y, _max_tile_x, _max_tile_y);
}

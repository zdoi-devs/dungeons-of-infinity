/// @function dungeon_draw_floor_decor(_x, _y, _decor_type)
/// @desc Draws a random floor decoration, such as blood or bones, on the water layer.
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Enum.FLOOR_DECOR} _decor_type Kind of decoration
function dungeon_draw_floor_decor(_x, _y, _decor_type) {
  var _tile_start_x, _tile_start_y, _tiles;
  switch (_decor_type) {
    case FLOOR_DECOR.BLOOD:
      _tile_start_x = 104;
      _tile_start_y = 0;
      _tiles = 3;
      break;

    case FLOOR_DECOR.BONES:
      _tile_start_x = 104;
      _tile_start_y = 2;
      _tiles = 4;
      break;

    case FLOOR_DECOR.BLOOD_BONES:
      _tile_start_x = 110;
      _tile_start_y = 0;
      _tiles = 3;
      break;

    case FLOOR_DECOR.GRASS:
      _tile_start_x = 112;
      _tile_start_y = 2;
      _tiles = 4;
      break;
  }

  var _tile_x = _tile_start_x + (irandom(_tiles - 1) * 2);
  var _mirror = flip_coin_bool();
  draw_tile_block(global.tmid_water_lower, _x, _y, _tile_x, _tile_start_y, 2, 2, _mirror);
  draw_tile_block(global.tmid_water_upper, _x, _y, _tile_x, _tile_start_y, 2, 2, _mirror);
}

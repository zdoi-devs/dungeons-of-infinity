/// @function dungeon_draw_extra_ceilings(_room_index)
/// @desc Draws the additional ceiling pieces listed in the room template.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_draw_extra_ceilings(_room_index) {
  if (!variable_struct_exists(CURRENT_ROOM.Template, "ExtraCeilings"))
    exit;

  var _tiles_y = (global.level.Index == DUNGEON_LEVEL.AGHANIM2 ? LEVEL_TILES_Y_AGHANIM2 : LEVEL_TILES_Y);

  var _tmid;
  for (var _extra_ceiling_index = 0; _extra_ceiling_index < array_length(CURRENT_ROOM.Template.ExtraCeilings); _extra_ceiling_index++) {
    var _obj = CURRENT_ROOM.Template.ExtraCeilings[_extra_ceiling_index];
    var _tl_corner_x = CURRENT_ROOM.x + _obj.x;
    var _tl_corner_y = CURRENT_ROOM.y + _obj.y;
    var _tile_w = _obj.width / 8;
    var _tile_h = _obj.height / 8;
    var _properties_array = _obj.properties;

    if (get_property_value(_properties_array, "Boss") != -1) {
      // Clear the existing ceiling and place this ceiling at a lower layer so it doesn't cover the bosses who jump high and the crystal falling
      clear_tile_block(global.tmid_tiles_ceiling, _tl_corner_x, _tl_corner_y, _tile_w, _tile_h);
      _tmid = global.tmid_decor_upper;
    } else if (get_property_value(_properties_array, "Higher") != -1) {
      _tmid = global.tmid_tiles_higher;
    } else {
      _tmid = global.tmid_tiles_ceiling;
    }

    for (var _y = 0; _y < _tile_h; _y++) {
      for (var _x = 0; _x < _tile_w; _x++)
        draw_tile_block(_tmid, _tl_corner_x + (_x * 8), _tl_corner_y + (_y * 8), 8, _tiles_y + 2, 1, 1);
    }
  }
}

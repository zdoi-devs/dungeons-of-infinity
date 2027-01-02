/// @function dungeon_draw_water(_room_index)
/// @desc Draws the water of a room from its template.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_draw_water(_room_index) {
  if (global.spawned_carpets)
    exit;

  if (!variable_struct_exists(CURRENT_ROOM.Template, "Water"))
    exit;

  CURRENT_ROOM.Water = false;

  if (!global.gore && global.level.Index == DUNGEON_LEVEL.AGHANIM1)
    exit;

  var _random_water = true; // If false then all the water in the template is used

  switch (global.level.Index) {
    case DUNGEON_LEVEL.CASTLE_JAILS:
      if (!CURRENT_ROOM.wet_bandits)
        break;
      CURRENT_ROOM.Water = true;
      _random_water = false;
      break;

    case DUNGEON_LEVEL.SEWERS:
    case DUNGEON_LEVEL.WATER_TEMPLE:
    case DUNGEON_LEVEL.AGHANIM1:
      CURRENT_ROOM.Water = chance_roll(CHANCE_WATER_IN_ROOM);
      break;

    case DUNGEON_LEVEL.VILLAGE:
    case DUNGEON_LEVEL.MINES:
      CURRENT_ROOM.Water = true;
      _random_water = false;
      break;
  }

  var _water_tile_s = WATER_TILE_S;

  if (template_check(_room_index, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.FAIRY)) {
    CURRENT_ROOM.Water = true;
    _random_water = false;
    _water_tile_s = 86;
  }

  if (!CURRENT_ROOM.Water || obstacle_class_check(_room_index, ROOM_OBSTACLE_CLASS.MOVING_FLOORS))
    exit;

  var _water_array = CURRENT_ROOM.Template.Water;
  var _water_section_prob = choose(1, 2, 3, 4, 4, 5, 5, 5, 6, 6, 6, 7, 7, 7, 8, 8, 8, 9, 9, 9, 10, 10, 10) * 0.1;

  for (var _water_index = 0; _water_index < array_length(_water_array); _water_index++) {
    // If it's a regular Room, some of the time don't draw the water block based on prob.
    // There's several to choose from for each template, so picking random ones with yield different water patterns
    if (!_random_water || (_random_water && chance_roll(_water_section_prob))) {
      var _water = _water_array[_water_index];
      var _water_x = CURRENT_ROOM.x + _water.x;
      var _water_y = CURRENT_ROOM.y + _water.y;
      var _water_w = _water.width;
      var _water_h = _water.height;
      var _water_tile_w = _water_w / 8;
      var _water_tile_h = _water_h / 8;

      var _water_tmid = get_floor_level_tmid("Tiles_Water", _water_x, _water_y);

      for (var _y = 0; _y < _water_tile_h; _y++) {
        for (var _x = 0; _x < _water_tile_w; _x++) {
          var _tile_x = _water_x + (_x * 8);
          var _tile_y = _water_y + (_y * 8);
          draw_tile_block(_water_tmid, _tile_x, _tile_y, _water_tile_s + (_x mod 2), (_tile_y / 8) mod 2, 1, 1);
        }
      }
    }
  }

  dungeon_draw_water_borders(_room_index);

  global.spawned_water = true;
}

/// @function dungeon_draw_water_borders(_room_index)
/// @desc Draws the borders around the water of a room.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_draw_water_borders(_room_index) {
  var _room_tiles_w = CURRENT_ROOM.width / 8;
  var _room_tiles_h = CURRENT_ROOM.height / 8;

  var _water_border_tiles = ds_grid_create(_room_tiles_w, _room_tiles_h);
  ds_grid_clear(_water_border_tiles, 0);

  for (var _y = 0; _y < _room_tiles_h; _y++) {
    for (var _x = 0; _x < _room_tiles_w; _x++) {
      var _tile_x = CURRENT_ROOM.x + (_x * 8);
      var _tile_y = CURRENT_ROOM.y + (_y * 8);
      var _water_tmid = get_floor_level_tmid("Tiles_Water", _tile_x, _tile_y);
      if (on_water_tile(_water_tmid, _tile_x, _tile_y)) {
        // Check surrounding tiles and add border tile to ds_grid based on the other tiles

        var _tl = on_water_tile(_water_tmid, _tile_x - 8, _tile_y - 8);
        var _t = on_water_tile(_water_tmid, _tile_x, _tile_y - 8);
        var _tr = on_water_tile(_water_tmid, _tile_x + 8, _tile_y - 8);
        var _l = on_water_tile(_water_tmid, _tile_x - 8, _tile_y);
        var _r = on_water_tile(_water_tmid, _tile_x + 8, _tile_y);
        var _bl = on_water_tile(_water_tmid, _tile_x - 8, _tile_y + 8);
        var _b = on_water_tile(_water_tmid, _tile_x, _tile_y + 8);
        var _br = on_water_tile(_water_tmid, _tile_x + 8, _tile_y + 8);

        if (!_l && !_t)
          _water_border_tiles[# _x, _y] = 1; // Top Left
        if (!_t && _l && _r)
          _water_border_tiles[# _x, _y] = 2; // Top
        if (!_t && !_r)
          _water_border_tiles[# _x, _y] = 3; // Top Right
        if (!_l && _t && _b)
          _water_border_tiles[# _x, _y] = 4; // Left
        if (!_r && _t && _b)
          _water_border_tiles[# _x, _y] = 5; // Right
        if (!_l && !_b)
          _water_border_tiles[# _x, _y] = 6; // BL
        if (!_b && _l && _r)
          _water_border_tiles[# _x, _y] = 7; // B
        if (!_r && !_b)
          _water_border_tiles[# _x, _y] = 8; // BR
        if (!_tl && _t && _l)
          _water_border_tiles[# _x, _y] = 9; // InnerTL
        if (!_tr && _t && _r)
          _water_border_tiles[# _x, _y] = 10; // InnerTR
        if (!_bl && _b && _l)
          _water_border_tiles[# _x, _y] = 11; // InnerBL
        if (!_br && _b && _r)
          _water_border_tiles[# _x, _y] = 12; // InnerBR
      }
    }
  }

  var _water_tile_s = (template_check(_room_index, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.FAIRY) ? 86 : WATER_TILE_S);

  for (var _y = 0; _y < _room_tiles_h; _y++) {
    for (var _x = 0; _x < _room_tiles_w; _x++) {
      var _tile_x = CURRENT_ROOM.x + (_x * 8);
      var _tile_y = CURRENT_ROOM.y + (_y * 8);
      var _water_tmid = get_floor_level_tmid("Tiles_Water", _tile_x, _tile_y);
      if (_water_border_tiles[# _x, _y] != 0)
        tilemap_set_at_pixel(_water_tmid, 0, _tile_x, _tile_y); // Put back the floor tile
      switch (_water_border_tiles[# _x, _y]) {
        case 1:
          draw_tile_block(_water_tmid, _tile_x, _tile_y, _water_tile_s, 2, 1, 1);
          break; // TL
        case 2:
          draw_tile_block(_water_tmid, _tile_x, _tile_y, _water_tile_s + 2, 2, 1, 1);
          break; // T
        case 3:
          draw_tile_block(_water_tmid, _tile_x, _tile_y, _water_tile_s + 1, 2, 1, 1);
          break; // TR
        case 4:
          draw_tile_block(_water_tmid, _tile_x, _tile_y, _water_tile_s + 2, 3, 1, 1);
          break; // L
        case 5:
          draw_tile_block(_water_tmid, _tile_x, _tile_y, _water_tile_s + 3, 2, 1, 1);
          break; // R
        case 6:
          draw_tile_block(_water_tmid, _tile_x, _tile_y, _water_tile_s, 3, 1, 1);
          break; // BL
        case 7:
          draw_tile_block(_water_tmid, _tile_x, _tile_y, _water_tile_s + 3, 3, 1, 1);
          break; // B
        case 8:
          draw_tile_block(_water_tmid, _tile_x, _tile_y, _water_tile_s + 1, 3, 1, 1);
          break; // BR
        case 9:
          draw_tile_block(_water_tmid, _tile_x, _tile_y, _water_tile_s + 4, 2, 1, 1);
          break; // ITL
        case 10:
          draw_tile_block(_water_tmid, _tile_x, _tile_y, _water_tile_s + 5, 2, 1, 1);
          break; // ITR
        case 11:
          draw_tile_block(_water_tmid, _tile_x, _tile_y, _water_tile_s + 4, 3, 1, 1);
          break; // IBL
        case 12:
          draw_tile_block(_water_tmid, _tile_x, _tile_y, _water_tile_s + 5, 3, 1, 1);
          break; // IBR
      }
    }
  }

  ds_grid_destroy(_water_border_tiles);
}

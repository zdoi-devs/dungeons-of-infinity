/// @function dungeon_draw_holes(_room_index)
/// @desc Draws the holes of a room from its template, with their edges.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_draw_holes(_room_index) {
  if (!variable_struct_exists(CURRENT_ROOM.Template, "Holes"))
    exit;

  if (global.level.Index != DUNGEON_LEVEL.AGHANIM2 && global.level.Index != DUNGEON_LEVEL.VILLAGE && global.level.Index != DUNGEON_LEVEL.MINES && _room_index == global.level.room_index_boss_adjacent)
    exit; // Don't draw if next to boss Room, since holes might take away entrance tiles
  if (CURRENT_ROOM.template_class == ROOM_TEMPLATE_CLASS.OBSTACLES && CURRENT_ROOM.obstacle != ROOM_OBSTACLE.HOLES && CURRENT_ROOM.obstacle != ROOM_OBSTACLE.MOVING_FLOORS_HOLES)
    exit;

  var _hole_array = CURRENT_ROOM.Template.Holes;

  var _room_tiles_w = CURRENT_ROOM.width / 8;
  var _room_tiles_h = CURRENT_ROOM.height / 8;

  var _hole_grid = ds_grid_create(_room_tiles_w, _room_tiles_h);
  ds_grid_clear(_hole_grid, -1);

  var _floor_level;
  for (var _hole_index = 0; _hole_index < array_length(_hole_array); _hole_index++) {
    var _hole = _hole_array[_hole_index];
    var _hole_x = CURRENT_ROOM.x + _hole.x;
    var _hole_y = CURRENT_ROOM.y + _hole.y;
    var _hole_w = _hole.width;
    var _hole_h = _hole.height;
    var _hole_tile_w = _hole_w / 8;
    var _hole_tile_h = _hole_h / 8;

    // Instead of drawing them right away, we set values in a grid where edges are, etc.
    // This is because hole tiles are determined by their neighbors, so if we draw each tile one by one, it then affects the new neighbors and doesn't produce the correct tile.

    // Add empty tile IDs to hole grid.
    var _hole_grid_x = (_hole_x - CURRENT_ROOM.x) / 8;
    var _hole_grid_y = (_hole_y - CURRENT_ROOM.y) / 8;
    for (var _y = 0; _y < _hole_tile_h; _y++) {
      var _grid_y = clamp(_hole_grid_y + _y, 0, _room_tiles_h - 1);
      for (var _x = 0; _x < _hole_tile_w; _x++) {
        var _grid_x = clamp(_hole_grid_x + _x, 0, _room_tiles_w - 1);
        _hole_grid[# _grid_x, _grid_y] = HOLE_EDGE_ID.EMPTY;
      }
    }

    // Invisible wall to block enemies
    _floor_level = get_floor_level_id(_hole_x + (_hole_w / 2), _hole_y + (_hole_h / 2));
    var _floor_level_str = get_floor_level_string(_floor_level);
    var _inst = wall_obj_create("Objs_" + _floor_level_str, _hole_x, _hole_y, _hole_tile_w, _hole_tile_h);
    _inst.floor_level = _floor_level;
    _inst.block_link = false;
    _inst.block_link_carry = false;
    _inst.block_projectiles = false;
    _inst.block_items = false;
    _inst.is_hole = true;
  }

  hole_grid_find_edges(_room_index, _room_tiles_w, _room_tiles_h, _hole_grid);

  var _hole_tile_y = (global.level.Index == DUNGEON_LEVEL.AGHANIM2 ? LEVEL_TILES_Y_AGHANIM2 : LEVEL_TILES_Y) + 4;

  // Draw tiles from hole grid
  for (var _y = 0; _y < _room_tiles_h; _y++) {
    for (var _x = 0; _x < _room_tiles_w; _x++) {
      var _tile_x = CURRENT_ROOM.x + (_x * 8);
      var _tile_y = CURRENT_ROOM.y + (_y * 8);
      var _tile_id = _hole_grid[# _x, _y];
      var _tile = -1;
      _tile = hole_get_tile(_tile_id, _hole_tile_y, _tile);
      if (_tile > 0) {
        // Clear floor decor
        tilemap_set_at_pixel(global.tmid_water_upper, 0, _tile_x, _tile_y);
        tilemap_set_at_pixel(global.tmid_water_lower, 0, _tile_x, _tile_y);

        tilemap_set_at_pixel(_floor_level == UPPER ? global.tmid_floor_upper : global.tmid_floor_lower, _tile, _tile_x, _tile_y);
      }
    }
  }

  ds_grid_destroy(_hole_grid);
}

/// @function hole_grid_find_edges(_room_index, _room_tiles_w, _room_tiles_h, _hole_grid)
/// @desc Works out which hole tiles are edges and corners.
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _room_tiles_w Width of the room in tiles
/// @param {Real} _room_tiles_h Height of the room in tiles
/// @param {Id.DsGrid} _hole_grid Grid with a HOLE_EDGE_ID for every tile of the room, or -1
function hole_grid_find_edges(_room_index, _room_tiles_w, _room_tiles_h, _hole_grid) {
  // Figure out hole edges.
  for (var _y = 0; _y < _room_tiles_h; _y++) {
    for (var _x = 0; _x < _room_tiles_w; _x++) {
      var _tile_x = CURRENT_ROOM.x + (_x * 8);
      var _tile_y = CURRENT_ROOM.y + (_y * 8);
      var _tile_id = _hole_grid[# _x, _y];

      if (_tile_id == 0) {
        // Clear floor decor
        tilemap_set_at_pixel(global.tmid_water_upper, 0, _tile_x, _tile_y);
        tilemap_set_at_pixel(global.tmid_water_lower, 0, _tile_x, _tile_y);

        tilemap_set_at_pixel(global.tmid_floor_upper, 0, _tile_x, _tile_y);
        tilemap_set_at_pixel(global.tmid_floor_lower, 0, _tile_x, _tile_y);

        var _floor_tile_tl = (_x - 1 < 0 || _y - 1 < 0 ? 0 : _hole_grid[# _x - 1, _y - 1]); // Add edge checks
        var _floor_tile_tm = (_y - 1 < 0 ? 0 : _hole_grid[# _x, _y - 1]);
        var _floor_tile_tr = (_x + 1 >= _room_tiles_w || _y - 1 < 0 ? 0 : _hole_grid[# _x + 1, _y - 1]);
        var _floor_tile_ml = (_x - 1 < 0 ? 0 : _hole_grid[# _x - 1, _y]);
        var _floor_tile_mr = (_x + 1 >= _room_tiles_w ? 0 : _hole_grid[# _x + 1, _y]);
        var _floor_tile_bl = (_x - 1 < 0 || _y + 1 >= _room_tiles_h ? 0 : _hole_grid[# _x - 1, _y + 1]);
        var _floor_tile_bm = (_y + 1 >= _room_tiles_h ? 0 : _hole_grid[# _x, _y + 1]);
        var _floor_tile_br = (_x + 1 >= _room_tiles_w || _y + 1 >= _room_tiles_h ? 0 : _hole_grid[# _x + 1, _y + 1]);

        var _id = -1;

        if (_floor_tile_tl == -1 && _floor_tile_tm == -1 && _floor_tile_ml == -1)
          _id = HOLE_EDGE_ID.TL;
        else if (_floor_tile_tr == -1 && _floor_tile_tm == -1 && _floor_tile_mr == -1)
          _id = HOLE_EDGE_ID.TR;
        else if (_floor_tile_bl == -1 && _floor_tile_bm == -1 && _floor_tile_ml == -1)
          _id = HOLE_EDGE_ID.BL;
        else if (_floor_tile_br == -1 && _floor_tile_bm == -1 && _floor_tile_mr == -1)
          _id = HOLE_EDGE_ID.BR;
        else if (_floor_tile_tm == -1)
          _id = HOLE_EDGE_ID.TM;
        else if (_floor_tile_ml == -1)
          _id = HOLE_EDGE_ID.ML;
        else if (_floor_tile_mr == -1)
          _id = HOLE_EDGE_ID.MR;
        else if (_floor_tile_bm == -1)
          _id = HOLE_EDGE_ID.BM;
        else if (_floor_tile_tl == -1)
          _id = HOLE_EDGE_ID.ITL;
        else if (_floor_tile_tr == -1)
          _id = HOLE_EDGE_ID.ITR;
        else if (_floor_tile_bl == -1)
          _id = HOLE_EDGE_ID.IBL;
        else if (_floor_tile_br == -1)
          _id = HOLE_EDGE_ID.IBR;

        if (_id > 0)
          _hole_grid[# _x, _y] = _id;
      }
    }
  }
}

/// @function hole_get_tile(_tile_id, _hole_tile_y, _tile)
/// @desc Gets the tile for a part of a hole.
/// @param {Enum.HOLE_EDGE_ID} _tile_id Part of the hole
/// @param {Real} _hole_tile_y Row of the hole graphics in the tileset
/// @param {Id.TileMapElement} _tile Tile to draw
/// @return {Real} The tile, or -1 for no tile
function hole_get_tile(_tile_id, _hole_tile_y, _tile) {
  switch (_tile_id) {
    case HOLE_EDGE_ID.TL:
      _tile = get_tile_id(102, _hole_tile_y);
      break;
    case HOLE_EDGE_ID.TM:
      _tile = get_tile_id(104, _hole_tile_y);
      break;
    case HOLE_EDGE_ID.TR:
      _tile = get_tile_id(103, _hole_tile_y);
      break;

    case HOLE_EDGE_ID.ML:
      _tile = get_tile_id(104, _hole_tile_y + 1);
      break;
    case HOLE_EDGE_ID.MR:
      _tile = get_tile_id(105, _hole_tile_y);
      break;

    case HOLE_EDGE_ID.BL:
      _tile = get_tile_id(102, _hole_tile_y + 1);
      break;
    case HOLE_EDGE_ID.BM:
      _tile = get_tile_id(105, _hole_tile_y + 1);
      break;
    case HOLE_EDGE_ID.BR:
      _tile = get_tile_id(103, _hole_tile_y + 1);
      break;

    case HOLE_EDGE_ID.ITL:
      _tile = get_tile_id(106, _hole_tile_y);
      break;
    case HOLE_EDGE_ID.ITR:
      _tile = get_tile_id(107, _hole_tile_y);
      break;
    case HOLE_EDGE_ID.IBL:
      _tile = get_tile_id(106, _hole_tile_y + 1);
      break;
    case HOLE_EDGE_ID.IBR:
      _tile = get_tile_id(107, _hole_tile_y + 1);
      break;
  }

  return _tile;
}

/// @function dungeon_draw_pit(_room_index)
/// @desc Draws the pit of a room from its template: the sides first, then the corners.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_draw_pit(_room_index) {
  if (!variable_struct_exists(CURRENT_ROOM.Template, "Pit"))
    exit;

  var _wall_array = CURRENT_ROOM.Template.Pit;

  var _walls = array_length(_wall_array);

  // Sides first
  var _tiles_x, _tiles_y;
  for (var _wall_index = 0; _wall_index < _walls; _wall_index++) {
    var _wall_obj = _wall_array[_wall_index];
    var _tl_corner_x = CURRENT_ROOM.x + _wall_obj.x;
    var _tl_corner_y = CURRENT_ROOM.y + _wall_obj.y;
    var _gid = _wall_obj.gid;
    var _wall_tile_w = _wall_obj.width / 8;
    var _wall_tile_h = _wall_obj.height / 8;
    var _properties_array = _wall_obj.properties;

    if (get_property_value(_properties_array, "LavaPit") != -1) {
      _tiles_x = 122;
      _tiles_y = VILLAGE_TILES_Y + 18;
    } else {
      _tiles_x = 38;
      _tiles_y = LEVEL_TILES_Y;
    }

    switch (_gid) {
      // Top Side
      case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_T:
        for (var i = 0; i < _wall_tile_w; i++) {
          var _tile_x = _tl_corner_x + (i * 8);
          draw_tile_block(global.tmid_pit, _tile_x, _tl_corner_y, _tiles_x + (i mod 2), _tiles_y, 1, 2);
        }
        break;

      // Bottom Side
      case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_B:
        for (var i = 0; i < _wall_tile_w; i++) {
          var _tile_x = _tl_corner_x + (i * 8);
          draw_tile_block(global.tmid_pit, _tile_x, _tl_corner_y, _tiles_x + 2 + (i mod 2), _tiles_y + 2, 1, 2);
        }
        break;

      // Left Side
      case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_L:
        for (var i = 0; i < _wall_tile_h; i++) {
          var _tile_y = _tl_corner_y + (i * 8);
          draw_tile_block(global.tmid_pit, _tl_corner_x, _tile_y, _tiles_x, _tiles_y + 2 + (i mod 2), 2, 1);
        }
        break;

      // Right Side
      case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_R:
        for (var i = 0; i < _wall_tile_h; i++) {
          var _tile_y = _tl_corner_y + (i * 8);
          draw_tile_block(global.tmid_pit, _tl_corner_x, _tile_y, _tiles_x + 2, _tiles_y + (i mod 2), 2, 1);
        }
        break;
    }
  }

  // Corners
  for (var _wall_index = 0; _wall_index < _walls; _wall_index++) {
    var _wall_obj = _wall_array[_wall_index];
    var _tl_corner_x = CURRENT_ROOM.x + _wall_obj.x;
    var _tl_corner_y = CURRENT_ROOM.y + _wall_obj.y;
    var _gid = _wall_obj.gid;
    var _properties_array = _wall_obj.properties;

    if (get_property_value(_properties_array, "LavaPit") != -1) {
      _tiles_x = 118;
      _tiles_y = VILLAGE_TILES_Y + 18;
    } else {
      _tiles_x = 34;
      _tiles_y = LEVEL_TILES_Y;
    }

    switch (_gid) {
      // Top Left Corner
      case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TL:
        draw_tile_block(global.tmid_pit, _tl_corner_x, _tl_corner_y, _tiles_x, _tiles_y, 2, 2);
        break;

      // Top Right Corner
      case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TR:
        draw_tile_block(global.tmid_pit, _tl_corner_x, _tl_corner_y, _tiles_x + 2, _tiles_y, 2, 2);
        break;

      ////Bottom Left Corner
      case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BL:
        draw_tile_block(global.tmid_pit, _tl_corner_x, _tl_corner_y, _tiles_x, _tiles_y + 2, 2, 2);
        break;

      ////Bottom Right Corner
      case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BR:
        draw_tile_block(global.tmid_pit, _tl_corner_x, _tl_corner_y, _tiles_x + 2, _tiles_y + 2, 2, 2);
        break;

      ////InnerTL Corner
      case TEMPLATE_OBJ_GID.WALL_PIT_INNER_TL:
        draw_tile_block(global.tmid_pit, _tl_corner_x, _tl_corner_y, _tiles_x, _tiles_y + 4, 2, 2);
        break;

      // InnerTR Corner
      case TEMPLATE_OBJ_GID.WALL_PIT_INNER_TR:
        draw_tile_block(global.tmid_pit, _tl_corner_x, _tl_corner_y, _tiles_x + 2, _tiles_y + 4, 2, 2);
        break;

      // InnerBL Corner
      case TEMPLATE_OBJ_GID.WALL_PIT_INNER_BL:
        draw_tile_block(global.tmid_pit, _tl_corner_x, _tl_corner_y, _tiles_x + 4, _tiles_y + 4, 2, 2);
        break;

      // InnerBR Corner
      case TEMPLATE_OBJ_GID.WALL_PIT_INNER_BR:
        draw_tile_block(global.tmid_pit, _tl_corner_x, _tl_corner_y, _tiles_x + 6, _tiles_y + 4, 2, 2);
        break;
    }
  }
}

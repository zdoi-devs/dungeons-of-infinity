/// @function dungeon_draw_walls(_room_index)
/// @desc Draws the walls of a room from its template and creates their collision objects.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_draw_walls(_room_index) {
  var _create_upper_wall_objs = false;
  // If it's all lower doors, no need to create the upper walls.

  var _door_count = array_length(DUNGEON_ROOM.Doors);
  for (var _door_index = 0; _door_index < _door_count; _door_index++) {
    var _door = CURRENT_ROOM.Doors[_door_index];
    if (_door.Position <= 12) {
      _create_upper_wall_objs = true;
      break;
    }
  }

  // Don't draw lower walls if obstacle class or sections class with sectionid being < 25, which sometimes have holes where the lower walls don't need wall objs
  var _create_lower_wall_objs = (CURRENT_ROOM.template_class != ROOM_TEMPLATE_CLASS.OBSTACLES && !(CURRENT_ROOM.template_class == ROOM_TEMPLATE_CLASS.SECTIONS && CURRENT_ROOM.Section_ID < 25));

  // Do both upper and lower walls.
  var _wall_array, _level_str, _tmid_walls, _tiles_theme_x, _tiles_theme_y;
  for (var _wall_level = 0; _wall_level < 2; _wall_level++) {
    if (_wall_level == 1 && !variable_struct_exists(CURRENT_ROOM.Template, "WallsLower"))
      break; // Some template classes don't have the WallsLower layer, so exit

    switch (_wall_level) {
      case 0: // Upper
        _wall_array = CURRENT_ROOM.Template.WallsUpper;
        _level_str = "Upper";
        _tmid_walls = global.tmid_walls_upper;
        break;

      case 1: // Lower
        _wall_array = CURRENT_ROOM.Template.WallsLower;
        _level_str = "Lower";
        _tmid_walls = global.tmid_walls_lower;
        break;
    }

    var _walls = array_length(_wall_array);

    var _floor_trim_tile_x = 42;
    var _floor_trim_tile_y = LEVEL_TILES_Y;

    _tiles_theme_x = 0;
    _tiles_theme_y = LEVEL_TILES_Y;

    // Some templates have a forced level tileset for walls and floors
    switch (global.level.Index) {
      case DUNGEON_LEVEL.START:
        _tiles_theme_y = 4; // can't be LEVEL_TILES_Y for start_state since that's -1, so set it to Level 0's tileY which is 4;
        break;
      case DUNGEON_LEVEL.AGHANIM2:
        _floor_trim_tile_y = LEVEL_TILES_Y_AGHANIM2;
        _tiles_theme_x = 118;
        _tiles_theme_y = LEVEL_TILES_Y + 12;
        break;
    }

    if (CURRENT_ROOM.forced_theme != -1) {
      _tiles_theme_x = CURRENT_ROOM.forced_theme > 11 ? 101 : 0;
      _tiles_theme_y = 4 + (CURRENT_ROOM.forced_theme * 6);
    }

    wall_draw_sides(_create_upper_wall_objs, _create_lower_wall_objs, _wall_array, _level_str, _tmid_walls, _tiles_theme_x, _tiles_theme_y, _wall_level, _walls, _floor_trim_tile_x, _floor_trim_tile_y, _room_index);

    wall_draw_corners(_create_upper_wall_objs, _create_lower_wall_objs, _wall_array, _level_str, _tmid_walls, _tiles_theme_x, _tiles_theme_y, _wall_level, _walls, _floor_trim_tile_x, _floor_trim_tile_y, _room_index);

    // Corner trims only
    for (var _wall_index = 0; _wall_index < _walls; _wall_index++) {
      var _tl_corner_x = CURRENT_ROOM.x + _wall_array[_wall_index].x;
      var _tl_corner_y = CURRENT_ROOM.y + _wall_array[_wall_index].y;
      var _gid = _wall_array[_wall_index].gid;

      switch (_gid) {
        case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TL:
        case TEMPLATE_OBJ_GID.WALL_CORNER_TL:
          draw_floor_trim(_wall_level, _tl_corner_x + 24, _tl_corner_y + 24, _floor_trim_tile_x, _floor_trim_tile_y + 2 + (_wall_level * 2));
          break;

        case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TR:
        case TEMPLATE_OBJ_GID.WALL_CORNER_TR:
          draw_floor_trim(_wall_level, _tl_corner_x - 8, _tl_corner_y + 24, _floor_trim_tile_x + 1, _floor_trim_tile_y + 2 + (_wall_level * 2));
          break;

        case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BL:
        case TEMPLATE_OBJ_GID.WALL_CORNER_BL:
          draw_floor_trim(_wall_level, _tl_corner_x + 24, _tl_corner_y - 8, _floor_trim_tile_x, _floor_trim_tile_y + 3 + (_wall_level * 2));
          break;

        case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BR:
        case TEMPLATE_OBJ_GID.WALL_CORNER_BR:
          draw_floor_trim(_wall_level, _tl_corner_x - 8, _tl_corner_y - 8, _floor_trim_tile_x + 1, _floor_trim_tile_y + 3 + (_wall_level * 2));
          break;
      }
    }
  }

  wall_draw_common(_room_index);

  if (CURRENT_ROOM[$ "Section_WallType"] != SECTION_WALL_TYPE.RAIL)
    exit;

  var _section_id = CURRENT_ROOM[$ "Section_ID"];
  if (_section_id == 0)
    exit;

  var _section_walls_array = CURRENT_ROOM.Template[$ "Sections"][_section_id][$ "SectionWalls"];
  var _section_walls = array_length(_section_walls_array);
  if (_section_walls == 0)
    exit;
  var _section_wall_gid = _section_walls_array[0].gid;

  var _passes = _section_wall_gid == TEMPLATE_OBJ_GID.RAIL ? 1 : 2; // 2 passes for large rail, 1st for corners, then 2nd for sides which fixes overlapping issues

  for (var _pass_index = 0; _pass_index < _passes; _pass_index++) {
    wall_draw_section_rails(_room_index, _section_walls_array, _section_walls, _section_wall_gid, _pass_index);
  }
}

/// @function wall_draw_sides(_create_upper_wall_objs, _create_lower_wall_objs, _wall_array, _level_str, _tmid_walls, _tiles_theme_x, _tiles_theme_y, _wall_level, _walls, _floor_trim_tile_x, _floor_trim_tile_y, _room_index)
/// @desc Draws the straight walls of one floor and creates their wall objects.
/// @self Id.Instance
/// @param {Bool} _create_upper_wall_objs True to create wall objects for the upper floor
/// @param {Bool} _create_lower_wall_objs True to create wall objects for the lower floor
/// @param {Array} _wall_array Walls of this floor, from the room template
/// @param {String} _level_str Floor name used in layer names ("Upper" or "Lower")
/// @param {Id.TileMapElement} _tmid_walls Wall tilemap of the door's floor
/// @param {Real} _tiles_theme_x Tile column where the wall graphics of this theme start
/// @param {Real} _tiles_theme_y Tile row where the wall graphics of this theme start
/// @param {Real} _wall_level 0 for the upper floor, 1 for the lower floor
/// @param {Real} _walls Number of walls in the array
/// @param {Real} _floor_trim_tile_x Tile column of the trim drawn along the floor
/// @param {Real} _floor_trim_tile_y Tile row of the trim drawn along the floor
/// @param {Real} _room_index Index of the room in global.level.Rooms
function wall_draw_sides(_create_upper_wall_objs, _create_lower_wall_objs, _wall_array, _level_str, _tmid_walls, _tiles_theme_x, _tiles_theme_y, _wall_level, _walls, _floor_trim_tile_x, _floor_trim_tile_y, _room_index) {
  // Sides first
  for (var _wall_index = 0; _wall_index < _walls; _wall_index++) {
    var _wall_obj = _wall_array[_wall_index];
    var _tl_corner_x = CURRENT_ROOM.x + _wall_obj.x;
    var _tl_corner_y = CURRENT_ROOM.y + _wall_obj.y;
    var _gid = _wall_obj.gid;
    var _wall_tile_w = _wall_obj.width / 8;
    var _wall_tile_h = _wall_obj.height / 8;
    var _properties_array = _wall_obj.properties;

    var _tiles_x, _tiles_y;
    if (get_property_value(_properties_array, "LavaPit") != -1) {
      _tiles_x = 84;
      _tiles_y = VILLAGE_TILES_Y + 18;
    } else {
      _tiles_x = _tiles_theme_x;
      _tiles_y = _tiles_theme_y;
    }

    switch (_gid) {
      case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T:
      case TEMPLATE_OBJ_GID.WALL_SIDE_T:
        for (var i = 0; i < _wall_tile_w; i++) {
          var _tile_x = _tl_corner_x + (i * 8);
          draw_tile_block(_tmid_walls, _tile_x, _tl_corner_y, _tiles_x + 6 + (_tile_x mod 16 == 0 ? 1 : 0) + (_wall_level * 17), _tiles_y, 1, 3);
          draw_floor_trim(_wall_level, _tile_x, _tl_corner_y + 24, _floor_trim_tile_x + 2 + ((_tile_x / 8) mod 2), _floor_trim_tile_y + 2 + (_wall_level * 2));
        }

        if ((_gid == TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T && _create_lower_wall_objs) || (_gid == TEMPLATE_OBJ_GID.WALL_SIDE_T && _create_upper_wall_objs))
          wall_obj_create("Objs_" + _level_str, _tl_corner_x, _tl_corner_y, _wall_tile_w, _wall_tile_h, DIR_TOP, _gid);

        break;

      case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B:
      case TEMPLATE_OBJ_GID.WALL_SIDE_B:
        for (var i = 0; i < _wall_tile_w; i++) {
          var _tile_x = _tl_corner_x + (i * 8);
          draw_tile_block(_tmid_walls, _tile_x, _tl_corner_y, _tiles_x + 9 + (_tile_x mod 16 == 0 ? 1 : 0) + (_wall_level * 17), _tiles_y + 2, 1, 3);
          draw_floor_trim(_wall_level, _tile_x, _tl_corner_y - 8, _floor_trim_tile_x + 2 + ((_tile_x / 8) mod 2), _floor_trim_tile_y + 3 + (_wall_level * 2));
        }

        if ((_gid == TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B && _create_lower_wall_objs) || (_gid == TEMPLATE_OBJ_GID.WALL_SIDE_B && _create_upper_wall_objs))
          wall_obj_create("Objs_" + _level_str, _tl_corner_x, _tl_corner_y, _wall_tile_w, _wall_tile_h, DIR_BOTTOM, _gid);

        break;

      case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L:
      case TEMPLATE_OBJ_GID.WALL_SIDE_L:
        for (var i = 0; i < _wall_tile_h; i++) {
          var _tile_y = _tl_corner_y + (i * 8);
          draw_tile_block(_tmid_walls, _tl_corner_x, _tile_y, _tiles_x + 6 + (_wall_level * 17), _tiles_y + 3 + (_tile_y mod 16 == 0 ? 1 : 0), 3, 1);
          draw_floor_trim(_wall_level, _tl_corner_x + 24, _tile_y, _floor_trim_tile_x + 4, _floor_trim_tile_y + 2 + (_wall_level * 2) + ((_tile_y / 8) mod 2));
        }

        if ((_gid == TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L && _create_lower_wall_objs) || (_gid == TEMPLATE_OBJ_GID.WALL_SIDE_L && _create_upper_wall_objs))
          wall_obj_create("Objs_" + _level_str, _tl_corner_x, _tl_corner_y, _wall_tile_w, _wall_tile_h, DIR_LEFT, _gid);

        break;

      case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R:
      case TEMPLATE_OBJ_GID.WALL_SIDE_R:
        for (var i = 0; i < _wall_tile_h; i++) {
          var _tile_y = _tl_corner_y + (i * 8);
          draw_tile_block(_tmid_walls, _tl_corner_x, _tile_y, _tiles_x + 8 + (_wall_level * 17), _tiles_y + (_tile_y mod 16 == 0 ? 1 : 0), 3, 1);
          draw_floor_trim(_wall_level, _tl_corner_x - 8, _tile_y, _floor_trim_tile_x + 5, _floor_trim_tile_y + 2 + (_wall_level * 2) + ((_tile_y / 8) mod 2));
        }

        if ((_gid == TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R && _create_lower_wall_objs) || (_gid == TEMPLATE_OBJ_GID.WALL_SIDE_R && _create_upper_wall_objs))
          wall_obj_create("Objs_" + _level_str, _tl_corner_x, _tl_corner_y, _wall_tile_w, _wall_tile_h, DIR_RIGHT, _gid);

        break;
    }
  }
}

/// @function wall_draw_corners(_create_upper_wall_objs, _create_lower_wall_objs, _wall_array, _level_str, _tmid_walls, _tiles_theme_x, _tiles_theme_y, _wall_level, _walls, _floor_trim_tile_x, _floor_trim_tile_y, _room_index)
/// @desc Draws the wall corners of one floor and creates their wall objects.
/// @self Id.Instance
/// @param {Bool} _create_upper_wall_objs True to create wall objects for the upper floor
/// @param {Bool} _create_lower_wall_objs True to create wall objects for the lower floor
/// @param {Array} _wall_array Walls of this floor, from the room template
/// @param {String} _level_str Floor name used in layer names ("Upper" or "Lower")
/// @param {Id.TileMapElement} _tmid_walls Wall tilemap of the door's floor
/// @param {Real} _tiles_theme_x Tile column where the wall graphics of this theme start
/// @param {Real} _tiles_theme_y Tile row where the wall graphics of this theme start
/// @param {Real} _wall_level 0 for the upper floor, 1 for the lower floor
/// @param {Real} _walls Number of walls in the array
/// @param {Real} _floor_trim_tile_x Tile column of the trim drawn along the floor
/// @param {Real} _floor_trim_tile_y Tile row of the trim drawn along the floor
/// @param {Real} _room_index Index of the room in global.level.Rooms
function wall_draw_corners(_create_upper_wall_objs, _create_lower_wall_objs, _wall_array, _level_str, _tmid_walls, _tiles_theme_x, _tiles_theme_y, _wall_level, _walls, _floor_trim_tile_x, _floor_trim_tile_y, _room_index) {
  // All Corner types + inner corner trims
  for (var _wall_index = 0; _wall_index < _walls; _wall_index++) {
    var _wall_obj = _wall_array[_wall_index];
    var _tl_corner_x = CURRENT_ROOM.x + _wall_obj.x;
    var _tl_corner_y = CURRENT_ROOM.y + _wall_obj.y;
    var _gid = _wall_obj.gid;
    var _properties_array = _wall_obj.properties;

    var _tiles_x, _tiles_y;
    if (get_property_value(_properties_array, "LavaPit") != -1) {
      _tiles_x = 84;
      _tiles_y = VILLAGE_TILES_Y + 18;
    } else {
      _tiles_x = _tiles_theme_x;
      _tiles_y = _tiles_theme_y;
    }

    switch (_gid) {
      case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TL:
      case TEMPLATE_OBJ_GID.WALL_CORNER_TL:
        draw_tile_block(_tmid_walls, _tl_corner_x, _tl_corner_y, _tiles_x + (_wall_level * 17), _tiles_y, 3, 3);
        if ((_gid == TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TL && _create_lower_wall_objs) || (_gid == TEMPLATE_OBJ_GID.WALL_CORNER_TL && _create_upper_wall_objs))
          wall_obj_create("Objs_" + _level_str, _tl_corner_x, _tl_corner_y, 3, 3, DIR_TOP_LEFT, _gid);
        break;

      case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TR:
      case TEMPLATE_OBJ_GID.WALL_CORNER_TR:
        draw_tile_block_rotate(_tmid_walls, _tl_corner_x, _tl_corner_y, _tiles_x + (_wall_level * 17), _tiles_y, 3, 3, 270);
        if ((_gid == TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TR && _create_lower_wall_objs) || (_gid == TEMPLATE_OBJ_GID.WALL_CORNER_TR && _create_upper_wall_objs))
          wall_obj_create("Objs_" + _level_str, _tl_corner_x, _tl_corner_y, 3, 3, DIR_TOP_RIGHT, _gid);
        break;

      case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BL:
      case TEMPLATE_OBJ_GID.WALL_CORNER_BL:
        draw_tile_block_rotate(_tmid_walls, _tl_corner_x, _tl_corner_y, _tiles_x + (_wall_level * 17), _tiles_y, 3, 3, 90);
        if ((_gid == TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BL && _create_lower_wall_objs) || (_gid == TEMPLATE_OBJ_GID.WALL_CORNER_BL && _create_upper_wall_objs))
          wall_obj_create("Objs_" + _level_str, _tl_corner_x, _tl_corner_y, 3, 3, DIR_BOTTOM_LEFT, _gid);
        break;

      case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BR:
      case TEMPLATE_OBJ_GID.WALL_CORNER_BR:
        draw_tile_block_rotate(_tmid_walls, _tl_corner_x, _tl_corner_y, _tiles_x + (_wall_level * 17), _tiles_y, 3, 3, 180);
        if ((_gid == TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BR && _create_lower_wall_objs) || (_gid == TEMPLATE_OBJ_GID.WALL_CORNER_BR && _create_upper_wall_objs))
          wall_obj_create("Objs_" + _level_str, _tl_corner_x, _tl_corner_y, 3, 3, DIR_BOTTOM_RIGHT, _gid);
        break;

      case TEMPLATE_OBJ_GID.WALL_INNER_TL:
      case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TL:
        draw_tile_block(_tmid_walls, _tl_corner_x, _tl_corner_y, _tiles_x + 11 + (_wall_level * 17), _tiles_y, 3, 3);
        draw_floor_trim(_wall_level, _tl_corner_x + 24, _tl_corner_y + 24, _floor_trim_tile_x + 6, _floor_trim_tile_y + 2 + (_wall_level * 2));
        for (var i = 0; i < 3; i++) {
          var _tile_x = _tl_corner_x + (i * 8);
          var _tile_y = _tl_corner_y + (i * 8);
          draw_floor_trim(_wall_level, _tile_x, _tl_corner_y + 24, _floor_trim_tile_x + 2 + ((_tile_x / 8) mod 2), _floor_trim_tile_y + 2 + (_wall_level * 2));
          draw_floor_trim(_wall_level, _tl_corner_x + 24, _tile_y, _floor_trim_tile_x + 4, _floor_trim_tile_y + 2 + (_wall_level * 2) + ((_tile_y / 8) mod 2));
        }
        if ((_gid == TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TL && _create_lower_wall_objs) || (_gid == TEMPLATE_OBJ_GID.WALL_INNER_TL && _create_upper_wall_objs))
          wall_obj_create("Objs_" + _level_str, _tl_corner_x, _tl_corner_y, 3, 3, DIR_TOP_LEFT, _gid);
        break;

      case TEMPLATE_OBJ_GID.WALL_INNER_TR:
      case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TR:
        draw_tile_block(_tmid_walls, _tl_corner_x, _tl_corner_y, _tiles_x + 14 + (_wall_level * 17), _tiles_y, 3, 3);
        draw_floor_trim(_wall_level, _tl_corner_x - 8, _tl_corner_y + 24, _floor_trim_tile_x + 7, _floor_trim_tile_y + 2 + (_wall_level * 2));
        for (var i = 0; i < 3; i++) {
          var _tile_x = _tl_corner_x + (i * 8);
          var _tile_y = _tl_corner_y + (i * 8);
          draw_floor_trim(_wall_level, _tile_x, _tl_corner_y + 24, _floor_trim_tile_x + 2 + ((_tile_x / 8) mod 2), _floor_trim_tile_y + 2 + (_wall_level * 2));
          draw_floor_trim(_wall_level, _tl_corner_x - 8, _tile_y, _floor_trim_tile_x + 5, _floor_trim_tile_y + 2 + (_wall_level * 2) + ((_tile_y / 8) mod 2));
        }
        if ((_gid == TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TR && _create_lower_wall_objs) || (_gid == TEMPLATE_OBJ_GID.WALL_INNER_TR && _create_upper_wall_objs))
          wall_obj_create("Objs_" + _level_str, _tl_corner_x, _tl_corner_y, 3, 3, DIR_TOP_RIGHT, _gid);
        break;

      case TEMPLATE_OBJ_GID.WALL_INNER_BL:
      case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BL:
        draw_tile_block(_tmid_walls, _tl_corner_x, _tl_corner_y, _tiles_x + 11 + (_wall_level * 17), _tiles_y + 3, 3, 3);
        draw_floor_trim(_wall_level, _tl_corner_x + 24, _tl_corner_y - 8, _floor_trim_tile_x + 6, _floor_trim_tile_y + 3 + (_wall_level * 2));
        for (var i = 0; i < 3; i++) {
          var _tile_x = _tl_corner_x + (i * 8);
          var _tile_y = _tl_corner_y + (i * 8);
          draw_floor_trim(_wall_level, _tile_x, _tl_corner_y - 8, _floor_trim_tile_x + 2 + ((_tile_x / 8) mod 2), _floor_trim_tile_y + 3 + (_wall_level * 2));
          draw_floor_trim(_wall_level, _tl_corner_x + 24, _tile_y, _floor_trim_tile_x + 4, _floor_trim_tile_y + 2 + (_wall_level * 2) + ((_tile_y / 8) mod 2));
        }
        if ((_gid == TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BL && _create_lower_wall_objs) || (_gid == TEMPLATE_OBJ_GID.WALL_INNER_BL && _create_upper_wall_objs))
          wall_obj_create("Objs_" + _level_str, _tl_corner_x, _tl_corner_y, 3, 3, DIR_BOTTOM_LEFT, _gid);
        break;

      case TEMPLATE_OBJ_GID.WALL_INNER_BR:
      case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BR:
        draw_tile_block(_tmid_walls, _tl_corner_x, _tl_corner_y, _tiles_x + 14 + (_wall_level * 17), _tiles_y + 3, 3, 3);
        draw_floor_trim(_wall_level, _tl_corner_x - 8, _tl_corner_y - 8, _floor_trim_tile_x + 7, _floor_trim_tile_y + 3 + (_wall_level * 2));
        for (var i = 0; i < 3; i++) {
          var _tile_x = _tl_corner_x + (i * 8);
          var _tile_y = _tl_corner_y + (i * 8);
          draw_floor_trim(_wall_level, _tile_x, _tl_corner_y - 8, _floor_trim_tile_x + 2 + ((_tile_x / 8) mod 2), _floor_trim_tile_y + 3 + (_wall_level * 2));
          draw_floor_trim(_wall_level, _tl_corner_x - 8, _tile_y, _floor_trim_tile_x + 5, _floor_trim_tile_y + 2 + (_wall_level * 2) + ((_tile_y / 8) mod 2));
        }
        if ((_gid == TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BR && _create_lower_wall_objs) || (_gid == TEMPLATE_OBJ_GID.WALL_INNER_BR && _create_upper_wall_objs))
          wall_obj_create("Objs_" + _level_str, _tl_corner_x, _tl_corner_y, 3, 3, DIR_BOTTOM_RIGHT, _gid);
        break;
    }
  }
}

/// @function wall_draw_common(_room_index)
/// @desc Draws the rails and blocks that a template places on either floor.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function wall_draw_common(_room_index) {
  if (variable_struct_exists(CURRENT_ROOM.Template, "WallsCommon")) {
    var _walls_common_array = CURRENT_ROOM.Template.WallsCommon;

    for (var _walls_common_index = 0; _walls_common_index < array_length(CURRENT_ROOM.Template.WallsCommon); _walls_common_index++) {
      var _wall = _walls_common_array[_walls_common_index];

      var _wall_x = CURRENT_ROOM.x + _wall.x;
      var _wall_y = CURRENT_ROOM.y + _wall.y;
      var _wall_tile_w = _wall.width / 8;
      var _wall_tile_h = _wall.height / 8;

      var _properties = _wall.properties;
      var _floor_level_property = get_property_value(_properties, "FloorLevel");
      var _floor_level = _floor_level_property != -1 ? _floor_level_property : get_floor_level_id(_wall_x, _wall_y);
      var _floor_level_str = get_floor_level_string(_floor_level);
      var _tmid = _floor_level == UPPER ? global.tmid_walls_upper : global.tmid_walls_lower;
      var _obj_layer = "Objs_" + _floor_level_str;
      var _wall_type = _wall[$ "type"];

      if (!struct_exists(_wall, "gid")) {
        var _wall_inst = wall_obj_create(_obj_layer, _wall_x, _wall_y, _wall_tile_w, _wall_tile_h);
        continue;
      }

      switch (_wall.gid) {
        case TEMPLATE_OBJ_GID.RAIL:
          var _rail_tiles_y = (CURRENT_ROOM.forced_theme == -1 ? LEVEL_TILES_Y : 4 + (CURRENT_ROOM.forced_theme * 6));

          var _rail_end_id = get_tile_id(113, _rail_tiles_y);
          var _rail_vid = get_tile_id(113, _rail_tiles_y + 1);
          var _rail_hid = get_tile_id(113, _rail_tiles_y + 2);

          // if these properties art set, don't draw the end tiles(it just extends the rail part further)
          var _no_end_t = get_property_value(_properties, "NoEnd_T") != -1;
          var _no_end_b = get_property_value(_properties, "NoEnd_B") != -1;
          var _no_end_l = get_property_value(_properties, "NoEnd_L") != -1;
          var _no_end_r = get_property_value(_properties, "NoEnd_R") != -1;

          tilemap_set_at_pixel(_tmid, _rail_end_id, _wall_x, _wall_y);
          tilemap_set_at_pixel(_tmid, _rail_end_id, _wall_x + (_wall_tile_w * 8) - 8, _wall_y + (_wall_tile_h * 8) - 8);
          if (_wall_tile_w > 1) {
            for (var j = _no_end_l ? 0 : 1; j < _wall_tile_w - (_no_end_r ? 0 : 1); j++)
              tilemap_set_at_pixel(_tmid, _rail_hid, _wall_x + (j * 8), _wall_y);
          }
          if (_wall_tile_h > 1) {
            for (var j = _no_end_t ? 0 : 1; j < _wall_tile_h - (_no_end_b ? 0 : 1); j++)
              tilemap_set_at_pixel(_tmid, _rail_vid, _wall_x, _wall_y + (j * 8));
          }
          var _wall_inst = wall_obj_create(_obj_layer, _wall_x, _wall_y, _wall_tile_w, _wall_tile_h);
          _wall_inst.block_projectiles = false;
          _wall_inst.block_items = false;

          break;

        case TEMPLATE_OBJ_GID.BLOCK:
        case TEMPLATE_OBJ_GID.SPIKE_BLOCK:
          var _spike_blocks = obstacle_class_check(_room_index, ROOM_OBSTACLE_CLASS.SPIKE_BLOCKS) || global.level.Index == DUNGEON_LEVEL.AGHANIM2;

          if (_wall.gid == TEMPLATE_OBJ_GID.SPIKE_BLOCK && !_spike_blocks)
            break;

          var _is_switch = (get_property_value(_properties, "Switch") != -1);

          for (var _block_y = 0; _block_y < floor(_wall_tile_h / 2); _block_y++) {
            for (var _block_x = 0; _block_x < floor(_wall_tile_w / 2); _block_x++) {
              var _block_pos_x = _wall_x + (_block_x * 16);
              var _block_pos_y = _wall_y + (_block_y * 16);

              if (_spike_blocks) {
                var _block_inst = instance_create_layer(_block_pos_x, _block_pos_y, _obj_layer, obj_spike_block);
                _block_inst.block_projectiles = false;
                _block_inst.block_items = false;
              } else {
                draw_tile_block(_tmid, _block_pos_x, _block_pos_y, 1, 0, 2, 2);

                if (_is_switch) {
                  CURRENT_ROOM.switch_inst.inst = instance_create_layer(_block_pos_x, _block_pos_y, _obj_layer, obj_push_block);
                  CURRENT_ROOM.switch_inst.inst.moved = true;
                  CURRENT_ROOM.switch_inst.inst.tmid = _tmid;
                }
              }
            }
          }

          if (!_is_switch && !_spike_blocks) {
            _wall_inst = wall_obj_create(_obj_layer, _wall_x, _wall_y, _wall_tile_w, _wall_tile_h);
            _wall_inst.block_projectiles = false;
            _wall_inst.block_items = false;
            if (!_spike_blocks)
              global.spawned_blocks = true;
          }

          break;
      }
    }
  }
}

/// @function wall_draw_section_rails(_room_index, _section_walls_array, _section_walls, _section_wall_gid, _pass_index)
/// @desc Draws the rails that split a room into sections.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Array} _section_walls_array Rail pieces of the active section, from the room template
/// @param {Real} _section_walls Number of rail pieces
/// @param {Enum.TEMPLATE_OBJ_GID} _section_wall_gid Kind of rail that splits the room into sections
/// @param {Real} _pass_index 0 draws the corners of a large rail, 1 draws the sides between them
function wall_draw_section_rails(_room_index, _section_walls_array, _section_walls, _section_wall_gid, _pass_index) {
  for (var _section_wall_index = 0; _section_wall_index < _section_walls; _section_wall_index++) {
    var _section = _section_walls_array[_section_wall_index];
    var _tl_corner_x = CURRENT_ROOM.x + _section.x;
    var _tl_corner_y = CURRENT_ROOM.y + _section.y;
    var _rail_w = _section.width;
    var _rail_h = _section.height;
    var _rail_tile_w = _rail_w / 8;
    var _rail_tile_h = _rail_h / 8;

    switch (_section_wall_gid) {
      case TEMPLATE_OBJ_GID.RAIL:
        var _rail_end_tile_id = get_tile_id(113, LEVEL_TILES_Y);
        var _rail_tile_vid = get_tile_id(113, LEVEL_TILES_Y + 1);
        var _rail_tile_hid = get_tile_id(113, LEVEL_TILES_Y + 2);

        if (_rail_tile_w > 1) {
          tilemap_set_at_pixel(global.tmid_walls_upper, _rail_end_tile_id, _tl_corner_x, _tl_corner_y);
          for (var j = 1; j < _rail_tile_w - 1; j++)
            tilemap_set_at_pixel(global.tmid_walls_upper, _rail_tile_hid, _tl_corner_x + (j * 8), _tl_corner_y);
          tilemap_set_at_pixel(global.tmid_walls_upper, _rail_end_tile_id, _tl_corner_x + ((_rail_tile_w - 1) * 8), _tl_corner_y);
        }
        if (_rail_tile_h > 1) {
          tilemap_set_at_pixel(global.tmid_walls_upper, _rail_end_tile_id, _tl_corner_x, _tl_corner_y);
          for (var j = 1; j < _rail_tile_h - 1; j++)
            tilemap_set_at_pixel(global.tmid_walls_upper, _rail_tile_vid, _tl_corner_x, _tl_corner_y + (j * 8));
          tilemap_set_at_pixel(global.tmid_walls_upper, _rail_end_tile_id, _tl_corner_x, _tl_corner_y + ((_rail_tile_h - 1) * 8));
        }

        break;

      case TEMPLATE_OBJ_GID.RAIL_LARGE:
        var _shift_string = get_property_value(_section[$ "properties"], "SB");

        if (_rail_tile_w > 3) { // horizontal

          switch (_pass_index) {
            case 0:
              // ends
              draw_tile_block(global.tmid_walls_upper, _tl_corner_x, _tl_corner_y, 114, LEVEL_TILES_Y + 3, 2, 3);
              draw_tile_block(global.tmid_walls_upper, _tl_corner_x + _rail_w - 16, _tl_corner_y, 114, LEVEL_TILES_Y + 3, 2, 3);
              break;

            case 1:
              // Mid Sections
              var _mid_sections = _rail_tile_w - 4;
              for (var _mid_section_index = 0; _mid_section_index < _mid_sections; _mid_section_index++) {
                draw_tile_block(global.tmid_walls_upper, _tl_corner_x + 16 + (_mid_section_index * 8), _tl_corner_y, 113, LEVEL_TILES_Y + 3, 1, 3);
              }
              break;
          }
        } else {
          _rail_tile_w = 2;
          if (_shift_string == "R")
            _tl_corner_x += 8;

          switch (_pass_index) {
            case 0:
              // Top
              draw_tile_block(global.tmid_walls_upper, _tl_corner_x, _tl_corner_y, 114, LEVEL_TILES_Y + 3, 2, 2);
              // Bottom
              draw_tile_block(global.tmid_walls_upper, _tl_corner_x, _tl_corner_y + _rail_h - 24, 114, LEVEL_TILES_Y + 3, 2, 3);
              break;

            case 1:
              // Mid Sections
              var _mid_sections = _rail_tile_h - 5;
              for (var _mid_section_index = 0; _mid_section_index < _mid_sections; _mid_section_index++) {
                draw_tile_block(global.tmid_walls_upper, _tl_corner_x, _tl_corner_y + 16 + (_mid_section_index * 8), 114, LEVEL_TILES_Y + 2, 2, 1);
              }
              break;
          }
        }
        break;
    }

    if (_pass_index == 0) {
      var _wall_inst = wall_obj_create("Objs_Upper", _tl_corner_x, _tl_corner_y, _rail_tile_w, _rail_tile_h);
      if (_section_wall_gid == TEMPLATE_OBJ_GID.RAIL) {
        _wall_inst.block_projectiles = false;
        _wall_inst.block_items = false;
      }
    }
  }
}

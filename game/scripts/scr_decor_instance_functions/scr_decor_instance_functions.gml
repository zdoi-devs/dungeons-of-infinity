// Feather disable GM2064

/// @function decor_draw(_room_index, _decor_type, _wall, _segment, [_decor_style])
/// @desc Draws one wall decoration (column, mural, light, curtain...) and creates its light if it has
/// one.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Enum.DECOR_TYPE} _decor_type Kind of wall decoration
/// @param {Struct} _wall Wall segment struct from the room template
/// @param {Real} _segment Tile position along the wall
/// @param {Real} [_decor_style] Visual variant of the decoration
function decor_draw(_room_index, _decor_type, _wall, _segment, _decor_style = 0) {
  var _pos_x, _pos_y;
  switch (_wall.gid) {
    case TEMPLATE_OBJ_GID.WALL_SIDE_T:
    case TEMPLATE_OBJ_GID.WALL_SIDE_B:
      _pos_x = _wall.x + (_segment * 8);
      _pos_y = _wall.y;
      break;

    case TEMPLATE_OBJ_GID.WALL_SIDE_L:
    case TEMPLATE_OBJ_GID.WALL_SIDE_R:
      _pos_x = _wall.x;
      _pos_y = _wall.y + (_segment * 8);
      break;
  }

  var _lights, _light_inst;
  switch (_decor_type) {
    case DECOR_TYPE.COLUMN:
      var _mirror = flip_coin_bool();
      switch (_wall.gid) {
        case TEMPLATE_OBJ_GID.WALL_SIDE_T:
          draw_tile_block(global.tmid_decor_upper, _pos_x, _pos_y, 152, LEVEL_TILES_Y, 2, 3, _mirror);
          draw_tile_block(global.tmid_water_upper, _pos_x, _pos_y + 24, 152, LEVEL_TILES_Y + 3, 2, 1, _mirror);
          break;

        case TEMPLATE_OBJ_GID.WALL_SIDE_B:
          draw_tile_block(global.tmid_water_upper, _pos_x, _pos_y - 8, 154, LEVEL_TILES_Y, 2, 1, _mirror);
          draw_tile_block(global.tmid_decor_upper, _pos_x, _pos_y, 154, LEVEL_TILES_Y + 1, 2, 3, _mirror);

          break;

        case TEMPLATE_OBJ_GID.WALL_SIDE_L:
          draw_tile_block(global.tmid_decor_upper, _pos_x, _pos_y, 152, LEVEL_TILES_Y + 4, 3, 2);
          draw_tile_block(global.tmid_water_upper, _pos_x + 24, _pos_y, 155, LEVEL_TILES_Y + 4, 1, 2);
          break;

        case TEMPLATE_OBJ_GID.WALL_SIDE_R:
          draw_tile_block(global.tmid_water_upper, _pos_x - 8, _pos_y, 148, LEVEL_TILES_Y + 4, 1, 2);
          draw_tile_block(global.tmid_decor_upper, _pos_x, _pos_y, 149, LEVEL_TILES_Y + 4, 3, 2);

          break;
      }
      break;

    case DECOR_TYPE.MURAL:
      switch (_wall.gid) {
        case TEMPLATE_OBJ_GID.WALL_SIDE_T:
          draw_tile_block(global.tmid_decor_upper, _pos_x, _pos_y, 132 + (_decor_style * 10), LEVEL_TILES_Y, 4, 3);
          break;
        case TEMPLATE_OBJ_GID.WALL_SIDE_B:
          draw_tile_block(global.tmid_decor_upper, _pos_x, _pos_y, 132 + (_decor_style * 10), LEVEL_TILES_Y + 3, 4, 3);
          break;
        case TEMPLATE_OBJ_GID.WALL_SIDE_L:
          draw_tile_block(global.tmid_decor_upper, _pos_x, _pos_y, 136 + (_decor_style * 10), LEVEL_TILES_Y, 3, 4);
          break;
        case TEMPLATE_OBJ_GID.WALL_SIDE_R:
          draw_tile_block(global.tmid_decor_upper, _pos_x, _pos_y, 139 + (_decor_style * 10), LEVEL_TILES_Y, 3, 4);
          break;
      }
      break;

    case DECOR_TYPE.LARGE_MURAL:
      draw_tile_block(global.tmid_decor_upper, _pos_x, _pos_y, 118 + ((_decor_style * 8)), VILLAGE_TILES_Y + 8, 8, 3);
      break;

    case DECOR_TYPE.LIGHTING:
      var _create_light = true;
      var _light_status = true;

      var _lights_in_proximity = false;
      var _lights_in_proximity_list = ds_list_create();
      // First do wall lights
      _lights = collision_circle_list(_pos_x + 16, _pos_y + 12, 50, obj_wall_light, true, true, _lights_in_proximity_list, false);

      for (var i = 0; i < _lights; i++) {
        // These lights are in proximity, but might be in different Rooms. If they are in the same Room, then they are flagged and will be destroyed
        var _light = _lights_in_proximity_list[| i];
        if (point_in_rectangle(_pos_x, _pos_y, CURRENT_ROOM.x, CURRENT_ROOM.y, CURRENT_ROOM.x + CURRENT_ROOM.width - 1, CURRENT_ROOM.y + CURRENT_ROOM.height - 1)) {
          _lights_in_proximity = true;
          break;
        }
      }
      // Then check for torches
      ds_list_clear(_lights_in_proximity_list);
      _lights = collision_circle_list(_pos_x + 16, _pos_y + 12, 50, obj_torch, true, true, _lights_in_proximity_list, false);

      for (var i = 0; i < _lights; i++) {
        // These lights are in proximity, but might be in different Rooms. If they are in the same Room, then they are flagged and will be destroyed
        var _light = _lights_in_proximity_list[| i];
        if (point_in_rectangle(_pos_x, _pos_y, CURRENT_ROOM.x, CURRENT_ROOM.y, CURRENT_ROOM.x + CURRENT_ROOM.width - 1, CURRENT_ROOM.y + CURRENT_ROOM.height - 1)) {
          _lights_in_proximity = true;
          break;
        }
      }
      ds_list_destroy(_lights_in_proximity_list);

      if (_lights_in_proximity) {
        _create_light = false;
      } else {
        if (CURRENT_ROOM.Lighting) {
          _light_status = (chance_roll(CHANCE_DECOR_LIGHTS_LIT) || _decor_style == 1) && global.room_lights_on < global.room_lights_on_max && global.challenge_options[CHALLENGE_OPTION.DARKNESS] != CHALLENGE_OPTION_DARKNESS.NO_LIGHTS;
          if (_light_status)
            global.room_lights_on++;
        }
      }

      if (_create_light) {
        switch (_wall.gid) {
          case TEMPLATE_OBJ_GID.WALL_SIDE_T:
            _light_inst = instance_create_layer(_pos_x, _pos_y + 8, "ObjsDoors_Upper", obj_wall_light, { room_index: _room_index, Location: DIR_TOP, Status: _light_status });
            break;
          case TEMPLATE_OBJ_GID.WALL_SIDE_B:
            _light_inst = instance_create_layer(_pos_x, _pos_y, "ObjsDoors_Upper", obj_wall_light, { room_index: _room_index, Location: DIR_BOTTOM, Status: _light_status });
            break;
          case TEMPLATE_OBJ_GID.WALL_SIDE_R:
            _light_inst = instance_create_layer(_pos_x, _pos_y, "ObjsDoors_Upper", obj_wall_light, { room_index: _room_index, Location: DIR_RIGHT, Status: _light_status });
            break;
          case TEMPLATE_OBJ_GID.WALL_SIDE_L:
            _light_inst = instance_create_layer(_pos_x + 8, _pos_y, "ObjsDoors_Upper", obj_wall_light, { room_index: _room_index, Location: DIR_LEFT, Status: _light_status });
            break;
        }
      }

      break;
  }
}

/// @function decor_draw_fill_wall(_room_index, _wall, _decor_type, _amount, [_style])
/// @desc Spreads a number of decorations evenly over a wall.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Struct} _wall Wall segment struct from the room template
/// @param {Enum.DECOR_TYPE} _decor_type Kind of wall decoration
/// @param {Real} _amount Number of decorations
/// @param {Real} [_style] Visual variant of the decoration
function decor_draw_fill_wall(_room_index, _wall, _decor_type, _amount, _style = 0) {
  var _wall_tile_len = decor_wall_tile_len(_wall);

  var _tile_w = global.decor_tile_w[_decor_type];

  if (_amount == 0)
    exit;

  var _decor_space_w = _amount * _tile_w;

  var _spaces = _amount + 1;
  var _space_w = floor((_wall_tile_len - _decor_space_w) / _spaces) + 2;

  var _total_space = _decor_space_w + ((_spaces - 2) * _space_w);
  var _segment = floor((_wall_tile_len - _total_space) / 2);

  for (var i = 0; i < _amount; i++) {
    if (decor_wall_get_segment_status(_wall, _decor_type, _segment, _tile_w)) {
      decor_draw(_room_index, _decor_type, _wall, _segment, _style);
      decor_wall_set_segment_status(_wall, _segment, _tile_w, WALL_SEGMENT_STATUS.INVALID);
    }
    _segment += (_tile_w + _space_w);
  }
}

/// @function decor_fill_wall_from_segment(_room_index, _wall, _decor_type, _segment, _spacing, _dir, [_decor_style])
/// @desc Repeats a decoration along a wall, starting at one position, until it no longer fits.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Struct} _wall Wall segment struct from the room template
/// @param {Enum.DECOR_TYPE} _decor_type Kind of wall decoration
/// @param {Real} _segment Tile position along the wall
/// @param {Real} _spacing Tiles between decorations
/// @param {Real} _dir Way to walk along the wall (1 or -1)
/// @param {Real} [_decor_style] Visual variant of the decoration
function decor_fill_wall_from_segment(_room_index, _wall, _decor_type, _segment, _spacing, _dir, _decor_style = 0) {
  var _tile_w = global.decor_tile_w[_decor_type];

  while (decor_wall_get_segment_status(_wall, _decor_type, _segment, _tile_w)) {
    if (_decor_type == DECOR_TYPE.MURAL && !global.replaced_mural_with_light && chance_roll(CHANCE_DECOR_REPLACE_MURAL_WITH_LIGHT)) {
      // Sometimes replace a mural with a light, but only once per wall
      decor_draw(_room_index, DECOR_TYPE.LIGHTING, _wall, _segment, _decor_style);
      global.replaced_mural_with_light = true;
    } else {
      decor_draw(_room_index, _decor_type, _wall, _segment, _decor_style);
    }
    decor_wall_set_segment_status(_wall, _segment, _tile_w, WALL_SEGMENT_STATUS.INVALID);
    _segment += ((_tile_w + _spacing) * _dir);
  }
}

/// @function dungeon_draw_wall_decor(_room_index)
/// @desc Decorates the walls of a room: curtains, columns, murals, lights and cracks.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_draw_wall_decor(_room_index) {
  switch (global.level.Index) {
    case DUNGEON_LEVEL.START:
    case DUNGEON_LEVEL.VILLAGE:
    case DUNGEON_LEVEL.MINES:
    case DUNGEON_LEVEL.AGHANIM2:
      exit;

    case DUNGEON_LEVEL.SEWERS:
      if (template_check(_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.UNIQUE, "TMNT"))
        exit;
      break;

    case DUNGEON_LEVEL.MOLDORMS_LAIR:
      if (template_check(_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.BOSS, "Moldorm"))
        exit;
      break;
  }

  // goal:
  // Gather information about each blank wall from the template data. Create arrays representing each 8x24px wall segment,
  // Where each array element has a code to represent if it's safe to place a decor there.

  wall_decor_init_segments(_room_index);
  wall_data_count[UPPER] = array_length(wall_data[UPPER]);

  wall_decor_check_doors(_room_index);

  wall_decor_check_tiles();

  // Draw random cracks

  wall_decor_draw_cracks();

  // Draw decor on walls

  wall_decor_draw_all(_room_index);

  // Draw random vines

  wall_decor_draw_vines(_room_index);

  wall_array = 0;
  walls = 0;
  wall_data = 0;
  wall_data_count = 0;
}

/// @function wall_decor_init_segments(_room_index)
/// @desc Splits every wall of a room into segments that can hold decor.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function wall_decor_init_segments(_room_index) {
  wall_array[0] = struct_exists(CURRENT_ROOM.Template, "WallsLower") ? CURRENT_ROOM.Template.WallsLower : array_create(0);
  wall_array[1] = CURRENT_ROOM.Template.WallsUpper;
  walls[0] = array_length(wall_array[0]);
  walls[1] = array_length(wall_array[1]);
  wall_data[0] = array_create(0);
  wall_data[1] = array_create(0);

  var _wall;
  for (var _floor_level = 0; _floor_level < 2; _floor_level++) {
    if (walls[_floor_level] == 0)
      continue;

    for (var _wall_index = 0; _wall_index < walls[_floor_level]; _wall_index++) {
      if (get_property_value(wall_array[_floor_level][_wall_index].properties, "NoDecor") != -1)
        continue;

      _wall = wall_array[_floor_level][_wall_index];
      var _wall_x = CURRENT_ROOM.x + _wall.x;
      var _wall_y = CURRENT_ROOM.y + _wall.y;
      var _gid = _wall.gid;
      var _wall_tile_w = _wall.width / 8;
      var _wall_tile_h = _wall.height / 8;

      var _gid_t = (_gid == TEMPLATE_OBJ_GID.WALL_SIDE_T || _gid == TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T);
      var _gid_b = (_gid == TEMPLATE_OBJ_GID.WALL_SIDE_B || _gid == TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B);
      var _gid_l = (_gid == TEMPLATE_OBJ_GID.WALL_SIDE_L || _gid == TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L);
      var _gid_r = (_gid == TEMPLATE_OBJ_GID.WALL_SIDE_R || _gid == TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R);

      var _gid_tb = _gid_t || _gid_b;
      var _gid_lr = _gid_l || _gid_r;

      // If wall is a side wall, add the whole wall struct to wall_data array
      if (_gid_tb || _gid_lr) {
        // If the wall segment won't be wide enough to put a decor, then pass to the next one
        if (_gid_tb && _wall_tile_w < 4)
          continue;
        if (_gid_lr && _wall_tile_h < 4)
          continue;

        var _wall_data_index = array_length(wall_data[_floor_level]);
        array_insert(wall_data[_floor_level], _wall_data_index, struct_copy(wall_array[_floor_level][_wall_index]));

        _wall = wall_data[_floor_level][_wall_data_index];
        // Replace x/y of the struct data with real world data x/y
        _wall.x = _wall_x;
        _wall.y = _wall_y;
        _wall[$ "tile_w"] = _wall_tile_w;
        _wall[$ "tile_h"] = _wall_tile_h;

        _wall[$ "Doors"] = array_create(0); // Keep track of the doors that are on the wall

        // Create array in the wall struct with WallTileW elements, where each element will hold data which will determine if we can place a decor at that location
        // Create the array will all WALL_SEGMENT_STATUS.VALID(meaning safe to place a decor). Will set back to WALL_SEGMENT_STATUS.INVALID once conditions are met that can't place a decor there
        _wall[$ "wall_segments"] = array_create((_gid_tb ? _wall_tile_w : _wall_tile_h), WALL_SEGMENT_STATUS.VALID);
      }
    }
  }

  wall_data_count[LOWER] = array_length(wall_data[LOWER]);
}

/// @function wall_decor_check_doors(_room_index)
/// @desc Marks the wall segments behind doors as used, and places curtains next to them.
/// @param {Real} _room_index Index of the room in global.level.Rooms
function wall_decor_check_doors(_room_index) {
  var _curtain_type = level_curtain_type(global.level.Index);

  // check all created doors to see if they overlap the walls, and set those positions in the wall_data to false;
  var _pos_x, _pos_y, _curtain_inst, _segment;
  with (obj_door) {
    // If door is not in Room, go to next
    if (!point_in_rectangle(x, y, CURRENT_ROOM.x, CURRENT_ROOM.y, CURRENT_ROOM.x + CURRENT_ROOM.width - 1, CURRENT_ROOM.y + CURRENT_ROOM.height - 1))
      continue;

    // For each door, check each wall_data to see if any of the doors overlap.
    for (var _wall_data_index = 0; _wall_data_index < other.wall_data_count[floor_level]; _wall_data_index++) {
      var _wall = other.wall_data[floor_level][_wall_data_index];
      var _wall_tile_w = array_length(_wall.wall_segments);
      var _gid_t = (_wall.gid == TEMPLATE_OBJ_GID.WALL_SIDE_T || _wall.gid == TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T);
      var _gid_b = (_wall.gid == TEMPLATE_OBJ_GID.WALL_SIDE_B || _wall.gid == TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B);

      if (point_in_rectangle(x, y, _wall.x, _wall.y, _wall.x + _wall.width - 1, _wall.y + _wall.height - 1)) {
        // Add door instance to door array
        array_push(_wall.Doors, id);
        break;
      }
    }

    // Put random vines on doors if it's a vine level
    // If it's a curtain level, then do it more systematically (if there's only 1 door, draw columns on each side, etc)

    if (floor_level == LOWER || Status != DOOR_STATUS.OPEN || entrance)
      continue;

    if (_curtain_type == CURTAIN_TYPE.VINES) {
      var _to_special_room = false;
      if (ConnectedRoomIndex != -1) {
        _to_special_room = (global.level.dungeon_template.Rooms[ConnectedRoomIndex].SpecialObj == SPECIAL_DUNGEON_OBJ.SPECIAL_ROOM);
      }
      if ((chance_roll(CHANCE_DECOR_CURTAIN_OVER_DOOR) || (_to_special_room && chance_roll(CHANCE_DECOR_CURTAIN_OVER_DOOR_SECRET)))) {
        _pos_x = x;
        _pos_y = y;
        var _door_location = Location;
        switch (Location) {
          case "Bottom":
            _pos_y -= 8;
            break;
          case "Right":
            _pos_x -= 8;
            break;
        }
        _curtain_inst = instance_create_layer(_pos_x, _pos_y, "ObjsDoors_Upper", obj_curtain, { Location: _door_location, door_inst: id });
      }
    }
  }
}

/// @function wall_decor_check_tiles()
/// @desc Marks the wall segments that hold tiles or objects as used.
/// @self Id.Instance
function wall_decor_check_tiles() {
  // Check each segment for each wall for obj collisions like walls, wall lights, etc
  var _seg_pos_x, _seg_pos_y;
  for (var _floor_level = 0; _floor_level < 2; _floor_level++) {
    var _tmid = (_floor_level == 0 ? global.tmid_floor_lower : global.tmid_floor_upper);

    for (var _wall_data_index = 0; _wall_data_index < wall_data_count[_floor_level]; _wall_data_index++) {
      var _wall = wall_data[_floor_level][_wall_data_index];
      var _wall_x = _wall.x;
      var _wall_y = _wall.y;
      var _wall_w = _wall.width;
      var _wall_h = _wall.height;
      var _wall_tile_w = array_length(_wall.wall_segments);
      var _wall_gid = _wall.gid;

      wall_decor_check_wall(_wall, _wall_x, _wall_y, _wall_tile_w, _tmid);
    }
  }
}

/// @function wall_decor_check_wall(_wall, _wall_x, _wall_y, _wall_tile_w, _tmid)
/// @desc Marks the segments of one wall that hold tiles or objects as used.
/// @param {Struct} _wall Wall data with its segments
/// @param {Real} _wall_x X position of the wall
/// @param {Real} _wall_y Y position of the wall
/// @param {Real} _wall_tile_w Number of wall segments
/// @param {Id.TileMapElement} _tmid Floor tilemap of the wall's floor
function wall_decor_check_wall(_wall, _wall_x, _wall_y, _wall_tile_w, _tmid) {
  for (var _seg_index = 0; _seg_index < _wall_tile_w; _seg_index++) {
    switch (_wall.gid) {
      case TEMPLATE_OBJ_GID.WALL_SIDE_T:
        var _seg_pos_x = _wall_x + (_seg_index * 8);
        if (collision_rectangle(_seg_pos_x, _wall_y, _seg_pos_x + 7, _wall_y + 24, obj_wall_light, false, true) != noone ||
          collision_rectangle(_seg_pos_x, _wall_y, _seg_pos_x + 7, _wall_y + 24, obj_curtain, false, true) != noone ||
          collision_rectangle(_seg_pos_x, _wall_y, _seg_pos_x + 7, _wall_y + 24, obj_door, false, true) != noone) {
          decor_wall_set_segment_status(_wall, _seg_index, 1, WALL_SEGMENT_STATUS.INVALID);
          break;
        }

        // Check for shop carpet edge, doesn't look good when column is on top of carpet
        if (tilemap_get_at_pixel(_tmid, _seg_pos_x, _wall_y + 24) == get_tile_id(28, 0)) {
          decor_wall_set_segment_status(_wall, _seg_index, 1, WALL_SEGMENT_STATUS.VALID_MURAL_ONLY);
          break;
        }

        // Check below segment to see if there's a wall or no lower floor, in which case don't add column there
        if (collision_rectangle(_seg_pos_x, _wall_y + 24, _seg_pos_x + 7, _wall_y + 32, obj_wall, false, true) != noone ||
          tilemap_get_at_pixel(_tmid, _seg_pos_x, _wall_y + 24) == 0) {
          decor_wall_set_segment_status(_wall, _seg_index, 1, WALL_SEGMENT_STATUS.VALID_NO_COLUMN);
          break;
        }

        break;

      case TEMPLATE_OBJ_GID.WALL_SIDE_B:
        _seg_pos_x = _wall_x + (_seg_index * 8);
        if (collision_rectangle(_seg_pos_x, _wall_y, _seg_pos_x + 7, _wall_y + 24, obj_wall_light, false, true) != noone ||
          collision_rectangle(_seg_pos_x, _wall_y, _seg_pos_x + 7, _wall_y + 24, obj_curtain, false, true) != noone ||
          collision_rectangle(_seg_pos_x, _wall_y, _seg_pos_x + 7, _wall_y + 24, obj_door, false, true) != noone) {
          decor_wall_set_segment_status(_wall, _seg_index, 1, WALL_SEGMENT_STATUS.INVALID);
          break;
        }

        if (collision_rectangle(_seg_pos_x, _wall_y - 8, _seg_pos_x + 7, _wall_y - 1, obj_wall, false, true) != noone ||
          tilemap_get_at_pixel(_tmid, _seg_pos_x, _wall_y - 1) == 0) {
          decor_wall_set_segment_status(_wall, _seg_index, 1, WALL_SEGMENT_STATUS.VALID_NO_COLUMN);
          break;
        }

        break;

      case TEMPLATE_OBJ_GID.WALL_SIDE_L:
        var _seg_pos_y = _wall_y + (_seg_index * 8);
        if (collision_rectangle(_wall_x, _seg_pos_y, _wall_x + 24, _seg_pos_y + 7, obj_wall_light, false, true) != noone ||
          collision_rectangle(_wall_x, _seg_pos_y, _wall_x + 24, _seg_pos_y + 7, obj_curtain, false, true) != noone ||
          collision_rectangle(_wall_x, _seg_pos_y, _wall_x + 24, _seg_pos_y + 7, obj_door, false, true) != noone) {
          decor_wall_set_segment_status(_wall, _seg_index, 1, WALL_SEGMENT_STATUS.INVALID);
          break;
        }

        // Check for shop carpet edge, doesn't look good when column is on top of carpet
        if (tilemap_get_at_pixel(_tmid, _wall_x + 24, _seg_pos_y) == get_tile_id(27, 1)) {
          decor_wall_set_segment_status(_wall, _seg_index, 1, WALL_SEGMENT_STATUS.VALID_MURAL_ONLY);
          break;
        }

        if (collision_rectangle(_wall_x + 24, _seg_pos_y, _wall_x + 32, _seg_pos_y + 7, obj_wall, false, true) != noone ||
          tilemap_get_at_pixel(_tmid, _wall_x + 24, _seg_pos_y) == 0) {
          decor_wall_set_segment_status(_wall, _seg_index, 1, WALL_SEGMENT_STATUS.VALID_NO_COLUMN);
          break;
        }

        break;

      case TEMPLATE_OBJ_GID.WALL_SIDE_R:
        _seg_pos_y = _wall_y + (_seg_index * 8);
        if (collision_rectangle(_wall_x, _seg_pos_y, _wall_x + 24, _seg_pos_y + 7, obj_wall_light, false, true) != noone ||
          collision_rectangle(_wall_x, _seg_pos_y, _wall_x + 24, _seg_pos_y + 7, obj_curtain, false, true) != noone ||
          collision_rectangle(_wall_x, _seg_pos_y, _wall_x + 24, _seg_pos_y + 7, obj_door, false, true) != noone) {
          decor_wall_set_segment_status(_wall, _seg_index, 1, WALL_SEGMENT_STATUS.INVALID);
          break;
        }

        // Check for shop carpet edge, doesn't look good when column is on top of carpet
        if (tilemap_get_at_pixel(_tmid, _wall_x - 1, _seg_pos_y) == get_tile_id(29, 1)) {
          decor_wall_set_segment_status(_wall, _seg_index, 1, WALL_SEGMENT_STATUS.VALID_MURAL_ONLY);
          break;
        }

        if (collision_rectangle(_wall_x - 8, _seg_pos_y, _wall_x - 1, _seg_pos_y + 7, obj_wall, false, true) != noone ||
          tilemap_get_at_pixel(_tmid, _wall_x - 1, _seg_pos_y) == 0) {
          decor_wall_set_segment_status(_wall, _seg_index, 1, WALL_SEGMENT_STATUS.VALID_NO_COLUMN);
          break;
        }

        break;
    }
  }
}

/// @function wall_decor_draw_cracks()
/// @desc Draws random cracks on the walls.
/// @self Id.Instance
function wall_decor_draw_cracks() {
  var _flip, _rotate;
  for (var _floor_level = 0; _floor_level < 2; _floor_level++) {
    var _tmid = (_floor_level == LOWER ? global.tmid_decor_lower : global.tmid_decor_upper);

    for (var _wall_data_index = 0; _wall_data_index < wall_data_count[_floor_level]; _wall_data_index++) {
      var _wall = wall_data[_floor_level][_wall_data_index];

      var _wall_tile_w = array_length(_wall.wall_segments);

      var _max_cracks = min(floor(_wall_tile_w / 2), cracks_max_amount());
      var _cracks = irandom(_max_cracks);

      for (var i = 0; i < _cracks; i++) {
        var _segment = irandom(_wall_tile_w - 2);

        var _mirror = flip_coin_bool();
        _flip = false;
        _rotate = false;

        if (decor_wall_get_segment_status(_wall, DECOR_TYPE.CRACKS, _segment, 2)) {
          var _pos_x, _pos_y;
          switch (_wall.gid) {
            case TEMPLATE_OBJ_GID.WALL_SIDE_T:
            case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T:
              _pos_x = _wall.x + (_segment * 8);
              _pos_y = _wall.y + 8;
              break;

            case TEMPLATE_OBJ_GID.WALL_SIDE_B:
            case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B:
              _pos_x = _wall.x + (_segment * 8);
              _pos_y = _wall.y;
              _flip = true;
              break;

            case TEMPLATE_OBJ_GID.WALL_SIDE_L:
            case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L:
              _pos_x = _wall.x + 8;
              _pos_y = _wall.y + (_segment * 8);
              _flip = true;
              _rotate = true;
              break;

            case TEMPLATE_OBJ_GID.WALL_SIDE_R:
            case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R:
              _pos_x = _wall.x;
              _pos_y = _wall.y + (_segment * 8);
              _rotate = true;
              break;
          }

          draw_tile_block(_tmid, _pos_x, _pos_y, 94, LEVEL_TILES_Y + 4, 2, 2, _mirror, _flip, _rotate);
        }
      }
    }
  }
}

/// @function wall_decor_draw_all(_room_index)
/// @desc Draws the lights, murals, columns and other decor on the walls.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function wall_decor_draw_all(_room_index) {
  global.room_lights_on = 0;
  global.room_lights_on_max = min(3 * CURRENT_ROOM.GridW * CURRENT_ROOM.GridH, 8);
  // If more than 3 lights are used, then always set remaining to off. We shuffle position list so it's not always the same lights that get turned off.

  global.replaced_mural_with_light = false; // Sometimes replace a mural with a light. Only should be done once so keep track with this variable

  var _decor_type, _mural_style, _segment_index;
  for (var _wall_data_index = 0; _wall_data_index < wall_data_count[UPPER]; _wall_data_index++) {
    var _wall = wall_data[UPPER][_wall_data_index];
    var _wall_x = _wall.x;
    var _wall_y = _wall.y;
    var _wall_w = _wall.width;
    var _wall_h = _wall.height;
    var _wall_tile_w = array_length(_wall.wall_segments);
    var _wall_gid = _wall.gid;
    var _properties_array = _wall.properties;
    var _light = get_property_value(_properties_array, "Light");

    var _doors = array_length(_wall.Doors);

    var _column_count = floor(_wall_tile_w / 4);

    if (_doors == 0) {
      var _column = (_column_count > 2 ? DECOR_TYPE.COLUMN : DECOR_TYPE.MURAL);

      switch (global.level.Index) {
        default:
          _decor_type = choose(DECOR_TYPE.MURAL, _column, DECOR_TYPE.LIGHTING, DECOR_TYPE.LIGHTING, DECOR_TYPE.LIGHTING);
          break;

        case DUNGEON_LEVEL.CATACOMBS:
          _decor_type = choose(DECOR_TYPE.MURAL, DECOR_TYPE.MURAL, _column, DECOR_TYPE.LIGHTING);
          break;

        case DUNGEON_LEVEL.AGHANIM1:
          if (_wall_gid == TEMPLATE_OBJ_GID.WALL_SIDE_T && _wall_tile_w mod 2 == 0) {
            _decor_type = choose(DECOR_TYPE.MURAL, _column, DECOR_TYPE.LARGE_MURAL, DECOR_TYPE.LIGHTING, DECOR_TYPE.LIGHTING, DECOR_TYPE.LIGHTING);
          } else {
            _decor_type = choose(DECOR_TYPE.MURAL, _column, DECOR_TYPE.LIGHTING, DECOR_TYPE.LIGHTING, DECOR_TYPE.LIGHTING);
          }
          break;
      }

      if (_light != -1 && global.challenge_options[CHALLENGE_OPTION.DARKNESS] != CHALLENGE_OPTION_DARKNESS.NO_LIGHTS) {
        _decor_type = DECOR_TYPE.LIGHTING;
      }

      switch (_decor_type) {
        case DECOR_TYPE.MURAL:
          _mural_style = flip_coin_bin();

          switch (global.level.Index) {
            case DUNGEON_LEVEL.CATACOMBS:
              decor_draw_fill_wall(_room_index, _wall, _decor_type, floor(_wall_tile_w / 5), _mural_style);
              break;

            default:
              decor_draw_fill_wall(_room_index, _wall, _decor_type, choose(0, irandom(floor(_wall_tile_w / 7))), _mural_style);
              break;
          }
          break;

        case DECOR_TYPE.LARGE_MURAL:
          _mural_style = flip_coin_bin();
          decor_draw_fill_wall(_room_index, _wall, _decor_type, irandom_range(1, floor(_wall_tile_w / 11)), _mural_style);
          break;

        case DECOR_TYPE.COLUMN:
          decor_draw_fill_wall(_room_index, _wall, _decor_type, _column_count);
          break;

        case DECOR_TYPE.LIGHTING:
          decor_draw_fill_wall(_room_index, _wall, _decor_type, floor(_wall_tile_w / 22), 1);
          break;
      }
    } else if (_doors == 1 && _wall_tile_w >= 18) { // Draw a decor on each side of the door

      var _decor_style = 0;
      if (_column_count > 2) {
        _decor_type = choose(DECOR_TYPE.MURAL, DECOR_TYPE.COLUMN);
      } else {
        _decor_type = DECOR_TYPE.MURAL;
      }

      if (_decor_type == DECOR_TYPE.MURAL)
        _decor_style = flip_coin_bin();

      var _decor_tile_w = global.decor_tile_w[_decor_type];

      var _door = _wall.Doors[0];

      var _door_pos_x = _door.x;
      var _door_pos_y = _door.y;

      if (_wall_gid == TEMPLATE_OBJ_GID.WALL_SIDE_T || _wall_gid == TEMPLATE_OBJ_GID.WALL_SIDE_B) {
        _segment_index = (_door_pos_x - _wall_x) / 8;
      } else {
        _segment_index = (_door_pos_y - _wall_y) / 8;
      }

      decor_fill_wall_from_segment(_room_index, _wall, _decor_type, _segment_index + 6, 4, 1, _decor_style);

      decor_fill_wall_from_segment(_room_index, _wall, _decor_type, _segment_index - _decor_tile_w - 2, 4, -1, _decor_style);
    }
  }
}

/// @function wall_decor_draw_vines(_room_index)
/// @desc Draws random vines on the walls.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function wall_decor_draw_vines(_room_index) {
  var _level_curtain_type = level_curtain_type(global.level.Index);

  for (var _wall_data_index = 0; _wall_data_index < wall_data_count[UPPER]; _wall_data_index++) {
    var _wall = wall_data[UPPER][_wall_data_index];

    if (_level_curtain_type != CURTAIN_TYPE.VINES || _wall.gid == TEMPLATE_OBJ_GID.WALL_SIDE_B)
      continue; // They don't look as good on the bottom, curtains only

    var _wall_tile_w = array_length(_wall.wall_segments);

    repeat (irandom(6 * min(CURRENT_ROOM.GridW * CURRENT_ROOM.GridH, 2))) { // Double it if Room is either 2 wide or 2 high

      var _curtain_inst = noone;
      var _wall_pos_x = _wall.x;
      var _wall_pos_y = _wall.y;
      var _segment = irandom(_wall_tile_w - 4);

      switch (_wall.gid) {
        case TEMPLATE_OBJ_GID.WALL_SIDE_T:
          if (decor_wall_get_segment_status(_wall, DECOR_TYPE.CURTAIN, _segment, 4)) {
            decor_wall_set_segment_status(_wall, _segment, 4, WALL_SEGMENT_STATUS.INVALID);
            _curtain_inst = instance_create_layer(_wall_pos_x + (_segment * 8), _wall_pos_y, "ObjsDoors_Upper", obj_curtain, { Location: (_wall.gid == TEMPLATE_OBJ_GID.WALL_SIDE_T ? "Top" : "Bottom"), door_inst: noone });
          }
          break;

        case TEMPLATE_OBJ_GID.WALL_SIDE_R:
          _wall_pos_x -= 8;
        case TEMPLATE_OBJ_GID.WALL_SIDE_L:
          if (decor_wall_get_segment_status(_wall, DECOR_TYPE.CURTAIN, _segment, 4)) {
            decor_wall_set_segment_status(_wall, _segment, 4, WALL_SEGMENT_STATUS.INVALID);
            _curtain_inst = instance_create_layer(_wall_pos_x, _wall_pos_y + (_segment * 8), "ObjsDoors_Upper", obj_curtain, { Location: (_wall.gid == TEMPLATE_OBJ_GID.WALL_SIDE_L ? "Left" : "Right"), door_inst: noone });
          }
          break;
      }

      if (_curtain_inst != noone) {
        // Check if curtain collides with other objects. If so, destroy it
        with (_curtain_inst) {
          if (instance_place(x, y, obj_pot) != noone) {
            instance_destroy(self);
            _curtain_inst = noone;
            break;
          }
          if (instance_place(x, y, obj_crystal_switch) != noone) {
            instance_destroy(self);
            _curtain_inst = noone;
            break;
          }
          if (instance_place(x, y, obj_item) != noone) {
            instance_destroy(self);
            _curtain_inst = noone;
            break;
          }
          if (instance_place(x, y, obj_curtain) != noone) {
            instance_destroy(self);
            _curtain_inst = noone;
            break;
          }
          if (instance_place(x, y, obj_wall_light) != noone) {
            instance_destroy(self);
            _curtain_inst = noone;
            break;
          }
        }
      }
    }
  }
}

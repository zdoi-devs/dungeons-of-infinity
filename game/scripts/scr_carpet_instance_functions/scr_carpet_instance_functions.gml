/// @function dungeon_draw_carpets(_room_index)
/// @desc Draws the carpet strips of a room, using the paths in its template.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_draw_carpets(_room_index) {
  global.spawned_carpets = false;
  global.spawned_carpet_style = CARPET_STYLE.NONE;

  if (!variable_struct_exists(CURRENT_ROOM.Template, "Carpets"))
    exit;

  switch (global.level.Index) {
    default:
      exit;

    case DUNGEON_LEVEL.CASTLE:
    case DUNGEON_LEVEL.WATER_TEMPLE:
    case DUNGEON_LEVEL.AGHANIM1:
      break;
  }

  if (CURRENT_ROOM.Section_ID != 0)
    exit;

  if (obstacle_class_check(_room_index, ROOM_OBSTACLE_CLASS.MOVING_FLOORS))
    exit;

  if (!chance_roll(CHANCE_DECOR_CARPETS) && !STARTING_ROOM)
    exit;

  var _carpet_array = CURRENT_ROOM.Template[$ "Carpets"];
  var _carpet_count = array_length(_carpet_array);

  var _door_array = CURRENT_ROOM.Doors;
  var _door_count = array_length(_door_array);

  if (_carpet_count > 0 && _door_count >= 2 && _room_index != global.level.room_index_entrance) {
    // Determine if there's at least 1 connection possible based on the doors

    var _matches = 0;

    for (var i = 0; i < _door_count; i++) {
      var _door = _door_array[i];

      if (_door.Status == DOOR_STATUS.UNUSED || _door.Status == DOOR_STATUS.SECRET_CLOSED || _door.Status == DOOR_STATUS.SECRET_OPEN || _door.Status == DOOR_STATUS.CURTAIN)
        continue;

      for (var _carpet_index = 0; _carpet_index < _carpet_count; _carpet_index++) {
        var _carpet = _carpet_array[_carpet_index];

        if (_carpet.gid != TEMPLATE_OBJ_GID.CARPET_H && _carpet.gid != TEMPLATE_OBJ_GID.CARPET_V)
          continue;

        var _from_door_list = csv_to_list(get_property_value(_carpet.properties, "DoorsFrom"));

        if (ds_list_find_index(_from_door_list, _door.Position) != -1) {
          _matches++;
          break;
        }
        ds_list_destroy(_from_door_list);
      }

      if (_matches >= 2)
        break;
    }

    if (_matches >= 2) {
      var _door_position_list = ds_list_create();

      for (var i = 0; i < _door_count; i++) {
        var _door = _door_array[i];
        if (_door.Status == DOOR_STATUS.UNUSED || _door.Status == DOOR_STATUS.SECRET_CLOSED || _door.Status == DOOR_STATUS.SECRET_OPEN || _door.Status == DOOR_STATUS.CURTAIN)
          continue;
        ds_list_add(_door_position_list, _door.Position);
      }

      for (var _pass = 0; _pass < 2; _pass++) { // 1st pass do H/V carpets, then corners

        for (var _carpet_index = 0; _carpet_index < _carpet_count; _carpet_index++) {
          var _carpet = _carpet_array[_carpet_index];
          var _carpet_gid = _carpet.gid;
          var _carpet_x = CURRENT_ROOM.x + _carpet.x;
          var _carpet_y = CURRENT_ROOM.y + _carpet.y;
          var _carpet_x2 = _carpet_x + _carpet.width - 1;
          var _carpet_y2 = _carpet_y + _carpet.height - 1;
          var _carpet_tile_w = _carpet.width / 8;
          var _carpet_tile_h = _carpet.height / 8;

          var _tmid = get_floor_level_tmid("Tiles_Floor", _carpet_x, _carpet_y);

          door_list[1] = csv_to_list(get_property_value(_carpet.properties, "DoorsFrom"));
          door_list[2] = csv_to_list(get_property_value(_carpet.properties, "DoorsTo"));
          Doors[1] = ds_list_size(door_list[1]);
          Doors[2] = ds_list_size(door_list[2]);

          switch (_carpet_gid) {
            case TEMPLATE_OBJ_GID.CARPET_H:
            case TEMPLATE_OBJ_GID.CARPET_V:
              carpet_draw_strip(_room_index, _door_position_list, _pass, _carpet_gid, _carpet_x, _carpet_y, _carpet_tile_w, _carpet_tile_h, _tmid);
              break;

            default:
              carpet_draw_joint(_pass, _carpet_gid, _carpet_x, _carpet_y, _carpet_x2, _carpet_y2, _tmid);

              break;
          }

          ds_list_destroy(door_list[1]);
          ds_list_destroy(door_list[2]);
        }
      }

      ds_list_destroy(_door_position_list);
    }

    if (global.spawned_carpets)
      exit;
  }
}

/// @function carpet_draw_strip(_room_index, _door_position_list, _pass, _carpet_gid, _carpet_x, _carpet_y, _carpet_tile_w, _carpet_tile_h, _tmid)
/// @desc Draws a horizontal or vertical carpet between two doors.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Id.DsList} _door_position_list Positions of the doors carpets may lead to
/// @param {Real} _pass 0 draws the strips, 1 draws the pieces that join them
/// @param {Enum.TEMPLATE_OBJ_GID} _carpet_gid Kind of carpet piece
/// @param {Real} _carpet_x Left edge of the carpet
/// @param {Real} _carpet_y Top edge of the carpet
/// @param {Real} _carpet_tile_w Width of the carpet in tiles
/// @param {Real} _carpet_tile_h Height of the carpet in tiles
/// @param {Id.TileMapElement} _tmid Floor tilemap of the wall's floor
function carpet_draw_strip(_room_index, _door_position_list, _pass, _carpet_gid, _carpet_x, _carpet_y, _carpet_tile_w, _carpet_tile_h, _tmid) {
  if (_pass != 0)
    exit;

  // Check if door list 1/2 has door locations that exist. If so, then draw carpet

  door_match[1] = false;
  door_match[2] = false;

  for (var _door_set_index = 1; _door_set_index <= 2; _door_set_index++) {
    for (var i = 0; i < Doors[_door_set_index]; i++) {
      var _door_position_str = door_list[_door_set_index][| i];
      if (_door_position_str == "") {
        continue;
      }

      var _door_position = real(_door_position_str);

      // check if door is invalid, if so continue;
      var _invalid_door = false;
      var _room_doors = array_length(CURRENT_ROOM.Doors);
      for (var _room_door_index = 0; _room_door_index < _room_doors; _room_door_index++) {
        var _room_door_position = DUNGEON_ROOM.Doors[_room_door_index].Position;
        var _room_door_status = CURRENT_ROOM.Doors[_room_door_index].Status;
        if (_room_door_position == _door_position && carpet_invalid_door(_room_door_status)) {
          _invalid_door = true;
          break;
        }
      }
      if (_invalid_door)
        continue;

      if (ds_list_find_index(_door_position_list, _door_position) != -1) {
        door_match[_door_set_index] = true;
        break;
      }
    }
  }

  if (door_match[1] && door_match[2]) {
    if (_carpet_gid == TEMPLATE_OBJ_GID.CARPET_H)
      carpet_draw_h(_carpet_x, _carpet_y, _carpet_tile_w, _carpet_tile_h, _tmid);
    else
      carpet_draw_v(_carpet_x, _carpet_y, _carpet_tile_w, _carpet_tile_h, _tmid);

    global.spawned_carpets = true;
    global.spawned_carpet_style = CARPET_STYLE.PATH;
  }
}

/// @function carpet_draw_joint(_pass, _carpet_gid, _carpet_x, _carpet_y, _carpet_x2, _carpet_y2, _tmid)
/// @desc Draws a carpet piece that joins the strips.
/// @param {Real} _pass 0 draws the strips, 1 draws the pieces that join them
/// @param {Enum.TEMPLATE_OBJ_GID} _carpet_gid Kind of carpet piece
/// @param {Real} _carpet_x Left edge of the carpet
/// @param {Real} _carpet_y Top edge of the carpet
/// @param {Real} _carpet_x2 Right edge of the carpet
/// @param {Real} _carpet_y2 Bottom edge of the carpet
/// @param {Id.TileMapElement} _tmid Floor tilemap of the wall's floor
function carpet_draw_joint(_pass, _carpet_gid, _carpet_x, _carpet_y, _carpet_x2, _carpet_y2, _tmid) {
  if (_pass != 1)
    exit;

  var _top = false;
  var _bottom = false;
  var _left = false;
  var _right = false;

  // Check top of carpet
  switch (_carpet_gid) {
    case TEMPLATE_OBJ_GID.CARPET_TL:
    case TEMPLATE_OBJ_GID.CARPET_TR:
    case TEMPLATE_OBJ_GID.CARPET_TLR:
    case TEMPLATE_OBJ_GID.CARPET_TBL:
    case TEMPLATE_OBJ_GID.CARPET_TBR:
    case TEMPLATE_OBJ_GID.CARPET_TBLR:
      var _door_inst_above = collision_rectangle(_carpet_x, _carpet_y - 24, _carpet_x2, _carpet_y, obj_door, false, true);
      if (_door_inst_above != noone) {
        if (carpet_invalid_door(_door_inst_above.Status))
          break;
      }
      var _tile_above = tilemap_get_at_pixel(_tmid, _carpet_x, _carpet_y - 4);
      if (_tile_above == global.carpet_tile_trim || _door_inst_above != noone)
        _top = true;
      break;
  }

  // Check below carpet
  switch (_carpet_gid) {
    case TEMPLATE_OBJ_GID.CARPET_BL:
    case TEMPLATE_OBJ_GID.CARPET_BR:
    case TEMPLATE_OBJ_GID.CARPET_BLR:
    case TEMPLATE_OBJ_GID.CARPET_TBL:
    case TEMPLATE_OBJ_GID.CARPET_TBR:
    case TEMPLATE_OBJ_GID.CARPET_TBLR:
      var _door_inst_below = collision_rectangle(_carpet_x, _carpet_y2, _carpet_x2, _carpet_y2 + 24, obj_door, false, true);
      if (_door_inst_below != noone) {
        if (carpet_invalid_door(_door_inst_below.Status))
          break;
      }
      var _tile_below = tilemap_get_at_pixel(_tmid, _carpet_x, _carpet_y2 + 4);
      if (_tile_below == global.carpet_tile_trim || _door_inst_below != noone)
        _bottom = true;
      break;
  }

  // Check left of carpet
  switch (_carpet_gid) {
    case TEMPLATE_OBJ_GID.CARPET_TL:
    case TEMPLATE_OBJ_GID.CARPET_BL:
    case TEMPLATE_OBJ_GID.CARPET_TLR:
    case TEMPLATE_OBJ_GID.CARPET_BLR:
    case TEMPLATE_OBJ_GID.CARPET_TBL:
    case TEMPLATE_OBJ_GID.CARPET_TBLR:
      var _door_inst_left = collision_rectangle(_carpet_x - 24, _carpet_y, _carpet_x, _carpet_y2, obj_door, false, true);
      if (_door_inst_left != noone) {
        if (carpet_invalid_door(_door_inst_left.Status))
          break;
      }
      var _tile_left = tilemap_get_at_pixel(_tmid, _carpet_x - 4, _carpet_y);
      if (_tile_left == global.carpet_tile_trim || _door_inst_left != noone)
        _left = true;
      break;
  }

  // Check right of carpet
  switch (_carpet_gid) {
    case TEMPLATE_OBJ_GID.CARPET_TR:
    case TEMPLATE_OBJ_GID.CARPET_BR:
    case TEMPLATE_OBJ_GID.CARPET_TLR:
    case TEMPLATE_OBJ_GID.CARPET_BLR:
    case TEMPLATE_OBJ_GID.CARPET_TBR:
    case TEMPLATE_OBJ_GID.CARPET_TBLR:
      var _door_inst_right = collision_rectangle(_carpet_x2, _carpet_y, _carpet_x2 + 24, _carpet_y2, obj_door, false, true);
      if (_door_inst_right != noone) {
        if (carpet_invalid_door(_door_inst_right.Status))
          break;
      }
      var _tile_right = tilemap_get_at_pixel(_tmid, _carpet_x2 + 4, _carpet_y);
      if (_tile_right == global.carpet_tile_trim || _door_inst_right != noone)
        _right = true;
      break;
  }

  if (_top || _bottom || _left || _right) {
    carpet_draw_corner(_carpet_x, _carpet_y, _tmid, _top, _bottom, _left, _right);
    global.spawned_carpets = true;
    global.spawned_carpet_style = CARPET_STYLE.PATH;
  }
}

/// @function dungeon_draw_carpets_full(_room_index)
/// @desc Draws the large rectangular carpets of a room, when it has no strips.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_draw_carpets_full(_room_index) {
  if (global.spawned_carpets || !variable_struct_exists(CURRENT_ROOM.Template, "CarpetsFull"))
    exit;

  if (CURRENT_ROOM.Section_ID != 0)
    exit;

  if (global.level.Index != DUNGEON_LEVEL.CASTLE && global.level.Index != DUNGEON_LEVEL.WATER_TEMPLE)
    exit;

  var _full_carpets = chance_roll(CHANCE_DECOR_CARPETS_FULL) || CURRENT_ROOM.GridW == 2 || CURRENT_ROOM.GridH == 2;

  var _carpet_x, _carpet_y, _carpet_tile_w, _carpet_tile_h;
  if (_full_carpets) {
    var _carpet_array = CURRENT_ROOM.Template[$ "CarpetsFull"];
    var _carpet_count = array_length(_carpet_array);
    if (_carpet_count == 0)
      exit;

    var _full_carpet_list = ds_list_create_sequence_shuffled(0, _carpet_count - 1);

    var _carpet = _carpet_array[_full_carpet_list[| 0]];

    _carpet_x = CURRENT_ROOM.x + _carpet.x;
    _carpet_y = CURRENT_ROOM.y + _carpet.y;
    _carpet_tile_w = _carpet.width / 8;
    _carpet_tile_h = _carpet.height / 8;

    var _tmid = get_floor_level_tmid("Tiles_Floor", _carpet_x, _carpet_y);

    // Expand carpet as much as possible
    var _x1 = _carpet_x;
    var _y1 = _carpet_y;
    var _x2 = _x1 + _carpet.width - 1;
    var _y2 = _y1 + _carpet.height - 1;

    while (1) {
      if (collision_rectangle(_x1, _y1, _x2, _y2, obj_wall, false, true) != noone) {
        _x1 += 16;
        break;
      } else {
        _x1 -= 8;
      }
    }
    while (1) {
      if (collision_rectangle(_x1, _y1, _x2, _y2, obj_wall, false, true) != noone) {
        _x2 -= 16;
        break;
      } else {
        _x2 += 8;
      }
    }
    while (1) {
      if (collision_rectangle(_x1, _y1, _x2, _y2, obj_wall, false, true) != noone) {
        _y1 += 16;
        break;
      } else {
        _y1 -= 8;
      }
    }
    while (1) {
      if (collision_rectangle(_x1, _y1, _x2, _y2, obj_wall, false, true) != noone) {
        _y2 -= 16;
        break;
      } else {
        _y2 += 8;
      }
    }

    _carpet_x = _x1;
    _carpet_y = _y1;
    _carpet_tile_w = (_x2 - _x1 + 1) / 8;
    _carpet_tile_h = (_y2 - _y1 + 1) / 8;

    if (_carpet_tile_w >= 10 && _carpet_tile_h >= 10) {
      carpet_draw_full(_carpet_x, _carpet_y, _carpet_tile_w, _carpet_tile_h, _tmid);
      global.spawned_carpets = true;
      global.spawned_carpet_style = CARPET_STYLE.FULL;
    }

    ds_list_destroy(_full_carpet_list);
  }
}

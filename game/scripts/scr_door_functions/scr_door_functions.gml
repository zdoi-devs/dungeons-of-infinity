/// @function door_draw_tiles(_inst)
/// @desc Draws the tiles of a door for its status, location and floor.
/// @param {Id.Instance} _inst Door to draw
function door_draw_tiles(_inst) {
  with (_inst) {
    var _tmid_decor = (floor_level == UPPER ? global.tmid_decor_upper : global.tmid_decor_lower);
    var _tmid_walls = (floor_level == UPPER ? global.tmid_walls_upper : global.tmid_walls_lower);
    var _tmid_floor = (floor_level == UPPER ? global.tmid_floor_upper : global.tmid_floor_lower);
    var _wall_level = (floor_level == UPPER ? 0 : 1);
    var _tiles_y = global.level.Rooms[room_index].forced_theme != -1 && global.level.Rooms[room_index].forced_theme <= 11 ? 4 + (global.level.Rooms[room_index].forced_theme * 6) : (global.level.Index == DUNGEON_LEVEL.AGHANIM2 ? LEVEL_TILES_Y_AGHANIM2 : LEVEL_TILES_Y);
    var _tmid_beam = (floor_level == UPPER ? global.tmid_tiles_highest : global.tmid_walls_upper);

    switch (Location) {
      case "Top":
        door_draw_top(_inst, _tmid_decor, _tmid_walls, _tmid_floor, _wall_level, _tiles_y, _tmid_beam);
        break;

      case "Bottom":
        door_draw_bottom(_inst, _tmid_decor, _tmid_walls, _tmid_floor, _wall_level, _tiles_y, _tmid_beam);
        break;

      case "Left":
        door_draw_left(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam);
        break;

      case "Right":
        door_draw_right(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam);
        break;
    }
  }
}

/// @function dungeon_init_doors()
/// @desc Links every door to the one on the other side, and sets up its passage.
function dungeon_init_doors() {
  with (obj_door) {
    var _room_grid_x = floor(x / 256);
    var _room_grid_y = floor(y / 256);

    var _door_dist = (floor_level == UPPER ? 56 : 104);
    var _dir_x = 0;
    var _dir_y = 0;

    switch (Location) {
      case "Top":
        _dir_y = -1;
        break;
      case "Bottom":
        _dir_y = 1;
        break;
      case "Left":
        _dir_x = -1;
        break;
      case "Right":
        _dir_x = 1;
        break;
    }

    linked_door = instance_place(x + (_dir_x * _door_dist), y + (_dir_y * _door_dist), obj_door);

    var _connected_room_grid_x = _room_grid_x + _dir_x;
    var _connected_room_grid_y = _room_grid_y + _dir_y;

    // Make sure the door and linked door is the same secret type
    if (secret_type != -1 && linked_door.secret_type != secret_type) {
      linked_door.Status = DOOR_STATUS.SECRET_CLOSED;
      linked_door.secret_type = secret_type;
    }

    if (global.level.Rooms[room_index].template_name == "Arcade")
      continue;

    if (_connected_room_grid_x >= 0 && _connected_room_grid_x <= 7 && _connected_room_grid_y >= 0 && _connected_room_grid_y <= 7) {
      var _connected_room_index = global.level.map_room_index[_connected_room_grid_y][_connected_room_grid_x];
      if (_connected_room_index != -1 && _connected_room_index != undefined && !entrance && Status != DOOR_STATUS.ENTRANCE && Status != DOOR_STATUS.EXIT) {
        var _connected_lighting_status = global.level.Rooms[_connected_room_index].Lighting;
        if (global.level.Rooms[room_index].Lighting == 0.0) {
          if (_connected_lighting_status == 0.0)
            lighting_frame = OPEN_DOOR_SPRITE.LIGHT_CURRENT_LIGHT_NEXT;
          else
            lighting_frame = OPEN_DOOR_SPRITE.LIGHT_CURRENT_DARK_NEXT;
        } else {
          if (_connected_lighting_status == 0.0) {
            lighting_frame = OPEN_DOOR_SPRITE.DARK_CURRENT_LIGHT_NEXT;
            var _c = 0.6;
            var _e = 0.47;
            var _s = 0.7;
            switch (Location) {
              case "Top":
                entrance_light = lighting_create_light(room_index, x + 16, y + 16, _e, [_c, _c, _c]);
                floor_light = lighting_create_light(room_index, x + 16, y + 16, _s, [_c, _c, _c]);
                break;
              case "Bottom":
                entrance_light = lighting_create_light(room_index, x + 16, y + 11, _e, [_c, _c, _c]);
                floor_light = lighting_create_light(room_index, x + 16, y + 10, _s, [_c, _c, _c]);
                break;
              case "Left":
                entrance_light = lighting_create_light(room_index, x + 16, y + 16, _e, [_c, _c, _c]);
                floor_light = lighting_create_light(room_index, x + 16, y + 16, _s, [_c, _c, _c]);
                break;
              case "Right":
                entrance_light = lighting_create_light(room_index, x + 9, y + 16, _e, [_c, _c, _c]);
                floor_light = lighting_create_light(room_index, x + 8, y + 16, _s, [_c, _c, _c]);
                break;
            }
          } else {
            lighting_frame = OPEN_DOOR_SPRITE.DARK_CURRENT_DARK_NEXT;
          }
        }
      }
    }

    door_update_lights();
  }

  with (obj_door) {
    door_draw_tiles(id);
    if (secret_type == SECRET_DOOR.ILLUSION) {
      if (global.level.Rooms[linked_door.room_index].secret == 1)
        global.level.Rooms[linked_door.room_index].secret = 2; // To notify the camera to play sound when transitioning.
      Status = DOOR_STATUS.SECRET_OPEN;
      entrance_light = lighting_destroy_light(room_index, entrance_light);
      floor_light = lighting_destroy_light(room_index, floor_light);
    }
  }
}

/// @function door_open_secret_door(_inst)
/// @desc Opens a secret door together with the door it is linked to.
/// @param {Id.Instance} _inst Secret door to open
function door_open_secret_door(_inst) {
  with (_inst) {
    Status = DOOR_STATUS.SECRET_OPEN;
    update_status = true;
    linked_door.Status = DOOR_STATUS.SECRET_OPEN;
    linked_door.secret_type = secret_type;
    linked_door.update_status = true;
  }
}

/// @function door_set_passage_area(_door_inst)
/// @desc Sets the mask and the area Link has to enter to walk through a door. Both doors of a doorway need to have
/// the same area, or Link's light jumps when he gets from one to the other.
/// @param {Id.Instance} _door_inst Door to work on
function door_set_passage_area(_door_inst) {
  with (_door_inst) {
    switch (Location) {
      case "Top":
        sprite_index = spr_door_mask_h;
        passage_area[0] = x - 4;
        passage_area[1] = y - 41 - (floor_level == LOWER ? 48 : 0);
        passage_area[2] = x + 35;
        passage_area[3] = y + 7;

        break;

      case "Bottom":
        sprite_index = spr_door_mask_h;
        passage_area[0] = x - 4;
        passage_area[1] = y + 15;
        passage_area[2] = x + 35;
        passage_area[3] = y + 63 + (floor_level == LOWER ? 48 : 0);

        break;

      case "Left":
        sprite_index = spr_door_mask_v;
        passage_area[0] = x - 40 - (floor_level == LOWER ? 48 : 0);
        passage_area[1] = y - 12;
        passage_area[2] = x + 8;
        passage_area[3] = y + 35;

        break;

      case "Right":
        sprite_index = spr_door_mask_v;
        passage_area[0] = x + 16;
        passage_area[1] = y - 12;
        passage_area[2] = x + 64 + (floor_level == LOWER ? 48 : 0);
        passage_area[3] = y + 35;

        break;
    }
  }
}

/// @function door_get_connected_pos(_ar_grid_x, _ar_grid_y, _ar_size, _cr_grid_x, _cr_grid_y, _cr_size, _ar_door_pos)
/// @desc Works out which door position a door leads to in the room next to it.
/// @param {Real} _ar_grid_x Grid x of the active room
/// @param {Real} _ar_grid_y Grid y of the active room
/// @param {Enum.ROOM_SIZE} _ar_size Size of the active room
/// @param {Real} _cr_grid_x Grid x of the connected room
/// @param {Real} _cr_grid_y Grid y of the connected room
/// @param {Enum.ROOM_SIZE} _cr_size Size of the connected room
/// @param {Real} _ar_door_pos Door position in the active room
/// @return {Real} Door position in the connected room, from 1 to 24
function door_get_connected_pos(_ar_grid_x, _ar_grid_y, _ar_size, _cr_grid_x, _cr_grid_y, _cr_size, _ar_door_pos) {
  var _a = (_ar_door_pos > 12 ? 12 : 0); // A stands for 'Add 12'

  switch (_ar_size) {
    case ROOM_SIZE._1X1:
      return door_connected_pos_from_1x1(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x);

    case ROOM_SIZE._1X2:
      return door_connected_pos_from_1x2(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x);

    case ROOM_SIZE._2X1:
      return door_connected_pos_from_2x1(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x);

    case ROOM_SIZE._2X2:
      return door_connected_pos_from_2x2(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x);
  }
}

/// @function door_connected_pos_from_1x1(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x)
/// @desc Works out the connected door position when the active room is a 1x1 room.
/// @param {Real} _a 12 when the active room's door is on the lower floor (positions 13 to 24), otherwise 0
/// @param {Real} _ar_door_pos Door position in the active room
/// @param {Enum.ROOM_SIZE} _cr_size Size of the connected room
/// @param {Real} _ar_grid_y Grid y of the active room
/// @param {Real} _cr_grid_y Grid y of the connected room
/// @param {Real} _ar_grid_x Grid x of the active room
/// @param {Real} _cr_grid_x Grid x of the connected room
/// @return {Real} Door position in the connected room, or -1
function door_connected_pos_from_1x1(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x) {
  switch (_cr_size) {
    case ROOM_SIZE._1X1:
      switch (_ar_door_pos) {
        case 1:
        case 13:
          return 5 + _a;
        case 2:
        case 14:
          return 10 + _a;
        case 3:
        case 15:
          return 9 + _a;
        case 4:
        case 16:
          return 8 + _a;
        case 5:
        case 17:
          return 1 + _a;
        case 6:
        case 18:
          return 12 + _a;
        case 7:
        case 19:
          return 11 + _a;
        case 8:
        case 20:
          return 4 + _a;
        case 9:
        case 21:
          return 3 + _a;
        case 10:
        case 22:
          return 2 + _a;
        case 11:
        case 23:
          return 7 + _a;
        case 12:
        case 24:
          return 6 + _a;
        default:
          return -1;
      }

    case ROOM_SIZE._1X2:
      switch (_ar_door_pos) {
        case 1:
        case 13:
          return 5 + _a;
        case 3:
        case 15:
          if (_ar_grid_y == _cr_grid_y)
            return 10 + _a;
          else
            return 8 + _a;
        case 5:
        case 17:
          return 1 + _a;
        case 6:
        case 18:
          return 12 + _a;
        case 7:
        case 19:
          return 11 + _a;
        case 9:
        case 21:
          if (_ar_grid_y == _cr_grid_y)
            return 2 + _a;
          else
            return 4 + _a;
        case 11:
        case 23:
          return 7 + _a;
        case 12:
        case 24:
          return 6 + _a;
        default:
          return -1;
      }

    case ROOM_SIZE._2X1:
      switch (_ar_door_pos) {
        case 2:
        case 14:
          return 10 + _a;
        case 3:
        case 15:
          return 9 + _a;
        case 4:
        case 16:
          return 8 + _a;
        case 6:
        case 18:
          if (_ar_grid_x == _cr_grid_x)
            return 11 + _a;
          else
            return 1 + _a;
        case 8:
        case 20:
          return 4 + _a;
        case 9:
        case 21:
          return 3 + _a;
        case 10:
        case 22:
          return 2 + _a;
        case 12:
        case 24:
          if (_ar_grid_x == _cr_grid_x)
            return 7 + _a;
          else
            return 5 + _a;
        default:
          return -1;
      }

    case ROOM_SIZE._2X2:
      switch (_ar_door_pos) {
        case 3:
        case 15:
          if (_ar_grid_y == _cr_grid_y)
            return 10 + _a;
          else
            return 8 + _a;
        case 6:
        case 18:
          if (_ar_grid_x == _cr_grid_x)
            return 11 + _a;
          else
            return 1 + _a;
        case 9:
        case 21:
          if (_ar_grid_y == _cr_grid_y)
            return 2 + _a;
          else
            return 4 + _a;
        case 12:
        case 24:
          if (_ar_grid_x == _cr_grid_x)
            return 7 + _a;
          else
            return 5 + _a;
        default:
          return -1;
      }
  }
}

/// @function door_connected_pos_from_1x2(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x)
/// @desc Works out the connected door position when the active room is a 1x2 room.
/// @param {Real} _a 12 when the active room's door is on the lower floor (positions 13 to 24), otherwise 0
/// @param {Real} _ar_door_pos Door position in the active room
/// @param {Enum.ROOM_SIZE} _cr_size Size of the connected room
/// @param {Real} _ar_grid_y Grid y of the active room
/// @param {Real} _cr_grid_y Grid y of the connected room
/// @param {Real} _ar_grid_x Grid x of the active room
/// @param {Real} _cr_grid_x Grid x of the connected room
/// @return {Real} Door position in the connected room, or -1
function door_connected_pos_from_1x2(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x) {
  switch (_cr_size) {
    case ROOM_SIZE._1X1:
      switch (_ar_door_pos) {
        case 1:
        case 13:
          return 5 + _a;
        case 2:
        case 14:
          return 9 + _a;
        case 4:
        case 16:
          return 9 + _a;
        case 5:
        case 17:
          return 1 + _a;
        case 6:
        case 18:
          return 12 + _a;
        case 7:
        case 19:
          return 11 + _a;
        case 8:
        case 20:
          return 3 + _a;
        case 10:
        case 22:
          return 3 + _a;
        case 11:
        case 23:
          return 7 + _a;
        case 12:
        case 24:
          return 6 + _a;
        default:
          return -1;
      }

    case ROOM_SIZE._1X2:
      return door_connected_pos_1x2_to_1x2(_a, _ar_door_pos, _ar_grid_y, _cr_grid_y);

    case ROOM_SIZE._2X1:
      switch (_ar_door_pos) {
        case 2:
        case 14:
          return 9 + _a;
        case 4:
        case 16:
          return 9 + _a;
        case 6:
        case 18:
          if (_ar_grid_x == _cr_grid_x)
            return 11 + _a;
          else
            return 1 + _a;
        case 8:
        case 20:
          return 3 + _a;
        case 10:
        case 22:
          return 3 + _a;
        case 12:
        case 24:
          if (_ar_grid_x == _cr_grid_x)
            return 7 + _a;
          else
            return 5 + _a;
        default:
          return -1;
      }

    case ROOM_SIZE._2X2:
      return door_connected_pos_1x2_to_2x2(_a, _ar_door_pos, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x);
  }
}

/// @function door_connected_pos_1x2_to_1x2(_a, _ar_door_pos, _ar_grid_y, _cr_grid_y)
/// @desc Works out the connected door position between two 1x2 rooms.
/// @param {Real} _a 12 when the active room's door is on the lower floor (positions 13 to 24), otherwise 0
/// @param {Real} _ar_door_pos Door position in the active room
/// @param {Real} _ar_grid_y Grid y of the active room
/// @param {Real} _cr_grid_y Grid y of the connected room
/// @return {Real} Door position in the connected room, or -1
function door_connected_pos_1x2_to_1x2(_a, _ar_door_pos, _ar_grid_y, _cr_grid_y) {
  switch (_ar_door_pos) {
    case 1:
    case 13:
      return 5 + _a;
    case 2:
    case 14:
      if (_ar_grid_y == _cr_grid_y)
        return 10 + _a;
      else
        return 8 + _a;
    case 3:
    case 15:
      if (_ar_grid_y == _cr_grid_y)
        return 9 + _a;
      else
        return -1;
    case 4:
    case 16:
      if (_ar_grid_y == _cr_grid_y)
        return 8 + _a;
      else
        return 10 + _a;
    case 5:
    case 17:
      return 1 + _a;
    case 6:
    case 18:
      return 12 + _a;
    case 7:
    case 19:
      return 11 + _a;
    case 8:
    case 20:
      if (_ar_grid_y == _cr_grid_y)
        return 4 + _a;
      else
        return 2 + _a;
    case 9:
    case 21:
      if (_ar_grid_y == _cr_grid_y)
        return 3 + _a;
      else
        return -1;
    case 10:
    case 22:
      if (_ar_grid_y == _cr_grid_y)
        return 2 + _a;
      else
        return 4 + _a;
    case 11:
    case 23:
      return 7 + _a;
    case 12:
    case 24:
      return 6 + _a;
    default:
      return -1;
  }
}

/// @function door_connected_pos_1x2_to_2x2(_a, _ar_door_pos, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x)
/// @desc Works out the connected door position from a 1x2 room to a 2x2 room.
/// @param {Real} _a 12 when the active room's door is on the lower floor (positions 13 to 24), otherwise 0
/// @param {Real} _ar_door_pos Door position in the active room
/// @param {Real} _ar_grid_y Grid y of the active room
/// @param {Real} _cr_grid_y Grid y of the connected room
/// @param {Real} _ar_grid_x Grid x of the active room
/// @param {Real} _cr_grid_x Grid x of the connected room
/// @return {Real} Door position in the connected room, or -1
function door_connected_pos_1x2_to_2x2(_a, _ar_door_pos, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x) {
  switch (_ar_door_pos) {
    case 2:
    case 14:
      if (_ar_grid_y == _cr_grid_y)
        return 10 + _a;
      else
        return 8 + _a;
    case 3:
    case 15:
      if (_ar_grid_y == _cr_grid_y)
        return 9 + _a;
      else
        return -1;
    case 4:
    case 16:
      if (_ar_grid_y == _cr_grid_y)
        return 8 + _a;
      else
        return 10 + _a;
    case 6:
    case 18:
      if (_ar_grid_x == _cr_grid_x)
        return 11 + _a;
      else
        return 1 + _a;
    case 8:
    case 20:
      if (_ar_grid_y == _cr_grid_y)
        return 4 + _a;
      else
        return 2 + _a;
    case 9:
    case 21:
      if (_ar_grid_y == _cr_grid_y)
        return 3 + _a;
      else
        return -1;
    case 10:
    case 22:
      if (_ar_grid_y == _cr_grid_y)
        return 2 + _a;
      else
        return 4 + _a;
    case 12:
    case 24:
      if (_ar_grid_x == _cr_grid_x)
        return 7 + _a;
      else
        return 5 + _a;
    default:
      return -1;
  }
}

/// @function door_connected_pos_from_2x1(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x)
/// @desc Works out the connected door position when the active room is a 2x1 room.
/// @param {Real} _a 12 when the active room's door is on the lower floor (positions 13 to 24), otherwise 0
/// @param {Real} _ar_door_pos Door position in the active room
/// @param {Enum.ROOM_SIZE} _cr_size Size of the connected room
/// @param {Real} _ar_grid_y Grid y of the active room
/// @param {Real} _cr_grid_y Grid y of the connected room
/// @param {Real} _ar_grid_x Grid x of the active room
/// @param {Real} _cr_grid_x Grid x of the connected room
/// @return {Real} Door position in the connected room, or -1
function door_connected_pos_from_2x1(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x) {
  switch (_cr_size) {
    case ROOM_SIZE._1X1:
      switch (_ar_door_pos) {
        case 1:
        case 13:
          return 6 + _a;
        case 2:
        case 14:
          return 10 + _a;
        case 3:
        case 15:
          return 9 + _a;
        case 4:
        case 16:
          return 8 + _a;
        case 5:
        case 17:
          return 12 + _a;
        case 7:
        case 19:
          return 12 + _a;
        case 8:
        case 20:
          return 4 + _a;
        case 9:
        case 21:
          return 3 + _a;
        case 10:
        case 22:
          return 2 + _a;
        case 11:
        case 23:
          return 6 + _a;
        default:
          return -1;
      }

    case ROOM_SIZE._1X2:
      switch (_ar_door_pos) {
        case 1:
        case 13:
          return 6 + _a;
        case 3:
        case 15:
          if (_ar_grid_y == _cr_grid_y)
            return 10 + _a;
          else
            return 8 + _a;
        case 5:
        case 17:
          return 12 + _a;
        case 7:
        case 19:
          return 12 + _a;
        case 9:
        case 21:
          if (_ar_grid_y == _cr_grid_y)
            return 2 + _a;
          else
            return 4 + _a;
        case 11:
        case 23:
          return 6 + _a;
        default:
          return -1;
      }

    case ROOM_SIZE._2X1:
      return door_connected_pos_2x1_to_2x1(_a, _ar_door_pos, _ar_grid_x, _cr_grid_x);

    case ROOM_SIZE._2X2:
      return door_connected_pos_2x1_to_2x2(_a, _ar_door_pos, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x);
  }
}

/// @function door_connected_pos_2x1_to_2x1(_a, _ar_door_pos, _ar_grid_x, _cr_grid_x)
/// @desc Works out the connected door position between two 2x1 rooms.
/// @param {Real} _a 12 when the active room's door is on the lower floor (positions 13 to 24), otherwise 0
/// @param {Real} _ar_door_pos Door position in the active room
/// @param {Real} _ar_grid_x Grid x of the active room
/// @param {Real} _cr_grid_x Grid x of the connected room
/// @return {Real} Door position in the connected room, or -1
function door_connected_pos_2x1_to_2x1(_a, _ar_door_pos, _ar_grid_x, _cr_grid_x) {
  switch (_ar_door_pos) {
    case 1:
    case 13:
      if (_ar_grid_x == _cr_grid_x)
        return 5 + _a;
      else
        return 7 + _a;
    case 2:
    case 14:
      return 10 + _a;
    case 3:
    case 15:
      return 9 + _a;
    case 4:
    case 16:
      return 8 + _a;
    case 5:
    case 17:
      if (_ar_grid_x == _cr_grid_x)
        return 1 + _a;
      else
        return 11 + _a;
    case 6:
    case 18:
      return 12 + _a;
    case 7:
    case 19:
      if (_ar_grid_x == _cr_grid_x)
        return 11 + _a;
      else
        return 1 + _a;
    case 8:
    case 20:
      return 4 + _a;
    case 9:
    case 21:
      return 3 + _a;
    case 10:
    case 22:
      return 2 + _a;
    case 11:
    case 23:
      if (_ar_grid_x == _cr_grid_x)
        return 7 + _a;
      else
        return 5 + _a;
    case 12:
    case 24:
      return 6 + _a;
    default:
      return -1;
  }
}

/// @function door_connected_pos_2x1_to_2x2(_a, _ar_door_pos, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x)
/// @desc Works out the connected door position from a 2x1 room to a 2x2 room.
/// @param {Real} _a 12 when the active room's door is on the lower floor (positions 13 to 24), otherwise 0
/// @param {Real} _ar_door_pos Door position in the active room
/// @param {Real} _ar_grid_y Grid y of the active room
/// @param {Real} _cr_grid_y Grid y of the connected room
/// @param {Real} _ar_grid_x Grid x of the active room
/// @param {Real} _cr_grid_x Grid x of the connected room
/// @return {Real} Door position in the connected room, or -1
function door_connected_pos_2x1_to_2x2(_a, _ar_door_pos, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x) {
  switch (_ar_door_pos) {
    case 1:
    case 13:
      if (_ar_grid_x == _cr_grid_x)
        return 5 + _a;
      else
        return 7 + _a;
    case 3:
    case 15:
      if (_ar_grid_y == _cr_grid_y)
        return 10 + _a;
      else
        return 8 + _a;
    case 5:
    case 17:
      if (_ar_grid_x == _cr_grid_x)
        return 1 + _a;
      else
        return 11 + _a;
    case 6:
    case 18:
      if (_ar_grid_x == _cr_grid_x)
        return 12 + _a;
      else
        return -1;
    case 7:
    case 19:
      if (_ar_grid_x == _cr_grid_x)
        return 11 + _a;
      else
        return 1 + _a;
    case 9:
    case 21:
      if (_ar_grid_y == _cr_grid_y)
        return 2 + _a;
      else
        return 4 + _a;
    case 11:
    case 23:
      if (_ar_grid_x == _cr_grid_x)
        return 7 + _a;
      else
        return 5 + _a;
    case 12:
    case 24:
      if (_ar_grid_x == _cr_grid_x)
        return 6 + _a;
      else
        return -1;
    default:
      return -1;
  }
}

/// @function door_connected_pos_from_2x2(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x)
/// @desc Works out the connected door position when the active room is a 2x2 room.
/// @param {Real} _a 12 when the active room's door is on the lower floor (positions 13 to 24), otherwise 0
/// @param {Real} _ar_door_pos Door position in the active room
/// @param {Enum.ROOM_SIZE} _cr_size Size of the connected room
/// @param {Real} _ar_grid_y Grid y of the active room
/// @param {Real} _cr_grid_y Grid y of the connected room
/// @param {Real} _ar_grid_x Grid x of the active room
/// @param {Real} _cr_grid_x Grid x of the connected room
/// @return {Real} Door position in the connected room, or -1
function door_connected_pos_from_2x2(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x) {
  switch (_cr_size) {
    case ROOM_SIZE._1X1:
      switch (_ar_door_pos) {
        case 1:
        case 13:
          return 6 + _a;
        case 2:
        case 14:
          return 9 + _a;
        case 4:
        case 16:
          return 9 + _a;
        case 5:
        case 17:
          return 12 + _a;
        case 7:
        case 19:
          return 12 + _a;
        case 8:
        case 20:
          return 3 + _a;
        case 10:
        case 22:
          return 3 + _a;
        case 11:
        case 23:
          return 6 + _a;
        default:
          return -1;
      }

    case ROOM_SIZE._1X2:
      return door_connected_pos_2x2_to_1x2(_a, _ar_door_pos, _ar_grid_y, _cr_grid_y);

    case ROOM_SIZE._2X1:
      return door_connected_pos_2x2_to_2x1(_a, _ar_door_pos, _ar_grid_x, _cr_grid_x);

    case ROOM_SIZE._2X2:
      return door_connected_pos_2x2_to_2x2(_a, _ar_door_pos, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x);
  }
}

/// @function door_connected_pos_2x2_to_1x2(_a, _ar_door_pos, _ar_grid_y, _cr_grid_y)
/// @desc Works out the connected door position from a 2x2 room to a 1x2 room.
/// @param {Real} _a 12 when the active room's door is on the lower floor (positions 13 to 24), otherwise 0
/// @param {Real} _ar_door_pos Door position in the active room
/// @param {Real} _ar_grid_y Grid y of the active room
/// @param {Real} _cr_grid_y Grid y of the connected room
/// @return {Real} Door position in the connected room, or -1
function door_connected_pos_2x2_to_1x2(_a, _ar_door_pos, _ar_grid_y, _cr_grid_y) {
  switch (_ar_door_pos) {
    case 1:
    case 13:
      return 6 + _a;
    case 2:
    case 14:
      if (_ar_grid_y == _cr_grid_y)
        return 10 + _a;
      else
        return 8 + _a;
    case 3:
    case 15:
      if (_ar_grid_y == _cr_grid_y)
        return 9 + _a;
      else
        return -1;
    case 4:
    case 16:
      if (_ar_grid_y == _cr_grid_y)
        return 8 + _a;
      else
        return 10 + _a;
    case 5:
    case 17:
      return 12 + _a;
    case 7:
    case 19:
      return 12 + _a;
    case 8:
    case 20:
      if (_ar_grid_y == _cr_grid_y)
        return 4 + _a;
      else
        return 2 + _a;
    case 9:
    case 21:
      if (_ar_grid_y == _cr_grid_y)
        return 3 + _a;
      else
        return -1;
    case 10:
    case 22:
      if (_ar_grid_y == _cr_grid_y)
        return 2 + _a;
      else
        return 4 + _a;
    case 11:
    case 23:
      return 6 + _a;
    default:
      return -1;
  }
}

/// @function door_connected_pos_2x2_to_2x1(_a, _ar_door_pos, _ar_grid_x, _cr_grid_x)
/// @desc Works out the connected door position from a 2x2 room to a 2x1 room.
/// @param {Real} _a 12 when the active room's door is on the lower floor (positions 13 to 24), otherwise 0
/// @param {Real} _ar_door_pos Door position in the active room
/// @param {Real} _ar_grid_x Grid x of the active room
/// @param {Real} _cr_grid_x Grid x of the connected room
/// @return {Real} Door position in the connected room, or -1
function door_connected_pos_2x2_to_2x1(_a, _ar_door_pos, _ar_grid_x, _cr_grid_x) {
  switch (_ar_door_pos) {
    case 1:
    case 13:
      if (_ar_grid_x == _cr_grid_x)
        return 5 + _a;
      else
        return 7 + _a;
    case 2:
    case 14:
      return 9 + _a;
    case 4:
    case 16:
      return 9 + _a;
    case 5:
    case 17:
      if (_ar_grid_x == _cr_grid_x)
        return 1 + _a;
      else
        return 11 + _a;
    case 6:
    case 18:
      if (_ar_grid_x == _cr_grid_x)
        return 12 + _a;
      else
        return -1;
    case 7:
    case 19:
      if (_ar_grid_x == _cr_grid_x)
        return 11 + _a;
      else
        return 1 + _a;
    case 8:
    case 20:
      return 3 + _a;
    case 10:
    case 22:
      return 3 + _a;
    case 11:
    case 23:
      if (_ar_grid_x == _cr_grid_x)
        return 7 + _a;
      else
        return 5 + _a;
    case 12:
    case 24:
      if (_ar_grid_x == _cr_grid_x)
        return 6 + _a;
      else
        return -1;
    default:
      return -1;
  }
}

/// @function door_connected_pos_2x2_to_2x2(_a, _ar_door_pos, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x)
/// @desc Works out the connected door position between two 2x2 rooms.
/// @param {Real} _a 12 when the active room's door is on the lower floor (positions 13 to 24), otherwise 0
/// @param {Real} _ar_door_pos Door position in the active room
/// @param {Real} _ar_grid_y Grid y of the active room
/// @param {Real} _cr_grid_y Grid y of the connected room
/// @param {Real} _ar_grid_x Grid x of the active room
/// @param {Real} _cr_grid_x Grid x of the connected room
/// @return {Real} Door position in the connected room, or -1
function door_connected_pos_2x2_to_2x2(_a, _ar_door_pos, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x) {
  switch (_ar_door_pos) {
    case 1:
    case 13:
      if (_ar_grid_x == _cr_grid_x)
        return 5 + _a;
      else
        return 7 + _a;
    case 2:
    case 14:
      if (_ar_grid_y == _cr_grid_y)
        return 10 + _a;
      else
        return 8 + _a;
    case 3:
    case 15:
      if (_ar_grid_y == _cr_grid_y)
        return 9 + _a;
      else
        return -1;
    case 4:
    case 16:
      if (_ar_grid_y == _cr_grid_y)
        return 8 + _a;
      else
        return 10 + _a;
    case 5:
    case 17:
      if (_ar_grid_x == _cr_grid_x)
        return 1 + _a;
      else
        return 11 + _a;
    case 6:
    case 18:
      if (_ar_grid_x == _cr_grid_x)
        return 12 + _a;
      else
        return -1;
    case 7:
    case 19:
      if (_ar_grid_x == _cr_grid_x)
        return 11 + _a;
      else
        return 1 + _a;
    case 8:
    case 20:
      if (_ar_grid_y == _cr_grid_y)
        return 4 + _a;
      else
        return 2 + _a;
    case 9:
    case 21:
      if (_ar_grid_y == _cr_grid_y)
        return 3 + _a;
      else
        return -1;
    case 10:
    case 22:
      if (_ar_grid_y == _cr_grid_y)
        return 2 + _a;
      else
        return 4 + _a;
    case 11:
    case 23:
      if (_ar_grid_x == _cr_grid_x)
        return 7 + _a;
      else
        return 5 + _a;
    case 12:
    case 24:
      if (_ar_grid_x == _cr_grid_x)
        return 6 + _a;
      else
        return -1;
    default:
      return -1;
  }
}

/// @function door_location_to_dir(_location)
/// @desc Converts the wall a door is on into the direction that leads through it.
/// @param {String} _location Wall the door is on ("Top", "Bottom", "Left" or "Right")
/// @return {Real} Direction macro, or -1 if unknown
function door_location_to_dir(_location) {
  switch (_location) {
    case "Top":
      return DIR_UP;
    case "Bottom":
      return DIR_DOWN;
    case "Left":
      return DIR_LEFT;
    case "Right":
      return DIR_RIGHT;
  }

  return -1;
}

/// @function door_location_to_opposite_dir(_location)
/// @desc Converts the wall a door is on into the direction that leads away from it.
/// @param {String} _location Wall the door is on ("Top", "Bottom", "Left" or "Right")
/// @return {Real} Direction macro, or -1 if unknown
function door_location_to_opposite_dir(_location) {
  switch (_location) {
    case "Top":
      return DIR_DOWN;
    case "Bottom":
      return DIR_UP;
    case "Left":
      return DIR_RIGHT;
    case "Right":
      return DIR_LEFT;
  }

  return -1;
}

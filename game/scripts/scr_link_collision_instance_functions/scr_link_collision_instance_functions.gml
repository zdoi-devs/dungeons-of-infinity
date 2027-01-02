// Feather disable GM2064

/// @function link_check_facing()
/// @desc Turns Link towards the direction he is moving in.
/// @self Id.Instance
function link_check_facing() {
  if (move_assist_dir != DIR_NONE || bounce_back || action[ACTION_KEY.STRAFE])
    exit;

  if (vx == 0) {
    if (vy < 0) {
      facing = DIR_UP;
      exit;
    }
    if (vy > 0) {
      facing = DIR_DOWN;
      exit;
    }
  }
  if (vy == 0) {
    if (vx < 0) {
      facing = DIR_LEFT;
      exit;
    }
    if (vx > 0) {
      facing = DIR_RIGHT;
      exit;
    }
  }
  if (facing == DIR_LEFT && vx > 0) {
    if (vy > 0) {
      facing = choose(DIR_RIGHT, DIR_DOWN);
      exit;
    }
    if (vy < 0) {
      facing = choose(DIR_RIGHT, DIR_UP);
      exit;
    }
  }
  if (facing == DIR_RIGHT && vx < 0) {
    if (vy > 0) {
      facing = choose(DIR_LEFT, DIR_DOWN);
      exit;
    }
    if (vy < 0) {
      facing = choose(DIR_LEFT, DIR_UP);
      exit;
    }
  }
  if (facing == DIR_UP && vy > 0) {
    if (vx > 0) {
      facing = choose(DIR_LEFT, DIR_DOWN);
      exit;
    }
    if (vx < 0) {
      facing = choose(DIR_RIGHT, DIR_DOWN);
      exit;
    }
  }
  if (facing == DIR_DOWN && vy < 0) {
    if (vx > 0) {
      facing = choose(DIR_LEFT, DIR_UP);
      exit;
    }
    if (vx < 0) {
      facing = choose(DIR_RIGHT, DIR_UP);
      exit;
    }
  }
}

/// @function link_check_move_assist()
/// @desc Nudges Link around corners when he walks against the edge of a wall or door.
/// @self Id.Instance
function link_check_move_assist() {
  move_assist_dir = DIR_NONE;
  var _wall_inst, _walls;
  if (move_assist) {
    move_assist = false;
    var _wall_list = ds_list_create();

    // Check move assist with wall objects

    if (!key_left && !key_right) {
      key_state[0] = key_up;
      key_state[1] = key_down;
      position1[0] = bbox_top - 1;
      position1[1] = bbox_bottom + 1;
      for (var i = 0; i <= 1; i++) {
        if (key_state[i] && vy == 0) {
          // Make sure to check collisions on all posible walls at point, and only pass the ones that are on the correct floor level
          //===============Put this in seperate function, it is repeated 4 times==============================
          _wall_inst = noone;
          _walls = instance_position_list(x, position1[i], obj_wall, _wall_list, false);
          for (var _wall_index = 0; _wall_index < _walls; _wall_index++) {
            if (_wall_list[| _wall_index].floor_level == floor_level || _wall_list[| _wall_index].floor_level == UPPER_LOWER) {
              _wall_inst = _wall_list[| _wall_index];
              break;
            }
          }
          //==================================================================================================

          var _wall_collide = false;
          if (_wall_inst != noone && (_wall_inst.block_link || (_wall_inst.block_link_carry && item_holding != noone)))
            _wall_collide = true;
          if (!_wall_collide) {
            position2[0] = bbox_left;
            position2[1] = bbox_right;
            for (var j = 0; j <= 1; j++) {
              ds_list_clear(_wall_list);
              _wall_inst = noone;
              _walls = instance_position_list(position2[j], position1[i], obj_wall, _wall_list, false);
              for (var _wall_index = 0; _wall_index < _walls; _wall_index++) {
                if (_wall_list[| _wall_index].floor_level == floor_level || _wall_list[| _wall_index].floor_level == UPPER_LOWER) {
                  _wall_inst = _wall_list[| _wall_index];
                  break;
                }
              }

              _wall_collide = false;
              if (_wall_inst != noone && _wall_inst.block_link)
                _wall_collide = true;
              if (_wall_collide) {
                move_assist_dir = (j == 0 ? DIR_RIGHT : DIR_LEFT);
                break;
              }
            }
            if (move_assist_dir != DIR_NONE)
              break;
          }
        }
      }
    }

    if (move_assist_dir != DIR_NONE) {
      ds_list_destroy(_wall_list);
      exit;
    }

    if (!key_down && !key_up) {
      key_state[0] = key_left;
      key_state[1] = key_right;
      position1[0] = bbox_left - 1;
      position1[1] = bbox_right + 1;
      for (var i = 0; i <= 1; i++) {
        if (key_state[i] && vx == 0) {
          ds_list_clear(_wall_list);
          _wall_inst = noone;
          _walls = instance_position_list(position1[i], y - 6, obj_wall, _wall_list, false);
          for (var _wall_index = 0; _wall_index < _walls; _wall_index++) {
            if (_wall_list[| _wall_index].floor_level == floor_level || _wall_list[| _wall_index].floor_level == UPPER_LOWER) {
              _wall_inst = _wall_list[| _wall_index];
              break;
            }
          }

          var _wall_collide = false;
          if (_wall_inst != noone && (_wall_inst.block_link || (_wall_inst.block_link_carry && item_holding != noone)))
            _wall_collide = true;
          if (!_wall_collide) {
            position2[0] = bbox_bottom;
            position2[1] = bbox_top;
            for (var j = 0; j <= 1; j++) {
              ds_list_clear(_wall_list);
              _wall_inst = noone;
              _walls = instance_position_list(position1[i], position2[j], obj_wall, _wall_list, false);
              for (var _wall_index = 0; _wall_index < _walls; _wall_index++) {
                if (_wall_list[| _wall_index].floor_level == floor_level || _wall_list[| _wall_index].floor_level == UPPER_LOWER) {
                  _wall_inst = _wall_list[| _wall_index];
                  break;
                }
              }

              _wall_collide = false;
              if (_wall_inst != noone && _wall_inst.block_link)
                _wall_collide = true;
              if (_wall_collide) {
                move_assist_dir = (j == 0 ? DIR_UP : DIR_DOWN);
                break;
              }
            }
            if (move_assist_dir == DIR_UP || move_assist_dir == DIR_DOWN)
              break;
          }
        }
      }
    }

    ds_list_destroy(_wall_list);
  }
}

/// @function link_check_room_transition()
/// @desc Starts moving to the next room when Link reaches the end of a door passage.
/// @self Id.Instance
function link_check_room_transition() {
  if (DEBUG) {
    if (global.clip)
      exit;
  }

  // Check for Room edges while going thru doors
  // floor_level adjustments are because lower level doors are at different positions than upper floor doors

  if (obj_camera.room_transition == DIR_NONE) {
    var _door_inst = instance_place(x, y, obj_door);

    // A dash can take Link out of the doorway before he gets to the edge, so check where he came from as well
    if (_door_inst == noone && state == LINK_STATE.DASH)
      _door_inst = instance_place(x - vx, y - vy, obj_door);

    if (_door_inst != noone) {
      if (house_inside) {
        if (vy > 0 && y > global.current_room.y + global.current_room.height - 30 + (floor_level * 24)) {
          sword_reset_charge();

          link_set_auto_move(0, 1, 0.4);
          var _next_room_song_index = global.level.Rooms[house_old_room_index].room_song_index;
          music_change_song(_next_room_song_index, SONG_FADE_LEN_HOUSE);

          house_leaving = true;
          obj_render.fade_out();
        }
      } else {
        auto_move_speed = (floor_level == UPPER ? 0.5 : 1.25);
        if (vx < 0 && x < global.current_room.x + 40 - (floor_level * 24)) {
          obj_camera.cam_init_transition_room(DIR_LEFT);
        } else if (vx > 0 && x > global.current_room.x + global.current_room.width - 40 + (floor_level * 24)) {
          obj_camera.cam_init_transition_room(DIR_RIGHT);
        } else if (vy < 0 && y < global.current_room.y + 52 - (floor_level * 24)) {
          auto_move_speed = (floor_level == UPPER ? 0.55 : 1.32);
          obj_camera.cam_init_transition_room(DIR_UP);
        } else if (vy > 0 && y > global.current_room.y + global.current_room.height - 30 + (floor_level * 24)) {
          obj_camera.cam_init_transition_room(DIR_DOWN);
        }
      }
    } else {
      // if no door is detected it means we're walking off the edge of an open CURRENT_ROOM with no wall (village)

      if (vx < 0 && x < global.current_room.x + 16) {
        auto_move_speed = 0.8;
        obj_camera.cam_init_transition_room(DIR_LEFT, true);
      } else if (vx > 0 && x > global.current_room.x + global.current_room.width - 16) {
        auto_move_speed = 0.8;
        obj_camera.cam_init_transition_room(DIR_RIGHT, true);
      } else if (vy < 0 && y < global.current_room.y + 28) {
        auto_move_speed = 1.4;
        obj_camera.cam_init_transition_room(DIR_UP, true);
      } else if (vy > 0 && y > global.current_room.y + global.current_room.height - 28) {
        auto_move_speed = 1.4;
        obj_camera.cam_init_transition_room(DIR_DOWN, true);
      }
    }
  }

  if (obj_camera.room_transition != DIR_NONE) {
    if (last_door_id == noone)
      exit;

    if (last_door_id.linked_door == noone) {
      exit;
    }

    if (!obj_camera.open_transition) {
      if (last_door_id.linked_door.Status == DOOR_STATUS.CLOSED) {
        going_thru_closed_door = true;
        going_thru_closed_door_id = last_door_id.linked_door;
        last_door_id.linked_door.Status = DOOR_STATUS.OPEN;
        last_door_id.linked_door.update_status = true;
        last_door_id.linked_door.wall_inst.block_link = true;
        last_door_id.linked_door.wall_inst.block_projectiles = true;
      }
      // Open any curtain if going through one
      if (last_door_id.linked_door.curtain_inst != noone) {
        last_door_id.linked_door.curtain_inst.revealed = true;
      }
    }
  }
}

/// @function link_check_doors()
/// @desc Checks the door Link walks into: unlocks it, enters it or blocks him.
/// @self Id.Instance
/// @return {Real} 1 if a door stopped Link
function link_check_doors() {
  var _door_inst = instance_place(x + vx, y + vy, obj_door);

  if (!obj_camera.room_transition)
    in_door_passage = 0;

  if (_door_inst != noone) {
    last_door_id = _door_inst;

    link_try_unlock_door(_door_inst);

    if (_door_inst.Status == DOOR_STATUS.EXIT) {
      if (_door_inst.Location == "Top" && y < _door_inst.y + 24) {
        descending_location = DIR_TOP;
        link_update_state(LINK_STATE.DESCENDING);
        return 1;
      } else if (_door_inst.Location == "Bottom" && y > _door_inst.y + 4) {
        descending_location = DIR_BOTTOM;
        link_update_state(LINK_STATE.DESCENDING);
        return 1;
      }
    }

    door_passage = _door_inst.passage_area;
    in_door_passage = rectangle_in_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, door_passage[0], door_passage[1], door_passage[2], door_passage[3]);

    switch (_door_inst.Location) {
      case "Top":
      case "Bottom":
        passage_orientation = TOP_BOTTOM;
        break;
      case "Left":
      case "Right":
        passage_orientation = LEFT_RIGHT;
        break;
    }
  }

  // Check for House doors
  var _house_door_inst = instance_place(x, y + 6, obj_house_door);
  if (_house_door_inst != noone) {
    if (state != LINK_STATE.AUTO_MOVE && vy < 0 && !in_door_block_item && (item_holding == noone || !instance_exists(item_holding))) {
      house_door_inst = _house_door_inst; // Keep the inst for later

      door_passage = house_door_inst.passage_area;
      in_door_passage = rectangle_in_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, door_passage[0], door_passage[1], door_passage[2], door_passage[3]);

      if (house_door_inst.image_index != 2) {
        house_door_inst.image_index = 2;
        sound_play(SND_DOOR_OPEN);
      }

      sword_reset_charge();

      link_set_auto_move(0, -1, 0.4);

      house_room_index = house_door_inst.house_room_index;
      house_old_room_index = global.current_room_index;
      house_x = house_door_inst.house_x;
      house_y = house_door_inst.house_y;
      house_entering = true;

      var _next_room_song_index = global.level.Rooms[house_room_index].room_song_index;
      music_change_song(_next_room_song_index, SONG_FADE_LEN_HOUSE, 0.25); // The same song gets quieter inside

      obj_render.fade_out();
    }
  }

  // Check for locked key blocks
  var _key_block_inst = instance_place(x + vx, y + vy, obj_key_block);
  if (_key_block_inst != noone) {
    if (global.inventory.ItemData[ITEM_CLASS.KEY].Amount > 0 || global.inventory.ItemData[ITEM_CLASS.MASTER_KEY].Owns[0]) {
      if (!_key_block_inst.unlocked) {
        if (!global.inventory.ItemData[ITEM_CLASS.MASTER_KEY].Owns[0])
          item_consume(ITEM_CLASS.KEY, 0, -1);
        _key_block_inst.alarm[0] = 6; // Destroy timer, so it doesn't destroy instantly
        sound_play(SND_DOOR_UNLOCK);
        _key_block_inst.unlocked = true;
      }
    }
  }

  // Check for Castle Wall doors
  if (!castle_entering) {
    var _castle_wall_door_inst = instance_place(x, y + 6, obj_castle_wall_door);
    if (_castle_wall_door_inst != noone) {
      door_passage = _castle_wall_door_inst.passage_area;
      in_door_passage = rectangle_in_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, door_passage[0], door_passage[1], door_passage[2], door_passage[3]);

      if (y <= _castle_wall_door_inst.y + 4) {
        castle_entering = true;

        // Swordless quest enabled if entering without a sword
        if (!global.swordless) {
          if (!inventory_item_exists(ITEM_CLASS.SWORD)) {
            msg_box(text_get("message.swordless"));
            global.swordless = true;
            exit;
          }
        }
      }
    }
  }
}

/// @function link_try_unlock_door(_door_inst)
/// @desc Unlocks a door if it is locked and Link has a key for it.
/// @self Id.Instance
/// @param {Id.Instance} _door_inst Door to work on
function link_try_unlock_door(_door_inst) {
  if (_door_inst.Status != DOOR_STATUS.LOCKED || _door_inst.unlock)
    exit;

  if (global.level.Index == DUNGEON_LEVEL.VILLAGE && obj_camera.dungeon_grid_x == 3 && obj_camera.dungeon_grid_y == 2) {
    if (inventory_item_exists(ITEM_CLASS.SPECIAL_KEY))
      link_unlock_door(_door_inst, ITEM_CLASS.SPECIAL_KEY);
  } else if (global.inventory.ItemData[ITEM_CLASS.MASTER_KEY].Owns[0]) {
    link_unlock_door(_door_inst, ITEM_CLASS.MASTER_KEY);
  } else if (global.inventory.ItemData[ITEM_CLASS.KEY].Amount > 0) {
    link_unlock_door(_door_inst);
  }
}

/// @function link_unlock_door(_door_inst, [_key_item_class])
/// @desc Unlocks a door and uses up a key.
/// @self Id.Instance
/// @param {Id.Instance} _door_inst Door to work on
/// @param {Enum.ITEM_CLASS} [_key_item_class] Kind of key to use
function link_unlock_door(_door_inst, _key_item_class = ITEM_CLASS.KEY) {
  _door_inst.unlock = true;

  item_consume(_key_item_class, 0, -1);

  sound_play(SND_DOOR_UNLOCK);
}

/// @function link_check_stairs()
/// @desc Slows Link down on stairs and moves him between the floors.
/// @self Id.Instance
function link_check_stairs() {
  var _on_stairs = DIR_NONE;
  if (vy != 0) {
    _on_stairs = on_stairs(x, y);
  }

  if (stairs_auto_move) {
    var _lamp_dim_inc = (1 - lamp_dim_min) / 55;
    switch (stairs_floor_level_dir) {
      case UPPER:
        lamp_dim += _lamp_dim_inc;
        if (lamp_dim > 1)
          lamp_dim = 1;
        break;
      case LOWER:
        lamp_dim -= _lamp_dim_inc;
        if (lamp_dim < lamp_dim_min)
          lamp_dim = lamp_dim_min;
        break;
    }

    if (_on_stairs == DIR_NONE) {
      stairs_auto_move = false;
      auto_move_dir_x = 0;
      auto_move_dir_y = sign(vy);
      auto_move_speed = walk_speed;
      if (vy > 0)
        auto_move_frames = 9;
      if (vy < 0)
        auto_move_frames = 2;
      if (vy == 0)
        auto_move_frames = 6;
      link_update_state(LINK_STATE.AUTO_MOVE);

      // if we're on floor 1 and there's not an upper floor after stairs, we went down(switched to 1 earlier), so switch to floor_level 0 now
      if (floor_level == 1 && tilemap_get_at_pixel(global.tmid_floor_upper, x, y) == 0)
        floor_level = 0;
      floor_level_str = get_floor_level_string(floor_level);

      sound_stop(SND_STAIRS_DOWN);
      sound_stop(SND_STAIRS_FLOOR_DOWN);
      sound_stop(SND_STAIRS_UP);

      if (global.stair_pause)
        global.paused = false;
    }
  } else {
    if (_on_stairs != DIR_NONE) {
      link_set_auto_move(0, sign(vy), stair_speed);

      stairs_auto_move = true;
      move_assist = false;

      // Always switch to level 1 first thing if starting from lovel 0 to prevent top floors from covering head before reaching top
      if (floor_level == 0)
        floor_level = 1;

      if ((_on_stairs == DIR_TOP && facing == DIR_UP) || (_on_stairs == DIR_BOTTOM && facing == DIR_DOWN)) {
        // Going Up
        stairs_floor_level_dir = UPPER;
        sound_play(SND_STAIRS_UP);
      } else if ((_on_stairs == DIR_TOP && facing == DIR_DOWN) || (_on_stairs == DIR_BOTTOM && facing == DIR_UP)) {
        // Going Down
        stairs_floor_level_dir = LOWER;
        sound_play(SND_STAIRS_DOWN);
      }

      if (global.stair_pause)
        global.paused = true;
    }
  }
}

/// @function link_check_moving_floor()
/// @desc Carries Link along with the moving floor he is standing on.
/// @self Id.Instance
function link_check_moving_floor() {
  if (state == LINK_STATE.AUTO_MOVE || state == LINK_STATE.HOOKSHOT || move_assist_dir != DIR_NONE)
    exit;

  var _moving_floor_inst = instance_position(x, y, obj_moving_floor);
  if (_moving_floor_inst != noone) {
    vx += (_moving_floor_inst.dir_x * 0.5);
    vy += (_moving_floor_inst.dir_y * 0.5);
  }
}

/// @function link_check_holes([_check_edges])
/// @desc Makes Link fall when he steps over a hole or off an edge.
/// @self Id.Instance
/// @param {Bool} [_check_edges] False to only check for the open part of a hole
/// @return {Bool} True if he is falling
function link_check_holes(_check_edges = true) {
  if (room_index == -1 && global.level.Index != DUNGEON_LEVEL.AGHANIM2)
    return false;

  var _tile_upper = tilemap_get_at_pixel(global.tmid_floor_upper, x, y);
  var _tile_lower = tilemap_get_at_pixel(global.tmid_floor_lower, x, y);

  if (_tile_upper == 0 && _tile_lower == 0) {
    if (house_leaving)
      return false; // if exiting house and there's no tiles on the outside (mine houses), then it causes Link to fall

    if (floor_level == UPPER && position_meeting(x, y, obj_draw_bridge_area))
      return false;

    link_update_state(LINK_STATE.FALLING);

    return true;
  }

  if (!_check_edges)
    return false;

  var _hole_edge_id = floor_level = UPPER ? _tile_upper : _tile_lower;

  var _fall_dir, _fall_point_x, _fall_point_y;
  switch (_hole_edge_id) {
    case global.hole_tile_id_tl:
    case global.hole_tile_id_itl:
      _fall_dir = 315;
      _fall_point_x = 8;
      _fall_point_y = 8;
      break;

    case global.hole_tile_id_tm:
      _fall_dir = 270;
      _fall_point_x = 0;
      _fall_point_y = 8;
      break;

    case global.hole_tile_id_tr:
    case global.hole_tile_id_itr:
      _fall_dir = 225;
      _fall_point_x = -8;
      _fall_point_y = 8;
      break;

    case global.hole_tile_id_ml:
      _fall_dir = 0;
      _fall_point_x = 8;
      _fall_point_y = 0;
      break;

    case global.hole_tile_id_mr:
      _fall_dir = 180;
      _fall_point_x = -8;
      _fall_point_y = 0;
      break;

    case global.hole_tile_id_bl:
    case global.hole_tile_id_ibl:
      _fall_dir = 45;
      _fall_point_x = 8;
      _fall_point_y = -8;
      break;

    case global.hole_tile_id_bm:
      _fall_dir = 90;
      _fall_point_x = 0;
      _fall_point_y = -8;
      break;

    case global.hole_tile_id_br:
    case global.hole_tile_id_ibr:
      _fall_dir = 135;
      _fall_point_x = -8;
      _fall_point_y = -8;
      break;

    default:
      return false;
  }

  link_throw();

  link_update_state(LINK_STATE.FALLING_OVER_EDGE);
  // Calculate vx and vy based on FallPoint from HoleEdge
  var _len_dir_x = lengthdir_x(8, _fall_dir);
  var _len_dir_y = lengthdir_y(8, _fall_dir);
  var _time = 10;
  vx = _len_dir_x / _time;
  vy = _len_dir_y / _time;
  fall_over_edge_delay = _time;

  return true;
}

/// @function link_can_push_block()
/// @desc Checks whether Link walks against a block that he can push. Call it after the wall checks.
/// @self Id.Instance
/// @return {Bool} True if he does
function link_can_push_block() {
  for (var i = 0; i < ds_list_size(collided_wall_list); i++) {
    var _wall_inst = collided_wall_list[| i];
    if (_wall_inst.object_index == obj_push_block && !_wall_inst.moved &&
      (_wall_inst.allowed_dir == DIR_ALL || _wall_inst.allowed_dir == facing))
      return true;
  }

  return false;
}

/// @function link_touches_door_wall()
/// @desc Checks whether the wall in front of Link's center closes a door. Hidden doors, which bombs open, only count
/// with the Pendant of Secrets. Call it after the wall checks.
/// @self Id.Instance
/// @return {Bool} True if it does
function link_touches_door_wall() {
  var _center_x = (bbox_left + bbox_right) / 2;
  var _center_y = (bbox_top + bbox_bottom) / 2;

  for (var i = 0; i < ds_list_size(collided_wall_list); i++) {
    var _wall_inst = collided_wall_list[| i];
    if (!_wall_inst.is_door_entrance)
      continue;

    if (wall_closes_hidden_door(_wall_inst) && !pendant_check(PENDANT.SECRETS))
      continue;

    if (dir_to_x(facing) == 0) {
      if (_center_x >= _wall_inst.bbox_left && _center_x <= _wall_inst.bbox_right)
        return true;
    } else if (_center_y >= _wall_inst.bbox_top && _center_y <= _wall_inst.bbox_bottom) {
      return true;
    }
  }

  return false;
}

/// @function wall_closes_hidden_door(_wall_inst)
/// @desc Checks whether a wall belongs to a hidden door that is still closed, cracked or not.
/// @param {Id.Instance} _wall_inst Wall to check
/// @return {Bool} True if it does
function wall_closes_hidden_door(_wall_inst) {
  with (obj_door) {
    if (wall_inst == _wall_inst)
      return Status == DOOR_STATUS.SECRET_CLOSED;
  }

  return false;
}

/// @function link_wall_at(_x1, _y1, _x2, _y2)
/// @desc Checks whether a wall that stops Link is inside a rectangle.
/// @self Id.Instance
/// @param {Real} _x1 Left edge in room pixels
/// @param {Real} _y1 Top edge in room pixels
/// @param {Real} _x2 Right edge in room pixels
/// @param {Real} _y2 Bottom edge in room pixels
/// @return {Bool} True if there is one
function link_wall_at(_x1, _y1, _x2, _y2) {
  obj_collision_rectangle_list(collided_wall_list, _x1, _y1, _x2, _y2, obj_wall, floor_level);

  for (var i = 0; i < ds_list_size(collided_wall_list); i++) {
    if (collided_wall_list[| i].block_link)
      return true;
  }

  return false;
}

/// @function link_wall_ahead(_from, _to)
/// @desc Checks whether a wall is right in front of a part of Link.
/// @self Id.Instance
/// @param {Real} _from Where the part starts, in pixels from Link's center along his front
/// @param {Real} _to Where the part ends
/// @return {Bool} True if there is one
function link_wall_ahead(_from, _to) {
  var _center_x = (bbox_left + bbox_right) / 2;
  var _center_y = (bbox_top + bbox_bottom) / 2;

  switch (facing) {
    case DIR_UP:
      return link_wall_at(_center_x + _from, bbox_top - 2, _center_x + _to, bbox_top - 1);
    case DIR_DOWN:
      return link_wall_at(_center_x + _from, bbox_bottom + 1, _center_x + _to, bbox_bottom + 2);
    case DIR_LEFT:
      return link_wall_at(bbox_left - 2, _center_y + _from, bbox_left - 1, _center_y + _to);
    case DIR_RIGHT:
      return link_wall_at(bbox_right + 1, _center_y + _from, bbox_right + 2, _center_y + _to);
  }

  return false;
}

/// @function link_is_blocked_at(_x, _y)
/// @desc Checks whether a wall would stop Link at a position. Finds the same walls as wall_collision().
/// @self Id.Instance
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @return {Bool} True if there is one
function link_is_blocked_at(_x, _y) {
  obj_collision_list(collided_wall_list, _x, _y, obj_wall, floor_level);

  for (var i = 0; i < ds_list_size(collided_wall_list); i++) {
    if (collided_wall_list[| i].block_link)
      return true;
  }

  return false;
}

/// @function link_dash_destroy_objects()
/// @desc Destroys the pots and bushes in front of Link that his sword can destroy, so that they never stop his
/// dash. The sword itself only hits one of them per frame, after Link has already moved.
/// @self Id.Instance
function link_dash_destroy_objects() {
  if (sword_charge == 0)
    exit;

  // wall_collision() looks this far ahead at full speed
  var _x = x + (dir_to_x(facing) * (DASH_SPEED + 1));
  var _y = y + (dir_to_y(facing) * (DASH_SPEED + 1));
  obj_collision_list(collided_wall_list, _x, _y, obj_wall, floor_level);

  with (obj_pickup_obj) {
    if (wall_obj == noone || ds_list_find_index(other.collided_wall_list, wall_obj) == -1 || !sword_can_destroy(id))
      continue;

    state = PICKUP_OBJ_STATE.DESTROYED;
    instance_destroy(wall_obj);
    wall_obj = noone;
  }
}

/// @function link_dash_find_slide()
/// @desc Finds the shorter way around the corner that stops Link's dash.
/// @self Id.Instance
/// @return {Real} 0 if nothing stops him, -1 to slide up or left, 1 to slide down or right, or undefined if the
/// way is too long or blocked
function link_dash_find_slide() {
  // wall_collision() looks this far ahead at full speed
  var _ahead_x = dir_to_x(facing) * (DASH_SPEED + 1);
  var _ahead_y = dir_to_y(facing) * (DASH_SPEED + 1);
  if (!link_is_blocked_at(x + _ahead_x, y + _ahead_y))
    return 0;

  var _open = [true, true]; // Whether Link can still get farther to each side
  for (var _dist = 1; _dist <= DASH_CORNER_SIZE; _dist++) {
    for (var i = 0; i <= 1; i++) {
      if (!_open[i])
        continue;

      var _side = (i == 0 ? -1 : 1);
      var _x = x + (_ahead_x == 0 ? _side * _dist : 0);
      var _y = y + (_ahead_y == 0 ? _side * _dist : 0);
      if (link_is_blocked_at(_x, _y))
        _open[i] = false;
      else if (!link_is_blocked_at(_x + _ahead_x, _y + _ahead_y))
        return _side;
    }
  }

  return undefined;
}

/// @function link_dash_waits_for_door()
/// @desc Checks whether Link runs into a door that is being unlocked, and unlocks it if he has a key. He has to be
/// exactly in front of it, like in A Link to the Past.
/// @self Id.Instance
/// @return {Bool} True if he can go on running once it is open
function link_dash_waits_for_door() {
  // wall_collision() looks this far ahead at full speed, so it can stop him before link_check_doors() finds the door
  var _ahead_x = dir_to_x(facing) * (DASH_SPEED + 1);
  var _ahead_y = dir_to_y(facing) * (DASH_SPEED + 1);
  var _door_inst = instance_place(x + _ahead_x, y + _ahead_y, obj_door);
  if (_door_inst == noone || _door_inst.wall_inst == noone)
    return false;

  link_try_unlock_door(_door_inst);
  if (!_door_inst.unlock)
    return false;

  // The doorway is exactly as wide as Link
  if (_ahead_x == 0)
    return round(bbox_left) == round(_door_inst.wall_inst.bbox_left);
  return round(bbox_top) == round(_door_inst.wall_inst.bbox_top);
}

/// @function link_dash_hits_npc()
/// @desc Checks whether an NPC is what stops Link's dash.
/// @self Id.Instance
/// @return {Bool} True if it is
function link_dash_hits_npc() {
  // wall_collision() looks this far ahead at full speed
  var _x = x + (dir_to_x(facing) * (DASH_SPEED + 1));
  var _y = y + (dir_to_y(facing) * (DASH_SPEED + 1));
  obj_collision_list(collided_wall_list, _x, _y, obj_wall, floor_level);

  for (var i = 0; i < ds_list_size(collided_wall_list); i++) {
    if (collided_wall_list[| i].is_npc)
      return true;
  }

  return false;
}

/// @function link_step_dash_walls()
/// @desc Ends a dash at a wall. If only a corner of Link hits it, he slides around it instead. NPCs stop him
/// without a bounce. Call it after the wall checks, which stop him.
/// @self Id.Instance
function link_step_dash_walls() {
  // A dash neither pushes walls nor uses the move assist
  pushing_wall = false;
  move_assist = false;

  if (dash_charge >= 0)
    exit;

  var _stopped = ((dir_to_x(facing) != 0 ? vx : vy) == 0);
  if (_stopped && link_dash_waits_for_door()) {
    dash_stuck_frames = 0;
    exit;
  }

  // Like in A Link to the Past, touching an NPC only ends the dash
  if (_stopped && link_dash_hits_npc()) {
    sword_reset_charge();
    link_update_state(LINK_STATE.STANDING);
    exit;
  }

  // Whatever holds Link back, he never runs on the spot for longer than it takes to slide around a corner
  var _progress = (x * dir_to_x(facing)) + (y * dir_to_y(facing));
  if (_progress > dash_progress) {
    dash_progress = _progress;
    dash_stuck_frames = 0;
  } else {
    dash_stuck_frames++;
    if (dash_stuck_frames > DASH_STUCK_FRAMES) {
      link_start_dash_bonk();
      exit;
    }
  }

  if (!_stopped)
    exit;

  // Walking leaves Link between two pixels, but doors are exactly as wide as he is, and walls are on whole pixels
  if (dir_to_x(facing) == 0)
    x = round(x);
  else
    y = round(y);

  var _slide = link_dash_find_slide();
  if (_slide == undefined) {
    link_start_dash_bonk();
    exit;
  }

  if (dir_to_x(facing) == 0)
    x += _slide;
  else
    y += _slide;
}

/// @function link_dash_bonk_is_blocked(_x, _y)
/// @desc Checks whether Link may not bounce to a position, because only walking there works: doors, stairs and
/// the edge of the room.
/// @self Id.Instance
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @return {Bool} True if he has to stay where he is
function link_dash_bonk_is_blocked(_x, _y) {
  if (in_door || on_stairs(_x, _y) != DIR_NONE)
    return true;

  // The same distances as in link_check_room_transition()
  var _room = global.current_room;
  return _x < _room.x + 16 || _x > _room.x + _room.width - 16 || _y < _room.y + 28 || _y > _room.y + _room.height - 28;
}

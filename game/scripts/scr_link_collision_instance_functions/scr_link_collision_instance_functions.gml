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

    if (_door_inst != noone) {
      if (house_inside) {
        if (vy > 0 && y > global.current_room.y + global.current_room.height - 30 + (floor_level * 24)) {
          sword_reset_charge();

          link_set_auto_move(0, 1, 0.4);
          var _next_room_song_index = global.level.Rooms[house_old_room_index].room_song_index;
          if (obj_music.song_playing_index != _next_room_song_index) {
            music_fade(0, SONG_FADE_LEN_HOUSE, _next_room_song_index);
          } else {
            music_fade(1, SONG_FADE_LEN_HOUSE);
          }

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

    // Check for locked doors
    if (_door_inst.Status == DOOR_STATUS.LOCKED) {
      if (global.level.Index == DUNGEON_LEVEL.VILLAGE && obj_camera.dungeon_grid_x == 3 && obj_camera.dungeon_grid_y == 2) {
        if (inventory_item_exists(ITEM_CLASS.SPECIAL_KEY))
          link_unlock_door(_door_inst, ITEM_CLASS.SPECIAL_KEY);
      } else {
        if (global.inventory.ItemData[ITEM_CLASS.MASTER_KEY].Owns[0]) {
          link_unlock_door(_door_inst, ITEM_CLASS.MASTER_KEY);
        } else if (global.inventory.ItemData[ITEM_CLASS.KEY].Amount > 0) {
          link_unlock_door(_door_inst);
        }
      }
    }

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
        audio_play_sound(snd_door_open, 1, false);
      }

      sword_reset_charge();

      link_set_auto_move(0, -1, 0.4);

      house_room_index = house_door_inst.house_room_index;
      house_old_room_index = global.current_room_index;
      house_x = house_door_inst.house_x;
      house_y = house_door_inst.house_y;
      house_entering = true;

      var _next_room_song_index = global.level.Rooms[house_room_index].room_song_index;
      if (obj_music.song_playing_index != _next_room_song_index)
        music_fade(0, SONG_FADE_LEN_HOUSE, _next_room_song_index);
      else
        music_fade(0.25, SONG_FADE_LEN_HOUSE);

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
        audio_play_sound(snd_door_unlock, 1, false);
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
            msg_box("Swordless quest enabled! No swords will be generated during the game. Good Luck!");
            global.swordless = true;
            exit;
          }
        }
      }
    }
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

  audio_play_sound(snd_door_unlock, 1, false);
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

      audio_stop_sound(snd_stairs_down);
      audio_stop_sound(snd_stairs_floor_down);
      audio_stop_sound(snd_stairs_up);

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
        audio_play_sound(snd_stairs_up, 1, false);
      } else if ((_on_stairs == DIR_TOP && facing == DIR_DOWN) || (_on_stairs == DIR_BOTTOM && facing == DIR_UP)) {
        // Going Down
        stairs_floor_level_dir = LOWER;
        audio_play_sound(snd_stairs_down, 1, false);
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

/// @function link_check_holes()
/// @desc Makes Link fall when he steps over a hole or off an edge.
/// @self Id.Instance
/// @return {Bool} True if he is falling
function link_check_holes() {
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

/// @description obj_camera End Step Event

if (!instance_exists(obj_link))
  exit;

if (room_transition != DIR_NONE) {
  if (!room_transition_init) {
    dungeon_room_activate(global.transition_room_index);

    if (global.level.Index != DUNGEON_LEVEL.START) {
      if (global.level.Rooms[global.transition_room_index].secret == 2)
        sound_restart(SND_SECRET);

      if (instance_exists(obj_pendant_alert))
        instance_destroy(obj_pendant_alert);

      reset_enemies = true;
    }

    // Poe may be outside room if was hit multiple times and nudged off path. So deactivate & reset poes that are outside room before camera starts moving
    with (obj_enemy_poe) {
      if (room_index != dungeon_get_room_index(x, y)) {
        x = reset_start_x;
        y = reset_start_y;
        instance_deactivate_object(id);
      }
    }

    global.level.Rooms[global.transition_room_index].visited = true;

    map_update_explored_rooms();

    global.paused = true;

    room_transition_init = true;
    room_transition_frame = 0;
  } else {
    if (reset_enemies) {
      enemy_reset(global.transition_room_index);
      reset_enemies = false;
    }

    if (lighting_fades_between_rooms()) {
      room_transition_frame++;

      // The camera waits until the screen is black, then skips the scrolling and the rest of Link's way
      if (global.lighting_fade == LIGHTING_FADE_FRAMES) {
        var _distance = max(abs(transition_end_x - X), abs(transition_end_y - Y));
        var _frames_left = max(ceil(_distance / move_speed) - room_transition_frame, 0);
        with (obj_link)
          link_skip_auto_move(_frames_left);

        cam_set_pos(transition_end_x, transition_end_y);
      }
    } else {
      var _x = X + (move_speed * sign(transition_end_x - X));
      var _y = Y + (move_speed * sign(transition_end_y - Y));
      cam_set_pos(_x, _y);
    }

    if (X == transition_end_x && Y == transition_end_y) {
      dungeon_destroy_unimportant_objs();

      with (obj_link) {
        link_update_state(LINK_STATE.AUTO_MOVE);
        auto_move_dir_x = 0;
        auto_move_dir_y = 0;
        auto_move_speed = walk_speed;
        auto_move_frames = 12 + (going_thru_closed_door * 11);

        switch (other.room_transition) {
          case DIR_LEFT:
            obj_link.auto_move_dir_x = -1;
            break;
          case DIR_RIGHT:
            obj_link.auto_move_dir_x = 1;
            break;
          case DIR_UP:
            obj_link.auto_move_dir_y = -1;
            obj_link.auto_move_frames = 11 + (obj_link.going_thru_closed_door * 15);
            break;
          case DIR_DOWN:
            obj_link.auto_move_dir_y = 1;
            break;
        }

        fall_spawn_x = x + (auto_move_frames * walk_speed * auto_move_dir_x);
        fall_spawn_y = y + (auto_move_frames * walk_speed * auto_move_dir_y);
        fall_spawn_facing = other.room_transition;
        fall_spawn_floor_level = floor_level;
      }

      if (global.level.Rooms[global.current_room_index].secret == -1)
        obj_hud.check_pendent_secret = true;

      set_to_room_index(global.transition_room_index, false, false);

      if (global.level.Index == DUNGEON_LEVEL.AGHANIM2) {
        if (template_check(global.current_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.UNIQUE, "FinalBoss")) {
          global.final_boss = true;
        }
      }

      global.in_water_sprite = link_get_in_water_sprite();

      global.transition_room = -1;
      global.transition_room_index = -1;

      room_transition = DIR_NONE;
      room_transition_init = false;
      open_transition = false;
    }
  }
} else {
  if (!override)
    cam_update_pos();
}

cam_set_pos(X, Y);
lighting_start_frame(X, Y);

bonk_shake_x = 0;
bonk_shake_y = 0;
if (bonk_shake_frames > 0) {
  var _shake = (bonk_shake_frames mod 2 == 0 ? bonk_shake_amount : -bonk_shake_amount);
  if (bonk_shake_horizontal)
    bonk_shake_x = _shake;
  else
    bonk_shake_y = _shake;
  bonk_shake_frames--;
}

if (alarm[0] >= 0) {
  camera_set_view_pos(view_camera[1], X + random_range(-shake_amount, shake_amount), Y + random_range(-shake_amount, shake_amount));
} else {
  camera_set_view_pos(view_camera[1], X + bonk_shake_x, Y + bonk_shake_y);
}

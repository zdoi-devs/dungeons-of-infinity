/// @description obj_item_kinstone_main Step Event

if (db_init) {
  global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box);

  global.db_inst.script = db_script;

  db_init = false;
  state = KINSTONE_STATE.DB_STARTED;
}

switch (state) {
  case KINSTONE_STATE.IDLE:
    kinstone_update();
    break;

  case KINSTONE_STATE.DB_STARTED:
    kinstone_update();
    if (!instance_exists(global.db_inst)) {
      if (global.db_exit_code == 1) {
        fuse_init = true;
        with (obj_link)
          link_update_state(LINK_STATE.IDLE);
        global.paused = true;
      } else {
        state = KINSTONE_STATE.IDLE;
      }
    }
    break;

  case KINSTONE_STATE.FUSE:
    base_x += vx;
    sprite_y += vy;
    if (base_x >= waypoint_x)
      base_x = waypoint_x;
    if (sprite_y <= waypoint_y)
      sprite_y = waypoint_y;

    base_x_other += vx_other;
    sprite_y_other += vy_other;
    if (base_x_other <= waypoint_x_other)
      base_x_other = waypoint_x_other;
    if (sprite_y_other <= waypoint_y_other)
      sprite_y_other = waypoint_y_other;

    lighting_update_light_radius(room_index, light_index, 1.0 + ((base_y - sprite_y) / 30.0));

    if (base_x == waypoint_x && sprite_y == waypoint_y && base_x_other == waypoint_x_other && sprite_y_other == waypoint_y_other) {
      state = KINSTONE_STATE.FUSE_MERGE;
      vx = 0;
      vx_other = 0;
      alarm[0] = 80;
    }

    break;

  case KINSTONE_STATE.FUSE_MERGE:
    if (merge && !merge_connected) {
      vx += -0.025;
      if (vx <= -0.5)
        vx = -0.5;
      vx_other += 0.025;
      if (vx_other >= 0.5)
        vx_other = 0.5;

      base_x += vx;
      base_x_other += vx_other;

      if (!connect_sound && base_x <= x + 6) {
        audio_play_sound(snd_kinstone_connect, 1, false);
        connect_sound = true;
      }
      if (base_x <= x + 3 && base_x_other >= x - 3) {
        merge_connected = true;
        alarm[1] = 80;
        alarm[2] = 1;
      }
    }
    break;

  case KINSTONE_STATE.TREASURE_DROP:
    sprite_y += 0.4;
    sprite_y_other += 0.4;

    light_y += 0.3;
    if (light_y >= light_y_treasure)
      light_y = light_y_treasure;
    lighting_update_light_pos(room_index, light_index, base_x - 3, light_y);

    lighting_update_light_radius(room_index, light_index, 0.6 + ((base_y - sprite_y) / 50.0));

    if (sprite_y >= base_y) {
      poof_inst = instance_create_layer(base_x - 3, sprite_y - 6, "ObjsHigher_Upper", obj_poof);
      state = KINSTONE_STATE.TREASURE_POOF;
    }
    break;

  case KINSTONE_STATE.TREASURE_POOF:
    if (!instance_exists(poof_inst)) {
      audio_play_sound(snd_chest_appear, 1, false);
      state = KINSTONE_STATE.FUSE_DONE;
    }
    break;

  case KINSTONE_STATE.FUSE_DONE:
    kinstone_step_fuse_done();
    break;

  case KINSTONE_STATE.TREASURE_LIGHT:
    if (treasure_light_dim) {
      treasure_light_color -= 0.1;
      lighting_update_light_rgb(room_index, light_index, [treasure_light_color, treasure_light_color, treasure_light_color]);
      if (treasure_light_color <= 0) {
        instance_destroy(id);
        exit;
      }
    }

    break;
}

var _dir;
if (fuse_init) {
  waypoint_x_other = base_x_other - 8;
  waypoint_y_other = base_y_other - 12;
  _dir = point_direction(base_x_other, sprite_y_other, waypoint_x_other, waypoint_y_other);
  var _dist_other = point_distance(base_x_other, sprite_y_other, waypoint_x_other, waypoint_y_other);
  vx_other = lengthdir_x(0.25, _dir);
  vy_other = lengthdir_y(0.25, _dir);

  waypoint_x = base_x + 8;
  waypoint_y = base_y - 12;
  _dir = point_direction(base_x, sprite_y, waypoint_x, waypoint_y);
  var _dist = point_distance(base_x, sprite_y, waypoint_x, waypoint_y);

  var _v_factor = _dist / _dist_other;
  vx = lengthdir_x(0.25 * _v_factor, _dir);
  vy = lengthdir_y(0.25 * _v_factor, _dir);

  state = KINSTONE_STATE.FUSE;

  audio_play_sound(snd_kinstone_fuse2, 1, false);

  fuse_init = false;
}

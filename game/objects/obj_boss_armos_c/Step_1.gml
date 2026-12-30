/// @description obj_boss_armos_c Begin Step Event

sound_paused = obj_pause_sound(sound, sound_paused);

if (global.paused) {
  obj_pause();
  exit;
}

switch (state) {
  case ENEMY_STATE.WAKE:

    shake_offset += shake_dir;
    if (shake_offset >= 1 || shake_offset <= -1)
      shake_dir *= -1;
    break;

  case ENEMY_STATE.JUMPING:

    if (armos_left <= 0) {
      if (instance_exists(obj_boss_armos)) {
        with (obj_boss_armos) {
          instance_destroy(id);
        }
        msg_box("Something went wrong, report bug to dev: code 1");
      }
      state = ENEMY_STATE.KILLED;
      break;
    }

    vz -= 0.2;
    z += vz;

    if (z <= 0) {
      z = 0;

      obj_camera.alarm[0] = 4; // Shake timer
      obj_camera.shake_amount = 0.8;
      audio_play_sound(snd_door_close, 1, false);

      if (armos_left == 1) {
        state = ENEMY_STATE.SHOOTING;
        with (last_armos_inst) {
          enemy_update_state(ENEMY_STATE.SHOOTING);
          vx = 0;
          vy = 0;
          z = other.z;
        }

        vz = 0;
        alarm[6] = 15;
        break;
      } else {
        vz = jump_speed;
      }
    }

    for (var i = 0; i < armos_count; i++) {
      if (instance_exists(armos_inst[i]) && armos_status[i]) {
        armos_inst[i].z = z;
      }
    }

    if (waypoint_script_index == ARMOS_WAYPOINTS.CIRCLE_ROTATE) {
      if (circle_shrink) {
        circle_radius -= 0.75;
        if (circle_radius <= circle_radius_min)
          circle_radius = circle_radius_min;
      }

      if (circle_expand) {
        circle_radius += 0.75;
        if (circle_radius >= circle_radius_max)
          circle_radius = circle_radius_max;
      }

      for (var i = 0; i < armos_count; i++) {
        if (instance_exists(armos_inst[i]) && armos_status[i]) {
          armos_inst[i].circle_angle = (armos_inst[i].circle_angle - move_speed - (((circle_radius_max - circle_radius) / circle_radius_min) * 0.4)) mod 360;
          armos_inst[i].waypoint_x = round(circle_x + (circle_radius * dcos(armos_inst[i].circle_angle)));
          armos_inst[i].waypoint_y = round(circle_y + (circle_radius * dsin(armos_inst[i].circle_angle)));
          if (armos_inst[i].state != ENEMY_STATE.KNOCK_BACK)
            armos_waypoints_calculate(armos_inst[i]);
        }
      }
    }

    break;

  case ENEMY_STATE.SHOOTING:

    if (armos_left <= 0) {
      state = ENEMY_STATE.KILLED;

      break;
    }

    if (last_armos_inst.state == ENEMY_STATE.KNOCK_BACK) {
      vz = -3;
      alarm[5] = -1;
      alarm[6] = -1;
      last_armos_jump = false;
      last_armos_stomp = false;
      if (audio_is_playing(snd_fall))
        audio_stop_sound(snd_fall);
    }

    z += vz;
    if (z <= 0) {
      vz = 0;
      z = 0;
    }
    last_armos_inst.z = z;
    last_armos_inst.can_hurt_link = z < 10;

    if (last_armos_jump) {
      if (armos_move_to_waypoint(last_armos_inst) && z >= last_armos_jump_z) {
        z = last_armos_jump_z;
        last_armos_jump = false;
        vz = 0;
        alarm[5] = 5;
      }
    }

    if (last_armos_stomp) {
      if (z == 0) {
        vz = 0;
        obj_camera.alarm[0] = 6; // Shake timer
        obj_camera.shake_amount = 1.2;
        audio_play_sound(snd_door_close, 1, false);
        alarm[6] = 15;
        last_armos_stomp = false;
        last_armos_inst.hit_allowed = true;
      }
    }
    break;

  case ENEMY_STATE.KILLED:
    if (instance_number(obj_boss_armos_explosion) == 0) {
      instance_create_layer(last_armos_x, last_armos_y, "System", obj_boss_heart_crystal);
      instance_destroy(id);
    }
    break;
}

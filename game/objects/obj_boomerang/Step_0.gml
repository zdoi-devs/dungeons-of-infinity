/// @description obj_boomerang Step Event

// Feather disable GM2064
if (global.paused) {
  if (!sound_paused && sound_inst != noone) {
    sound_pause(sound_inst);
    sound_paused = true;
  }
} else {
  if (sound_paused) {
    sound_resume(sound_inst);
    sound_paused = false;
  }
}

PAUSE_OBJ;

if (!thrown && obj_link.state == LINK_STATE.HIT) {
  instance_destroy(id);
  exit;
}

if (is_alttp) {
  boomerang_step_alttp();
  if (thrown && !returning) {
    event_inherited();
    boomerang_check_turn_alttp();
  }
  exit;
}

if (!thrown && obj_link.image_index >= 1) {
  x = obj_link.x;
  obj_set_y(obj_link.y - 6);
  obj_set_image_speed(1);
  sound_inst = sound_play(SND_BOOMERANG, true);
  thrown = true;
}

if (thrown) {
  sound_update_pan(sound_inst);

  vx += ax;
  vy += ay;

  vx = clamp(vx, -7, 7);
  vy = clamp(vy, -7, 7);

  x += vx;
  obj_set_y(y_base + vy);

  if (returning) {
    var _dir = point_direction(x, y_base, obj_link.x, obj_link.y - 6);
    v += -a;
    v = clamp(v, -7, 7);
    vx = lengthdir_x(v, _dir);
    vy = lengthdir_y(v, _dir);

    if (instance_place(x, y_base, obj_link) != noone) {
      alarm[1] = 1;
      obj_collide_delay = true;
    }
  }

  var _inst = check_projectile_collision(floor_level);
  if (_inst != noone) {
    if (_inst.object_index != obj_bush && _inst.object_index != obj_pot) {
      returning = true;
      exit;
    }
  }

  event_inherited();
  if (wall_collided) {
    // Once obj is done colliding with wall after delay. See alarm0 in obj_projectile

    instance_create_layer(x, y_base, "ObjsHigher_" + get_floor_level_string(obj_link.floor_level), obj_wall_hit, { play_sound: true });

    v = max(abs(vx), abs(vy)) * 0.75;
    returning = true;

    wall_collided = false;
  }
}

if (!returning) {
  if (sign(vx) != starting_vx_sign || sign(vy) != starting_vy_sign) {
    returning = true;
    v = 0;
  }
}

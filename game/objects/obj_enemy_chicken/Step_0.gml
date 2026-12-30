/// @description obj_enemy_chicken Step Event

event_inherited();

if (hit_started) {
  audio_stop_sound(snd_chicken);
  audio_play_sound(snd_chicken, 1, false);
}

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.RUNNING);
  chicken_set_scared();
}
PAUSE_CHECK;

if (picked_up) {
  if (obj_link.facing == DIR_LEFT)
    dir = -1;
  if (obj_link.facing == DIR_RIGHT)
    dir = 1;
  layer = pickup_layer;
  exit;
} else {
  layer = normal_layer;
}

if (state == ENEMY_STATE.RUNNING) {
  dir = chicken_get_dir();
} else {
  if (wall_collide_x)
    dir *= -1;
}

switch (state) {
  case ENEMY_STATE.WALKING:

    if (jump_landed) {
      hops--;

      if (hops <= 0) {
        enemy_update_state(ENEMY_STATE.STANDING);
      } else {
        gravity_status = true;
        vz = jump_speed;
      }
    }
    break;

  case ENEMY_STATE.JUMPING: // Using Jumping for when its being thrown
    if (jump_landed) {
      vx = 0;
      vy = 0;
      enemy_update_state(ENEMY_STATE.RUNNING);
    }
    break;

  case ENEMY_STATE.RUNNING:

    var _dir = point_direction(obj_link.x, obj_link.y, x, y);
    vx = lengthdir_x(run_speed, _dir);
    vy = lengthdir_y(run_speed, _dir);
    break;
}

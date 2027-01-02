/// @description obj_enemy_keese Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.WALKING);
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.STANDING:
    if (can_fly && distance_to_object(obj_link) <= 32 && !obj_link.cape) {
      enemy_update_state(ENEMY_STATE.WALKING);
      sound_play(SND_CHICKEN_FLY);
    }
    break;

  case ENEMY_STATE.WALKING:
    if (wall_collide_x || wall_collide_y) {
      dir = (dir + 180) mod 360;
    }

    dir = (dir + (angle_dir * 3)) mod 360;
    vx = lengthdir_x(travel_speed, dir);
    vy = lengthdir_y(travel_speed, dir);
    if (land) {
      z -= 0.5;
      if (z <= 0) {
        z = 0;
        land = false;
        enemy_update_state(ENEMY_STATE.STANDING);
      }
    } else if (z < max_z) {
      z += 0.5;
    }

    break;
}

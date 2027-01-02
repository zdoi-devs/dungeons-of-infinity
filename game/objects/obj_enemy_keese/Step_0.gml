/// @description obj_enemy_keese Step Event

event_inherited();

// It flies at the height of the ground, where the parent thinks it touches the water
if (alttp_logic && flight_frames > 0)
  in_water = false;

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.WALKING);
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.STANDING:
    var _link_is_near = (alttp_logic ? keese_link_is_near() : distance_to_object(obj_link) <= 32);
    if (can_fly && _link_is_near && !obj_link.cape) {
      enemy_update_state(ENEMY_STATE.WALKING);
      sound_play(SND_CHICKEN_FLY);
    }
    break;

  case ENEMY_STATE.WALKING:
    if (alttp_logic) {
      keese_step_flight();
      break;
    }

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

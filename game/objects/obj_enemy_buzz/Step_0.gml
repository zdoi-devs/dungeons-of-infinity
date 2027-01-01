/// @description obj_enemy_buzz Step Event

event_inherited();

// In A Link to the Past, it goes on with what it did before it was hit
if (knock_back_done || stun_done) {
  enemy_update_state(alttp_logic && is_running ? ENEMY_STATE.WALKING : ENEMY_STATE.STANDING);
}

PAUSE_CHECK;

if (alttp_logic) {
  buzz_step_alttp();
} else if (wall_collide_x) {
  buzz_update_dir(dir == DIR_LEFT ? choose(DIR_RIGHT, DIR_UP, DIR_DOWN) : choose(DIR_LEFT, DIR_UP, DIR_DOWN));
} else if (wall_collide_y) {
  buzz_update_dir(dir == DIR_UP ? choose(DIR_DOWN, DIR_LEFT, DIR_RIGHT) : choose(DIR_UP, DIR_LEFT, DIR_RIGHT));
}

switch (state) {
  case ENEMY_STATE.WALKING:

    if (jump_landed && !alttp_logic) {
      hops--;

      if (hops <= 0) {
        enemy_update_state(ENEMY_STATE.STANDING);
      } else {
        gravity_status = true;
        vz = 2;
      }
    }
    break;
}

if (alttp_visuals)
  buzz_update_image();

switch (dir) {
  case DIR_LEFT:
  case DIR_RIGHT:
    in_water_spr_w = 20;
    in_water_spr_y_offset = 1;
    break;

  case DIR_UP:
    in_water_spr_w = 16;
    in_water_spr_y_offset = 1;
    break;
  case DIR_DOWN:
    in_water_spr_w = 16;
    in_water_spr_y_offset = 2;
    break;
}

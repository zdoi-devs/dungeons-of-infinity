/// @description obj_enemy_rope Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.RUNNING);
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.WALKING:
  case ENEMY_STATE.RUNNING:
    if (wall_collide_x)
      rope_update_dir(enemy_wall_collision_new_dir(HORIZONTAL));
    if (wall_collide_y)
      rope_update_dir(enemy_wall_collision_new_dir(VERTICAL));
    break;
}

switch (dir) {
  case DIR_LEFT:
  case DIR_RIGHT:
    in_water_spr_w = 18;
    break;

  case DIR_UP:
  case DIR_DOWN:
    in_water_spr_w = 16;
    break;
}

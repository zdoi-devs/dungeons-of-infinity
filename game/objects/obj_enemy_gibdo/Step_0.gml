/// @description obj_enemy_gibdo Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.WALKING);
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.WALKING:
    if (wall_collide_x)
      gibdo_update_dir(enemy_wall_collision_new_dir(HORIZONTAL));
    if (wall_collide_y)
      gibdo_update_dir(enemy_wall_collision_new_dir(VERTICAL));

    break;
}

/// @description obj_boss_armos Begin Step Event

if (init) {
  enemy_set_energy(global.enemy_data[object_index].energy_index);
  init = false;
}

switch (state) {
  case ENEMY_STATE.JUMPING:
    armos_move_to_waypoint(id);
    break;
}

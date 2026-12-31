/// @description obj_enemy_leever Animation End Event

switch (state) {
  case ENEMY_STATE.WAKE:
    enemy_update_state(ENEMY_STATE.WALKING);
    break;

  case ENEMY_STATE.SLEEP:
    enemy_update_state(ENEMY_STATE.IDLE);
    break;
}

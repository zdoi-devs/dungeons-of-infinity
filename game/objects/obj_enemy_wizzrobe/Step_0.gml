/// @description obj_enemy_wizzrobe Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.SLEEP);
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.WAKE:
    is_visible = !is_visible;
    break;
  case ENEMY_STATE.SLEEP:
    is_visible = !is_visible;
    break;
}

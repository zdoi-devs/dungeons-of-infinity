/// @description obj_enemy_zirro Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.WALKING);
}

PAUSE_CHECK;

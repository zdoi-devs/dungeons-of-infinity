/// @description obj_enemy_popo Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(choose(ENEMY_STATE.STANDING, ENEMY_STATE.WALKING));
}

PAUSE_CHECK;

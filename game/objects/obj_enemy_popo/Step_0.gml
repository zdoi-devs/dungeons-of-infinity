/// @description obj_enemy_popo Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(alttp_logic ? ENEMY_STATE.WALKING : choose(ENEMY_STATE.STANDING, ENEMY_STATE.WALKING));
}

PAUSE_CHECK;

if (alttp_logic)
  popo_step_alttp();

if (alttp_visuals)
  popo_update_image();

/// @description obj_enemy_crab Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.WALKING);
}

PAUSE_CHECK;

if (alttp_logic)
  crab_step_alttp();

if (alttp_visuals)
  crab_update_image();

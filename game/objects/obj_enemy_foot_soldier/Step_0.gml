/// @description obj_enemy_foot_soldier Step Event

event_inherited();

if (knock_back_done) {
  enemy_update_state(ENEMY_STATE.STANDING);
}

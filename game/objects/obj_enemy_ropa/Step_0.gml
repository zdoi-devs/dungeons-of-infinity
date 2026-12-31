/// @description obj_enemy_ropa Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.STANDING);
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.JUMPING:
    if (jump_landed) {
      enemy_update_state(ENEMY_STATE.STANDING);
      layer = walking_layer;
    }
    break;
}

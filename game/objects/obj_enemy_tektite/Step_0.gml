/// @description obj_enemy_tektite Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.STANDING);
  alarm[0] = 30;
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.JUMPING:

    if (jump_landed) {
      hops--;

      if (hops <= 0) {
        enemy_update_state(ENEMY_STATE.STANDING);
      } else {
        vz = 2;
      }

      layer = walking_layer;
    }
    break;
}

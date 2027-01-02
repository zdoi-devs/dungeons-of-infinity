/// @description obj_enemy_geldman Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.WALKING);
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.IDLE:
    if (allow_spawn && distance_to_object(obj_link) <= 32 && !obj_link.cape) {
      enemy_update_state(ENEMY_STATE.WAKE);
    }
    break;

  case ENEMY_STATE.WAKE:

    break;

  case ENEMY_STATE.JUMPING:
    if (image_index >= 0.8) {
      enemy_update_state(ENEMY_STATE.WALKING);
    }

  case ENEMY_STATE.WALKING:

    if (wall_collide_x)
      enemy_update_state(ENEMY_STATE.SLEEP);
    if (wall_collide_y)
      enemy_update_state(ENEMY_STATE.SLEEP);

    break;

  case ENEMY_STATE.SLEEP:
    if (image_index >= 3.6) {
      enemy_update_state(ENEMY_STATE.IDLE);
    }
    break;
}

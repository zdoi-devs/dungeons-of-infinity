/// @description obj_enemy_delavant Step Event

event_inherited();

if (knock_back_done || stun_done) {
  enemy_update_state(ENEMY_STATE.SHOOTING);
}

if (instance_exists(dirt_inst)) {
  dirt_inst.state = state;
}

PAUSE_CHECK;

switch (state) {
  case ENEMY_STATE.IDLE:
    if (allow_spawn && distance_to_object(obj_link) <= 48) {
      dirt_inst = instance_create_layer(x, y, layer, obj_delavant_dirt);
      dirt_inst.depth = depth + 5;
      alarm[0] = 80;
      allow_spawn = false;
    }
    break;

  case ENEMY_STATE.WAKE:
    if (image_index >= image_number - 0.1) {
      enemy_update_state(ENEMY_STATE.SHOOTING);
    }
    break;

  case ENEMY_STATE.SHOOTING:

    break;

  case ENEMY_STATE.SLEEP:
    if (image_index <= 0.1) {
      image_index = 0;
      is_visible = false;
    }
    if (dirt_inst.image_index <= 0.1) {
      instance_destroy(dirt_inst);
      enemy_update_state(ENEMY_STATE.IDLE);
    }

    break;

  case ENEMY_STATE.FROZEN:
  case ENEMY_STATE.ON_FIRE:
  case ENEMY_STATE.STONE:
    dirt_inst.image_speed = 0;
    break;
}

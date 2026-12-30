/// @description obj_delavant_dirt Step Event

switch (state) {
  case ENEMY_STATE.WAKE:
    sprite_index = spr_delavant_dirt_reveal;
    image_speed = 1;
    break;

  case ENEMY_STATE.SHOOTING:
    sprite_index = spr_delavant_dirt;
    image_speed = 1;
    break;

  case ENEMY_STATE.SLEEP:
    sprite_index = spr_delavant_dirt_reveal;
    image_speed = -1;
    break;

  case ENEMY_STATE.FROZEN:
  case ENEMY_STATE.ON_FIRE:
  case ENEMY_STATE.STONE:
    image_speed = 0;
    break;
}

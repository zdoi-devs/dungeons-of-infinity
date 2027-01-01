/// @description obj_enemy_bari Create Event - Bari, which gives off electric shocks

event_inherited();

size = ENEMY_SIZE.SMALL;

Type = (global.level.Index == DUNGEON_LEVEL.AGHANIM1 ? 1 : 0);

switch (Type) {
  case 0: // blue
    enemy_set_energy(3);
    attack = 1.25;
    travel_speed = 0.25;
    break;
  case 1: // red
    enemy_set_energy(5);
    attack = 2.25;
    travel_speed = 0.65;
    break;
}

light_index = lighting_create_light(room_index, x, y, 0.8, [0.8, 0.8, 0.8], false);

z = 8;
obj_set_y(y_base);

// Whether it moves like in A Link to the Past. Changing the option only affects the next ones that appear
is_alttp = global.alttp_baris;
if (is_alttp) {
  angle = 12; // Up
  turn_dir = 1;
  frame = irandom(BARI_TURN_DELAY - 1);
  obj_set_image_speed(BARI_IMAGE_SPEED);
} else {
  bari_update_dir(irandom(360), choose(-1, 1));
}

enemy_update_state(ENEMY_STATE.WALKING);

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

// What is like in A Link to the Past. Changing the logic option only affects the next ones that appear, while
// alttp_enemies_update_visuals() keeps the other one up to date
alttp_visuals = global.alttp_enemies[ALTTP_ENEMY.BARIS].visuals;
alttp_logic = global.alttp_enemies[ALTTP_ENEMY.BARIS].logic;
if (alttp_visuals)
  obj_set_image_speed(BARI_IMAGE_SPEED);
if (alttp_logic) {
  angle = 12; // Up
  turn_dir = 1;
  frame = irandom(BARI_TURN_DELAY - 1);
} else {
  bari_update_dir(irandom(360), choose(-1, 1));
}

enemy_update_state(ENEMY_STATE.WALKING);

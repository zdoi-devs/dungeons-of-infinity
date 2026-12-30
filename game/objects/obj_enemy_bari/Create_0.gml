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

bari_update_dir(irandom(360), choose(-1, 1));

enemy_update_state(ENEMY_STATE.WALKING);

/// @description obj_enemy_wizzrobe Create Event - Wizzrobe, a wizard that appears, shoots and vanishes

event_inherited();

size = ENEMY_SIZE.MEDIUM;

is_visible = false;

spawn_delay = 40;
sleep_delay = 60;

check_for_water = true;
in_water_spr_y_offset = -2;

switch (global.level.Index) {
  default:
  case DUNGEON_LEVEL.WATER_TEMPLE:
    Type = 1;
    enemy_set_energy(4);
    attack = 2.5;
    break;

  case DUNGEON_LEVEL.AGHANIM1:
    Type = 0;
    enemy_set_energy(5);
    attack = 3;
    break;
}

enemy_update_state(ENEMY_STATE.IDLE);

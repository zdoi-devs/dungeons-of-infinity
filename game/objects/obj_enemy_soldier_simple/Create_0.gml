/// @description obj_enemy_soldier_simple Create Event - Soldier that patrols and chases Link

event_inherited();

dir = random_dir();

size = ENEMY_SIZE.MEDIUM;

switch (global.level.Index) {
  case DUNGEON_LEVEL.CASTLE:
    head_index = SOLDIER_HEAD.NORMAL;
    color_index = SOLDIER_COLOR.GREEN;
    enemy_set_energy(1);
    attack = 0.5;
    break;
  case DUNGEON_LEVEL.CASTLE_BASEMENT:
    head_index = SOLDIER_HEAD.NORMAL;
    color_index = SOLDIER_COLOR.BLUE;
    enemy_set_energy(1);
    attack = 0.5;
    break;
  case DUNGEON_LEVEL.CASTLE_JAILS:
    head_index = SOLDIER_HEAD.NORMAL;
    color_index = SOLDIER_COLOR.GREY;
    enemy_set_energy(2);
    attack = 0.5;
    break;
}

head_dir = dir;
head_spr = noone;
head_x = x;

walk_speed = 0.5;
run_speed = 1;

enemy_update_state(ENEMY_STATE.WALKING);


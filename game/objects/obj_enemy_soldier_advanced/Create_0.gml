/// @description obj_enemy_soldier_advanced Create Event - Soldier with a bow, spear or similar weapon

event_inherited();

switch (global.level.Index) {
  case DUNGEON_LEVEL.CASTLE:
    size = ENEMY_SIZE.MEDIUM;
    color_index = SOLDIER_COLOR.GREEN;
    head_index = SOLDIER_HEAD.NORMAL;
    weapon = SOLDIER_WEAPON.SWORD;
    enemy_set_energy(2);
    attack = 0.5;
    break;
  case DUNGEON_LEVEL.CASTLE_BASEMENT:
    size = ENEMY_SIZE.MEDIUM;
    color_index = SOLDIER_COLOR.BLUE;
    head_index = SOLDIER_HEAD.NORMAL;
    weapon = SOLDIER_WEAPON.SWORD;
    enemy_set_energy(2);
    attack = 0.5;
    break;
  case DUNGEON_LEVEL.CASTLE_JAILS:
    size = ENEMY_SIZE.LARGE;
    color_index = SOLDIER_COLOR.GREY;
    head_index = SOLDIER_HEAD.KNIGHT;
    weapon = SOLDIER_WEAPON.SPEAR;
    enemy_set_energy(3);
    attack = 0.75;
    break;
  case DUNGEON_LEVEL.CATACOMBS:
    size = ENEMY_SIZE.LARGE;
    color_index = SOLDIER_COLOR.GREY;
    head_index = SOLDIER_HEAD.SKULL;
    weapon = SOLDIER_WEAPON.STICK;
    enemy_set_energy(3);
    attack = 0.75;
    break;
  case DUNGEON_LEVEL.WATER_TEMPLE:
    size = ENEMY_SIZE.LARGE;
    color_index = SOLDIER_COLOR.BLUE;
    head_index = SOLDIER_HEAD.DRAGON;
    weapon = SOLDIER_WEAPON.FORK;
    enemy_set_energy(6);
    attack = 1.75;
    break;
  case DUNGEON_LEVEL.AGHANIM1:
    size = ENEMY_SIZE.LARGE;
    color_index = SOLDIER_COLOR.RED;
    weapon = SOLDIER_WEAPON.SWORD;
    head_index = choose(SOLDIER_HEAD.PIG, SOLDIER_HEAD.PIG2, SOLDIER_HEAD.DEMON);
    break;
}

dir = random_dir();

walk_speed = 0.5;
run_speed = 1;

head_dir = dir;
head_spr = noone;
standing_turn_head_dir = 1;
standin_head_turn_delay = 30;
standing_head_checks = 6;

weapon_inst = instance_create_layer(x, y, layer, obj_soldier_weapon);
weapon_inst.soldier_inst = id;
weapon_inst.floor_level = floor_level;

strafe = false;
strafe_dir = DIR_LEFT;
strafe_time = 60;

sight = true; // After chasing expires, turn off sight for a second
sight_dist = 100;
sight_offset = 10;

link_hit_sword = false;

play_run_sound = true;

check_for_water = true;
in_water_spr_y_offset = -3;

setup = true;

save_variables = ["head_index", "weapon", "attack"];

enemy_update_state(ENEMY_STATE.WALKING);

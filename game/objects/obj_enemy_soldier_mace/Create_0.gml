/// @description obj_enemy_soldier_mace Create Event - Soldier swinging a ball and chain

event_inherited();

switch (global.level.Index) {
  case DUNGEON_LEVEL.CASTLE_JAILS:
    color_index = SOLDIER_COLOR.GREY;
    head_index = SOLDIER_HEAD.KNIGHT;
    enemy_set_energy(4);
    attack = 1;
    break;
  case DUNGEON_LEVEL.AGHANIM1:
    color_index = SOLDIER_COLOR.GOLD;
    head_index = SOLDIER_HEAD.WARRIOR;
    enemy_set_energy(9);
    attack = 3.25;
    break;
}

size = ENEMY_SIZE.LARGE;

dir = random_dir();

walk_speed = 0.75;

head_dir = dir;
head_spr = noone;

weapon_inst = instance_create_layer(x, y, layer, obj_soldier_weapon_mace);
weapon_inst.soldier_inst = id;
weapon_inst.depth = depth - 1;
weapon_inst.floor_level = floor_level;
weapon_inst.floor_level_str = get_floor_level_string(floor_level);
weapon_inst.idle_layer = layer_get_id("ObjsHigher_" + weapon_inst.floor_level_str);

strafe = false;
strafe_dir = DIR_LEFT;
strafe_time = 120;

spin_allowed = true;
spin_start_dist = 30;

idle_delay = 24;

link_not_visible_dist = 80;

check_for_water = true;

enemy_update_state(ENEMY_STATE.STANDING);

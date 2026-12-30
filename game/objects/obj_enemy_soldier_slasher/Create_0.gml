/// @description obj_enemy_soldier_slasher Create Event - Soldier that charges with its sword

event_inherited();

color_index = irandom(4);
head_index = irandom(3);
weapon = SOLDIER_WEAPON.SWORD;

size = ENEMY_SIZE.LARGE;

dir = random_dir();

run_speed = 1.1;

head_dir = dir;
head_spr = noone;

weapon_inst = instance_create_layer(x, y, layer, obj_soldier_weapon);
weapon_inst.soldier_inst = self;
weapon_inst.floor_level = floor_level;

strafe = false;
strafe_dir = DIR_LEFT;
strafe_time = 60;

link_hit_sword = false;

play_run_sound = true;

save_variables = ["color_index", "head_index"];

enemy_update_state(ENEMY_STATE.RUNNING);

/// @description obj_enemy_skeleton Create Event - Skeleton, which jumps away and throws bones

event_inherited();

size = ENEMY_SIZE.MEDIUM;

walk_speed = 1;
jump_speed = 2.5;
knock_back_v = jump_speed + 0.25;
gravity_amount = -0.175;
knock_back_time_len = 24;
knock_back_ignore_z_rule = true;
Type = flip_coin_bin();

dir = random_dir();
next_dir = dir;
head_dir = dir;
shoot = false;

walking_layer = layer;

save_variables = ["Type"];

enemy_update_state(choose(ENEMY_STATE.STANDING, ENEMY_STATE.WALKING));

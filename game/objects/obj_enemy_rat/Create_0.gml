/// @description obj_enemy_rat Create Event - Rat

event_inherited(); // parent: obj_enemy

size = ENEMY_SIZE.TINY;

walk_speed = 1.5;

check_for_water = true;
in_water_spr_y_offset = 2;

dir = random_dir();
enemy_update_state(choose(ENEMY_STATE.STANDING, ENEMY_STATE.WALKING, ENEMY_STATE.WALKING));

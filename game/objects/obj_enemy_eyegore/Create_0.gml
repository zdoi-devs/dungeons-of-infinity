/// @description obj_enemy_eyegore Create Event - Eyegore, which is only weak while its eye is open

event_inherited();

size = ENEMY_SIZE.LARGE;

walk_speed = 1;

check_for_water = true;
in_water_spr_y_offset = -4;

dir = DIR_DOWN;
dir_time = 30;

idle_delay = false;
enemy_update_state(ENEMY_STATE.IDLE);
image_speed = 0;

save_variables = ["Type"];

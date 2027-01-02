/// @description obj_enemy_hinox Create Event - Hinox, which throws bombs

event_inherited();

size = ENEMY_SIZE.LARGE;

walk_speed = 0.5;
run_speed = 1;

check_for_water = true;
in_water_spr_w = sprite_width - 8;
in_water_spr_y_offset = -4;

enemy_update_state(ENEMY_STATE.WALKING);

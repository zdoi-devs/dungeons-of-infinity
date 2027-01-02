/// @description obj_enemy_geldman Create Event - Geldman, which rises out of the sand

event_inherited();

size = ENEMY_SIZE.LARGE;

travel_speed = 1.25;
start_x = x;
start_y = y;
allow_spawn = false;
enemy_update_state(ENEMY_STATE.IDLE);

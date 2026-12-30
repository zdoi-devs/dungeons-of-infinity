/// @description obj_enemy_leever Create Event - Leever, which burrows through the sand

event_inherited();

size = ENEMY_SIZE.SMALL;

color = flip_coin_bin();
travel_speed = 0.5 + (color * 0.25);

initial_wake_done = false;

enemy_update_state(ENEMY_STATE.IDLE);
alarm[0] = irandom_range(45, 180);

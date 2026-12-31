/// @description obj_enemy_moving_spike_block Create Event - Spike block that slides between walls

event_inherited();

floor_level_str = get_floor_level_string(floor_level);

travel_speed = 2.5;
wall_collide_bounce = true;

enemy_update_state(ENEMY_STATE.WALKING);

setup = true;

save_variables = ["W", "H"];

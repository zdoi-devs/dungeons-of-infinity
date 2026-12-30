/// @description obj_enemy_hover Create Event - Hover, which skates over water

event_inherited();

size = ENEMY_SIZE.TINY;

speed_initial = 2;
facing_dir = choose(-1, 1);
slowdown_speed = 0;
tmid = floor_level == UPPER ? global.tmid_water_upper : global.tmid_water_lower;

enemy_update_state(ENEMY_STATE.STANDING);

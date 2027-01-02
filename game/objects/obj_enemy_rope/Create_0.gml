/// @description obj_enemy_rope Create Event - Rope, a snake that charges at Link

event_inherited(); // parent: obj_enemy

size = ENEMY_SIZE.TINY;
walk_speed = 0.75;
run_speed = 1.25;

check_for_water = true;

enemy_update_state(choose(ENEMY_STATE.WALKING, ENEMY_STATE.RUNNING));

/// @description obj_enemy_wallmaster Alarm 2 Event - Start moving after spawning

enemy_update_state(ENEMY_STATE.WALKING);
spawn_wait = false;
vy = lengthdir_y(travel_speed, dir_init);

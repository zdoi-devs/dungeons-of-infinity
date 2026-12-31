/// @description obj_enemy_goriya Create Event - Goriya, which copies Link's movement

event_inherited();

size = ENEMY_SIZE.LARGE;

Type = flip_coin_bin();

travel_speed = 1;

enemy_update_state(choose(ENEMY_STATE.STANDING, ENEMY_STATE.WALKING, ENEMY_STATE.WALKING));

link_pull_vx = 0;
link_pull_vy = 0;

open_mouth = false;

can_shoot = true;

sight_dist = 196;
sight_offset = 2;

save_variables = ["Type"];

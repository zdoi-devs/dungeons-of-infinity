/// @description obj_enemy_goriya Create Event - Goriya, which copies Link's movement

event_inherited();

size = ENEMY_SIZE.LARGE;

Type = flip_coin_bin();

travel_speed = 1;

// What is like in A Link to the Past. Changing the option only affects the next ones that appear
alttp_logic = global.alttp_enemies[ALTTP_ENEMY.MIMICS].logic;

enemy_update_state(alttp_logic ? ENEMY_STATE.WALKING : choose(ENEMY_STATE.STANDING, ENEMY_STATE.WALKING, ENEMY_STATE.WALKING));

link_pull_vx = 0;
link_pull_vy = 0;

open_mouth = false;

can_shoot = true;

// With the option: how many frames the red one has walked while it could see Link
aim_frames = 0;

sight_dist = 196;
sight_offset = 2;

save_variables = ["Type"];

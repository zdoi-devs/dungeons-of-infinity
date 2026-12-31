/// @description obj_enemy_rolling_spike Create Event - Spiked roller that moves back and forth

event_inherited();

travel_speed = 1;
W = 12;
H = 12;
wall_collide_bounce = true;
dir = HORIZONTAL;

mask_sprite = noone;

initial_vx = 0;
initial_vy = 0;

save_variables = ["sprite_index", "W", "H", "vx", "vy", "initial_vx", "initial_vy", "dir"];

setup = true;

enemy_update_state(ENEMY_STATE.WALKING);

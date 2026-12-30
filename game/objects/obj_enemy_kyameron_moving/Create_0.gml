/// @description obj_enemy_kyameron_moving Create Event - Kyameron bouncing through the room

event_inherited();

travel_speed = 1.5;
vx = choose(-1, 1) * travel_speed;
vy = choose(-1, 1) * travel_speed;
wall_collide_bounce = true;
tmid = floor_level == UPPER ? global.tmid_water_upper : global.tmid_water_lower;
timeout = false;
parent_inst = noone;
sparkle_delay = 8;
hit_play_sound = false;
alarm[1] = sparkle_delay;
enemy_update_state(ENEMY_STATE.WALKING);

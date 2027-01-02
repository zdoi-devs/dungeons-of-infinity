/// @description obj_red_ball_tail Create Event - Fading trail behind a red ball

event_inherited();

light_index = lighting_create_light(room_index, x, y, 0.25, [0.7, 0.0, 0.0]);

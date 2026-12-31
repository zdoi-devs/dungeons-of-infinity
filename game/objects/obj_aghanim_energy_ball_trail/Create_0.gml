/// @description obj_aghanim_energy_ball_trail Create Event - Fading trail behind Aghanim's energy ball

event_inherited();

light_index = lighting_create_light(room_index, x, y, 0.6, [0.7, 0.4, 0.1]);

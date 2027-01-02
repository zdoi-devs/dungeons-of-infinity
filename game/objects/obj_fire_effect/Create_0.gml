/// @description obj_fire_effect Create Event - Burning flame

event_inherited();

light_index = lighting_create_light(room_index, x, y - 6, 0.55, [0.7, 0.3, 0.1]);
alarm[0] = 3;

can_pause = true;

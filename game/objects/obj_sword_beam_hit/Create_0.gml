/// @description obj_sword_beam_hit Create Event - Flash where a sword beam hits

event_inherited();

light_start_strength = 1.75;
light_index = lighting_create_light(room_index, x, y, light_start_strength, [0.7, 0.4, 0.1]);

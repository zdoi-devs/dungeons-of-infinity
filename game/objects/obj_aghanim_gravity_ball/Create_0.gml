/// @description obj_aghanim_gravity_ball Create Event - Ball that pulls Link towards it

event_inherited();

floor_level = UPPER;

enemy = true;
link_touch_destroy = false;

damage = 3;

hit_v = 3;
hit_time = 12;

init = false;

sound = audio_play_sound(snd_aghanim_gravity_ball, 1, true);
sound_paused = false;

light_index1 = lighting_create_light(room_index, x, y, 1.2, [1.3, 0.9, 0.5]);
light_index2 = lighting_create_light(room_index, x - 10, y + 26, 0.6, [1.0, 0.6, 0.3]);
light_index3 = lighting_create_light(room_index, x + 10, y + 26, 0.6, [1.0, 0.6, 0.3]);

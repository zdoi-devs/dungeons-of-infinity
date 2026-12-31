/// @description obj_boss_lanmola_dirt2 Create Event - Moving dirt where a Lanmola is about to come up

floor_level = get_floor_level_id(x, y);

section_index = 0;
obj_set_image_speed(image_speed);
sound = audio_play_sound(snd_quake, 1, false);
sound_paused = false;
alarm[0] = 60;

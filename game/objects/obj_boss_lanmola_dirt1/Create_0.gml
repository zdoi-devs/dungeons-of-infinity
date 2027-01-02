/// @description obj_boss_lanmola_dirt1 Create Event - Dirt thrown up where a Lanmola goes underground

floor_level = get_floor_level_id(x, y);

section_index = 0;
obj_set_image_speed(image_speed);
sound = sound_play(SND_QUAKE);
sound_paused = false;

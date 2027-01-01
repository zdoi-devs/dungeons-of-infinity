/// @description obj_boss_lanmola_dirt1 Create Event - Dirt thrown up where a Lanmola goes underground

floor_level = get_floor_level_id(x, y);

section_index = 0;
obj_set_image_speed(image_speed);
is_alttp = obj_boss_lanmola_c.is_alttp;
timer = 0;
sound = sound_play(is_alttp ? SND_ARMOS_WAKE : SND_QUAKE);
sound_paused = false;

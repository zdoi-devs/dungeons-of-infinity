/// @description obj_boss_lanmola_dirt2 Create Event - Moving dirt where a Lanmola is about to come up

floor_level = get_floor_level_id(x, y);

section_index = 0;
obj_set_image_speed(image_speed);
is_alttp = obj_boss_lanmola_c.is_alttp;
sound = is_alttp ? noone : sound_play(SND_QUAKE); // obj_boss_lanmola_dirt1 passes on the one of ALttP
sound_paused = false;
alarm[0] = is_alttp ? LANMOLA_DIRT_MOVE_TIME : 60;

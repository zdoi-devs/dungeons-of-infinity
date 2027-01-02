/// @description obj_boss_lanmola_dirt2 Create Event - Moving dirt where a Lanmola is about to come up

floor_level = get_floor_level_id(x, y);

section_index = 0;
obj_set_image_speed(image_speed);
alttp_visuals = obj_boss_lanmola_c.alttp_visuals;
sound = alttp_visuals ? noone : sound_play(SND_QUAKE); // obj_boss_lanmola_dirt1 passes on the one of ALttP
sound_paused = false;
alarm[0] = obj_boss_lanmola_c.alttp_logic ? LANMOLA_DIRT_MOVE_TIME : 60;

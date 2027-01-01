/// @description obj_boss_lanmola_dirt1 Create Event - Dirt thrown up where a Lanmola goes underground

floor_level = get_floor_level_id(x, y);

section_index = 0;
obj_set_image_speed(image_speed);
alttp_visuals = obj_boss_lanmola_c.alttp_visuals;
alttp_logic = obj_boss_lanmola_c.alttp_logic;
timer = 0;

// How long it rises, and how long each image is shown. In A Link to the Past, the last image is shorter
rise_time = LANMOLA_DIRT_RISE_TIME;
if (!alttp_logic)
  rise_time = image_number * game_get_speed(gamespeed_fps) / sprite_get_speed(sprite_index);
image_time = rise_time / image_number;
if (alttp_visuals)
  image_time = rise_time * LANMOLA_DIRT_RISE_FRAME_TIME / LANMOLA_DIRT_RISE_TIME;

sound = sound_play(alttp_visuals ? SND_ARMOS_WAKE : SND_QUAKE);
sound_paused = false;

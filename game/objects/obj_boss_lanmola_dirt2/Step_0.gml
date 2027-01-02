/// @description obj_boss_lanmola_dirt2 Step Event

sound_paused = obj_pause_sound(sound, sound_paused);

PAUSE_OBJ;

if (alttp_visuals)
  image_index = (alarm[0] div LANMOLA_DIRT_MOVE_FRAME_TIME) mod 2;

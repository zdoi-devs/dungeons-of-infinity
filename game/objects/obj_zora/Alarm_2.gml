/// @description obj_zora Alarm 2 Event - Emerge from the water

zora_splash();

sprite_index = spr_zora;
emerged = true;
obj_camera.alarm[0] = 1;
sound_stop(SND_QUAKE);

alarm[3] = 80;

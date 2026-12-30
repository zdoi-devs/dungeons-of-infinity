/// @description obj_cape Create Event - Magic cape while Link is wearing it

instance_create_layer(obj_link.x, obj_link.y - 8, "ObjsHighest", obj_poof_no_sound);
audio_play_sound(snd_cape_on, 1, false);
obj_link.cape = true;
magic_delay = 30;
alarm[0] = 1;

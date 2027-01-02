/// @description obj_cape Create Event - Magic cape while Link is wearing it

instance_create_layer(obj_link.x, obj_link.y - 8, "ObjsHighest", obj_poof_no_sound);
sound_play(SND_CAPE_ON);
obj_link.cape = true;
magic_delay = 30;
alarm[0] = 1;

/// @description obj_cape Destroy Event

instance_create_layer(obj_link.x, obj_link.y - 8, "ObjsHighest", obj_poof_no_sound);
obj_link.cape = false;
sound_play(SND_CAPE_OFF);

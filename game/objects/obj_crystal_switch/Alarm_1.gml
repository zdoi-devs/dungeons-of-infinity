/// @description obj_crystal_switch Alarm 1 Event - Sparkle

instance_create_layer(x - 6 + irandom(12), y - 14 + irandom(6), "ObjsHigher_" + floor_level_str, obj_sparkle);
alarm[1] = sparkle_delay;

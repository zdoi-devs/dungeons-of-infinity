/// @description obj_item_kinstone_main Alarm 2 Event - Sparkles

var _inst = instance_create_layer(base_x + irandom_range(-12, 4), sprite_y + irandom_range(-12, 0), "ObjsHigher_Upper", obj_sparkle);
_inst.depth = depth - 10;
alarm[2] = 12;

/// @description obj_aghanim_energy_ball Alarm 0 Event - Create Trail

var _trail_inst = instance_create_layer(x, y, layer, obj_aghanim_energy_ball_trail);
_trail_inst.image_index = 1;
_trail_inst.depth = depth + 5;
alarm[0] = trail_delay;

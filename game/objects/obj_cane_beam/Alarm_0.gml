/// @description obj_cane_beam Alarm 0 Event - Create new tail

// Feather disable GM2064

instance_create_layer(x, y_base, layer, obj_cane_beam_tail, { Index: Index, floor_level: floor_level });
alarm[0] = tail_delay;

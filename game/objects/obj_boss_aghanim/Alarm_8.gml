/// @description obj_boss_aghanim Alarm 8 Event - Large explosion

// Feather disable GM2064
instance_create_layer(x, y + 4, effect_layer(UPPER), obj_explosion_large, { floor_level: floor_level });
alarm[9] = take_items_explosion_delay;

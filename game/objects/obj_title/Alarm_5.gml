/// @description obj_title Alarm 5 Event - Next sparkle

instance_create_layer(_sparkle_pos_x[sparkle_index], _sparkle_pos_y[sparkle_index], "Sparkles", obj_title_sparkle);
sparkle_index = (sparkle_index + 1) mod 4;
alarm[5] = sparkle_delay;

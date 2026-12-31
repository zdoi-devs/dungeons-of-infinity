/// @description obj_item_fairy Create Event - Fairy that flies around until Link catches it

event_inherited();

floor_level = UPPER_LOWER;

layer = global.layer_id_objs_highest;

get_sound = snd_item_get;

z = 8;
z_min = 2;
z_max = 16;

obj_set_y(y_base);

travel_speed = 0.25;
alarm[0] = 30;
z_speed = 0.2;

last_image_speed = image_speed;

setup = true;

fairy_new_dir();

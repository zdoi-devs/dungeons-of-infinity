/// @description obj_enemy_gibdo Alarm 1 Event - Change Dir

var _new_dir = (obj_link.cape ? random_dir() : dir_face_link());
gibdo_update_dir(_new_dir);
obj_set_image_speed(1);
alarm[0] = irandom_range(60, 150);

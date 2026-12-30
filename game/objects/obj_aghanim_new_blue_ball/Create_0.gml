/// @description obj_aghanim_new_blue_ball Create Event - Blue ball Aghanim shoots at Link

event_inherited();

outside_room_destroy = false;
outside_camera_destroy = true;

destroy_animation = true;

enemy = true;

damage = 1;

hit_v = 3;
hit_time = 14;

light_index = lighting_create_light(room_index, x, y, 0.65, [0.5, 1.1, 1.6]);

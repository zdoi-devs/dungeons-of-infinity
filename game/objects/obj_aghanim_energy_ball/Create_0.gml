/// @description obj_aghanim_energy_ball Create Event - Energy ball Aghanim shoots, which Link can hit back

event_inherited();

outside_room_destroy = false;
outside_camera_destroy = true;

destroy_animation = true;

enemy = true;

damage = 1.5;

hit_v = 4;
hit_time = 16;

trail_delay = 2;

obj_set_image_speed(0);

light_index = lighting_create_light(room_index, x, y, 0.65, [1.0, 0.6, 0.3]);

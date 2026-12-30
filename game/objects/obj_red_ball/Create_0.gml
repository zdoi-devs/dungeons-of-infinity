/// @description obj_red_ball Create Event - Red ball shot by an enemy

event_inherited();

enemy = true;

damage = 1.75;

obj_set_y(y);

light_index = lighting_create_light(room_index, x, y_base, 0.25, [0.7, 0.0, 0.0]);

tail_delay = 4;
alarm[0] = tail_delay;

/// @description obj_enemy_fireball Create Event - Fireball shot by an enemy

event_inherited();

enemy = true;

obj_set_y(y);

travel_speed = 1.5;

damage = 1.5;

light_index = lighting_create_light(room_index, x, y_base, 0.5, [0.7, 0.3, 0.1]);

/// @description obj_beam Create Event - Beam shot by an enemy

event_inherited();

enemy = true;

travel_speed = 2;

light_index = lighting_create_light(room_index, x, y, 0.5, [0.7, 0.7, 0.7]);

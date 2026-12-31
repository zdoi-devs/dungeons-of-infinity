/// @description obj_enemy_fireball2 Create Event - Large fireball shot by an enemy

event_inherited();

enemy = true;

obj_set_y(y);

travel_speed = 2.5;

damage = 2.5;

rot = 0;

light_index = lighting_create_light(room_index, x, y, 0.65, [1.2, 0.6, 0.2]);

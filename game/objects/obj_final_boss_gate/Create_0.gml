/// @description obj_final_boss_gate Create Event - Beam that blocks the way to the final boss

room_index = dungeon_get_room_index(x, y);
floor_level = get_floor_level_id(x, y);

frame = 0;
beam_x = x + 4;
beam_y = y - 16;
beam2_x = x + 50;
pole_dist = 69;
bat_x = x + (pole_dist / 2);
destroyed_init = false;
destroyed = false;
show_beam = true;

light_radius[0] = 1.0;
light_radius[1] = 1.05;
light_radius[2] = 1.1;
light_radius[3] = 1.15;
light_radius[4] = 1.2;
light_radius[5] = 1.25;
light_index = lighting_create_light(room_index, bat_x, y - 9, light_radius[0], [1.2, 1.2, 0.8]);

/// @description obj_rod_beam Create Event - Beam fired by a rod

event_inherited();

floor_level = obj_link.floor_level;
floor_level_str = get_floor_level_string(floor_level);

obj_set_y(y);

travel_speed = 4;

tail_delay = 4;
alarm[0] = tail_delay;

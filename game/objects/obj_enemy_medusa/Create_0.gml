/// @description obj_enemy_medusa Create Event - Medusa statue that shoots at Link

event_inherited();

visible = true;

shoot_x = x;
shoot_y = y + 2;
shoot_delay = 120;
alarm[0] = shoot_delay;

floor_level_str = get_floor_level_string(floor_level);

wall_init = true;
wall_inst = noone;

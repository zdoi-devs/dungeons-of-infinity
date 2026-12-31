/// @description obj_crystal_switch Create Event - Crystal that swaps the raised switch blocks

event_inherited();

floor_level_str = get_floor_level_string(floor_level);

sparkle_delay = 24;
alarm[1] = sparkle_delay;

hit = false;
hit_pause = false;

light_id = -1;

wall_inst = noone;

is_switch_crystal = false;

red_color = [1.2, 0.4, 0.4];
blue_color = [0.5, 0.5, 1.3];

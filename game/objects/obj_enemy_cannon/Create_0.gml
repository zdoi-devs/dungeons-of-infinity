/// @description obj_enemy_cannon Create Event - Cannon that shoots when Link swings his sword or dashes

event_inherited();

visible = true;

shoot_ready = true;
shoot_timer = 0; // Frames until it can shoot again while Link runs

floor_level_str = get_floor_level_string(floor_level);

wall_init = true;
wall_inst = noone;

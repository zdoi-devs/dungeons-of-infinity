/// @description obj_enemy_cannon Create Event - Cannon that shoots when Link swings his sword or dashes

event_inherited();

visible = true;

shoot_ready = true;
shoot_timer = 0; // Frames until it can shoot again while Link runs

// What is like in A Link to the Past. Changing the options only affects the next ones that appear
alttp_logic = global.alttp_enemies[ALTTP_ENEMY.CANNONS].logic;

floor_level_str = get_floor_level_string(floor_level);

wall_init = true;
wall_inst = noone;

/// @description obj_enemy_delavant Create Event - Delavant, which surfaces to shoot at Link

event_inherited();

floor_level_str = get_floor_level_string(floor_level);

size = ENEMY_SIZE.LARGE;

Index = choose(0, 1);

allow_spawn = false;

knock_back_enabled = false;

dirt_inst = noone;

shoot_delay = 60;

shoot_counter = 0;

is_visible = false;

save_variables = ["Index"];

enemy_update_state(ENEMY_STATE.IDLE);

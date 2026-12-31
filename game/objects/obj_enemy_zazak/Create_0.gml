/// @description obj_enemy_zazak Create Event - Zazak, which walks and shoots fire

event_inherited();

size = ENEMY_SIZE.LARGE;

dir = random_dir();
head_dir = dir;

standing_turn_head_dir = 1;
standin_head_turn_delay = 30;
sight_dist = 100;
sight_offset = 10;
travel_speed = 0.75;
can_shoot = true;

check_for_water = true;
in_water_spr_y_offset = -4;

enemy_update_state(ENEMY_STATE.WALKING);

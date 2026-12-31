/// @description obj_enemy_crab Create Event - Crab that runs sideways

event_inherited();

size = ENEMY_SIZE.MEDIUM;

travel_speed = 0.5;
wall_collide_bounce = true;

check_for_water = true;
in_water_spr_w = sprite_width - 4;

enemy_update_state(ENEMY_STATE.WALKING);

/// @description obj_enemy_hardhat_beetle Create Event - Hardhat Beetle, which pushes Link away

event_inherited();

size = ENEMY_SIZE.MEDIUM;

travel_speed = 0.5;

check_for_water = true;
in_water_spr_w = sprite_width + 4;

enemy_update_state(ENEMY_STATE.WALKING);

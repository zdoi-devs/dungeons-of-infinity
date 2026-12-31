/// @description obj_enemy_helmasaur Create Event - Helmasaur, which is protected by its mask

event_inherited();

size = ENEMY_SIZE.SMALL;

travel_speed = 1;
angle = 0;
charge_angle = 0;
rotate_speed = 3;
change_dir_delay_min = 10;
change_dir_delay_max = 40;
pushback_time_len = 15;

update_facing_sprite_delay_min = 5;
update_facing_sprite_delay_max = 10;
alarm[2] = irandom_range(15, 60);
enemy_update_state(ENEMY_STATE.STANDING);
helmasaur_update_dir();

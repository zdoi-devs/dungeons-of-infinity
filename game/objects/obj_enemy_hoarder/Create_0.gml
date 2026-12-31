/// @description obj_enemy_hoarder Create Event - Hoarder, which hides under a bush

event_inherited();

size = ENEMY_SIZE.TINY;

normal_speed = 0.8;
angry_speed = normal_speed + 0.25;
travel_speed = normal_speed;
angle = irandom(360);
charge_angle = angle;
rotate_speed = 5;
change_dir_delay_min = 10;
change_dir_delay_max = 30;

enemy_update_state(ENEMY_STATE.WALKING);

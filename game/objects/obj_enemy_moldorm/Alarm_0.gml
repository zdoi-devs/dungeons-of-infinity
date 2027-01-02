/// @description obj_enemy_moldorm Alarm 0 Event - Change Dir

dir_v = dir_v != 0 ? choose(-dir_v, 0) : choose(-1, 1);
alarm[0] = irandom_range(20, 40);

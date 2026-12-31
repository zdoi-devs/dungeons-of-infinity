/// @description obj_boss_moldorm Alarm 1 Event - Change Dir

dir_v = (dir_v == 0 ? choose(-1, 1) : choose(-dir_v, 0));
alarm[1] = irandom_range(20, 60);

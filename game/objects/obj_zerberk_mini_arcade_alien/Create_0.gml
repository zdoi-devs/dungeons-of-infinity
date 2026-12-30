/// @description obj_zerberk_mini_arcade_alien Create Event - Parent of the aliens of the arcade inside Zerberk

fly_time_x = 0;
fly_time_y = 0;
spawned = false;

vx = 0;
vy = 2;
clamp_buffer = 5;

pattern = random_range(1, 6);
game_over = false;

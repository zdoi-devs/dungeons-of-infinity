/// @description obj_leaf_outside Create Event - Leaf blown by the storm in the intro

min_angle = 220;
max_angle = 260;
travel_speed = random_range(3, 5);
angle = random_range(min_angle, max_angle);
vx = lengthdir_x(travel_speed, angle);
vy = lengthdir_y(travel_speed, angle);

flip_x = choose(-1, 1);
flip_y = choose(-1, 1);
rot = choose(0, 90, 180, 270);

always_rotate = false;
always_rotate_dir = choose(-1, 1);
always_rotate_degrees = irandom_range(340, 380);
alarm[0] = irandom_range(30, 180);

/// @description obj_leaf_inside Create Event - Leaf blown through the open door in the intro

travel_speed = random_range(2.5, 4.25);
angle = random_range(75, 105);
vx = lengthdir_x(travel_speed, angle);
vy = lengthdir_y(travel_speed, angle);
vz = random(2);
z = random(10);
obj_set_y(y);

flip_x = choose(-1, 1);
flip_y = choose(-1, 1);
rot = choose(0, 90, 180, 270);

always_rotate = false;
always_rotate_dir = choose(-1, 1);
if (chance_roll(0.5))
  alarm[0] = irandom_range(15, 30);

stop = false;

/// @description obj_zora_splash Create Event - Splash of Zora

event_inherited();

var _speed = random_range(0.3, 0.4);
y_base = y;
vx = lengthdir_x(_speed, angle);
vy = lengthdir_y(_speed, angle);
vz = random_range(2.5, 3);
z = 0;
g = -0.15;

state = 0;

/// @description obj_bone Create Event - Bone thrown by a skeleton

event_inherited();

enemy = true;
travel_speed = 2.5;
z = 8;
var _d = point_direction(x, y, obj_link.x, obj_link.y - 6);
vx = lengthdir_x(travel_speed, _d);
vy = lengthdir_y(travel_speed, _d);
destroyed = false;

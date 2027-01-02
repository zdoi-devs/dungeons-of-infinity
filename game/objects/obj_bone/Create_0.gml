/// @description obj_bone Create Event - Bone thrown by a skeleton

event_inherited();

enemy = true;
travel_speed = 2.5;
z = 8;
// It flies z pixels above the line that it moves on. With "ALttP Hitbox", Link's area is too low for a bone at his head
var _aim_y = obj_link.y - 6 + (global.alttp_hitbox ? z : 0);
var _d = point_direction(x, y, obj_link.x, _aim_y);
vx = lengthdir_x(travel_speed, _d);
vy = lengthdir_y(travel_speed, _d);
destroyed = false;

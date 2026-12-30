/// @description obj_pitfall_frog Create Event - Frog of the Pitfall arcade

event_inherited();

vx = 0;
vy = 0;

max_y = global.arcade_active_inst.harry_start_y;
y = max_y;

jumping = false;

alarm[0] = 25;

dir = -1;

points = 100;

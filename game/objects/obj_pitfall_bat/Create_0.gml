/// @description obj_pitfall_bat Create Event - Bat of the Pitfall arcade

event_inherited();

vx = -0.75;
vy = 0.5;

y_min = y;
y_max = y + 12;

y = irandom_range(y_min, y_max);

points = 100;

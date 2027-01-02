/// @description obj_pitfall_eagle Step Event

event_inherited();

if (vy > 0 && y >= y_max) {
  y = y_max;
  vy *= -1;
} else if (vy < 0 && y <= y_min) {
  y = y_min;
  vy *= -1;
}

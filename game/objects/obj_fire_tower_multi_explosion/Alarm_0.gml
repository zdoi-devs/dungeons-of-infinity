/// @description obj_fire_tower_multi_explosion Alarm 0 Event - Next tower

instance_create_layer(center_x + lengthdir_x(radius, angle), center_y + lengthdir_y(radius, angle), "ObjsHighest", obj_fire_tower);
angle = angle + (28.43 * dir); // This exact angle makes it so it ends at 90 degrees
if (angle >= 360)
  angle -= 360;
if (angle < 0)
  angle += 360;
radius += 3;
explosions--;
if (explosions == 0)
  instance_destroy(id);
else
  alarm[0] = 6;

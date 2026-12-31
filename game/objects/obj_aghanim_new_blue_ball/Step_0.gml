/// @description obj_aghanim_new_blue_ball Step Event

PAUSE_OBJ;

x += vx;
y += vy;

obj_set_y(y);

event_inherited();

if (wall_collided)
  instance_destroy(id);

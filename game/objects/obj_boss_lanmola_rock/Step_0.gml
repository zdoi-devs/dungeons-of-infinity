/// @description obj_boss_lanmola_rock Step Event

if (global.paused)
  exit;

timer++;

x += vx;
obj_set_y(y_base + vy);

event_inherited();

if (wall_collided) {
  instance_destroy(id);
}

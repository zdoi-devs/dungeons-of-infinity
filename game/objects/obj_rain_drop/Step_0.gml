/// @description obj_rain_drop Step Event

x += vx;
y += vy;

vx += random_range(-0.025, 0.025);

if (y > obj_camera.Y2 + 20)
  instance_destroy(self);

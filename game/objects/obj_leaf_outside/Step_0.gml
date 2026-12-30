/// @description obj_leaf_outside Step Event

x += vx;
y += vy;

if (chance_roll(0.075)) {
  flip_x = flip_x * -1;
} else if (chance_roll(0.075)) {
  flip_y = flip_y * -1;
}

if (always_rotate) {
  var _angle = irandom_range(8, 30) * always_rotate_dir;
  angle += _angle;
  always_rotate_degrees -= abs(_angle);
  if (always_rotate_degrees <= 0) {
    always_rotate = false;
    alarm[0] = irandom_range(30, 180);
  }
} else if (chance_roll(0.8)) {
  angle += random_range(irandom_range(-2, -15), irandom_range(2, 15));
  angle = clamp(angle, min_angle, max_angle);
}

vx = lengthdir_x(travel_speed, angle);
vy = lengthdir_y(travel_speed, angle);

if (x < obj_camera.X || y > obj_camera.Y2)
  instance_destroy(id);

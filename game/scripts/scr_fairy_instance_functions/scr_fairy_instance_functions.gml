/// @function fairy_new_dir()
/// @desc Sends the fairy in a random direction, at a random height and speed.
/// @self Id.Instance
function fairy_new_dir() {
  var _angle = irandom(360);
  if (get_allowed)
    travel_speed = random_range(0.5, 1);
  vx = lengthdir_x(travel_speed, _angle);
  vy = lengthdir_y(travel_speed, _angle);
  new_z = irandom_range(z_min, z_max);
  vz = sign(new_z - z) * z_speed;
  dir = vx >= 0 ? 1 : -1;
  alarm[1] = irandom_range(15, 45);
}

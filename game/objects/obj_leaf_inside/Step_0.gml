/// @description obj_leaf_inside Step Event

if (stop)
  exit;

var _wall_inst = instance_place(x + vx, y_base, obj_wall);
if (_wall_inst != noone) {
  if (!_wall_inst.is_door_entrance)
    vx = 0;
}

_wall_inst = instance_place(x, y_base + vy, obj_wall);
if (_wall_inst != noone) {
  if (!_wall_inst.is_door_entrance)
    vy = 0;
}

x += vx;

obj_set_y(y_base + vy);

z += vz;
if (chance_roll(0.88))
  vz -= random_range(0.075, 0.15);

if (z <= 0) { // Leaf landed
  z = 0;
  travel_speed -= random_range(0.1, 0.15); // Slow down faster because of ground friction
} else { // Leaf in the air

  if (chance_roll(0.88))
    travel_speed -= random_range(0.025, 0.075);

  if (chance_roll(0.075)) {
    flip_x = flip_x * -1;
  } else if (chance_roll(0.075)) {
    flip_y = flip_y * -1;
  }
}

if (travel_speed <= 0)
  travel_speed = 0;

if (travel_speed == 0 && z == 0) {
  layer = global.layer_id_objs_doors_upper;
  stop = true;
}

if (always_rotate) {
  angle += (irandom_range(2, 15) * always_rotate_dir);
} else if (chance_roll(0.8)) {
  angle += random_range(irandom_range(-2, -15), irandom_range(2, 15));
}

vx = lengthdir_x(travel_speed, angle);
vy = lengthdir_y(travel_speed, angle);

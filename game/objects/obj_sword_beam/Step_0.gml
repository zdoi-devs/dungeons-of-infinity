/// @description obj_sword_beam Step Event

if (global.paused)
  exit;

x += vx;
obj_set_y(y_base + vy);

if (allow_collision) {
  var _inst = check_projectile_collision(floor_level);
  if (_inst != noone) {
    if (_inst.object_index != obj_bush && _inst.object_index != obj_pot)
      instance_destroy(id);
  }
}

event_inherited();

if (wall_collided)
  instance_destroy(id);

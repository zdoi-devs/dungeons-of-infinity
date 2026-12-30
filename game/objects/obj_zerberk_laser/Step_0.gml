/// @description obj_zerberk_laser Step Event

x += vx;
y += vy;

if (destroyed)
  exit;

if (!zerberk_in_level(x, y)) {
  destroyed = true;
  alarm[0] = 1;
  exit;
}

if (zerberk_wall_collision_x(id) || zerberk_wall_collision_y(id)) {
  instance_destroy(id);
  exit;
}

var _inst;
switch (from) {
  case 0: // Hero
    _inst = instance_place(x, y, obj_zerberk_robot);
    if (_inst != noone) {
      global.arcade_active_inst.score_points += _inst.points;
      _inst.destroyed = true;
      destroyed = true;
      alarm[0] = 1;
    }
    break;

  case 1: // robot

    if (obj_zerberk_hero.dead)
      break;

    _inst = instance_place(x, y, obj_zerberk_hero);
    if (_inst != noone) {
      zerberk_hero_death();
      destroyed = true;
      alarm[0] = 1;
    }
    break;
}

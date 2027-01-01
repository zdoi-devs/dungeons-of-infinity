/// @description obj_boss_lanmola_tail Step Event

event_inherited();

if (obj_boss_lanmola_c.destroyed[section_index]) {
  vx = 0;
  vy = 0;
  vz = 0;
  exit;
}

if (global.paused) {
  obj_pause();
  exit;
}

if (obj_boss_lanmola_c.is_alttp) {
  lanmola_follow_leap();
  exit;
}

lanmola_update();

var _vy = vy - vz;
if (_vy == 0)
  _vy = (0.01 * sign(vy)); // sometimes YComp can be 0 causing the HeadAngle to be 0 since all arguments are 0. In that case, just make VY a small number with the same sign as vy;
angle = point_direction(0, 0, vx, _vy);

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

if (obj_boss_lanmola_c.alttp_logic) {
  lanmola_follow_leap();
  exit;
}

lanmola_update();
lanmola_update_angle();

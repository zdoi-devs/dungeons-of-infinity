/// @description obj_boss_lanmola_body Step Event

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

lanmola_update();

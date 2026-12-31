/// @description obj_boss_heart_crystal Step Event

if (global.paused)
  obj_inc_alarms();

if (spawned_heart && instance_number(obj_item_heart_piece) == 0 && !spawn_crystal) {
  spawn_crystal = true;
  alarm[1] = crystal_delay;
}

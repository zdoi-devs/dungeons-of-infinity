/// @description obj_boss_armos_c Alarm 0 Event - Script Timer

if (state == ENEMY_STATE.SHOOTING)
  exit;

waypoint_script_index = (waypoint_script_index + 1) mod waypoint_patterns;

armos_waypoints_set();

/// @description obj_pitfall_enemy Step Event

if (global.arcade_active_inst.harry.killed && global.arcade_active_inst.state != ARCADE_STATE.GAME_OVER)
  exit;

x += vx;
y += vy;

if (x < global.arcade_active_inst.cam_x - 20)
  instance_destroy(id);

if (global.arcade_active_inst.state == ARCADE_STATE.GAME_OVER)
  exit;

if (x < global.arcade_active_inst.harry.x - 10 && !added_points) {
  global.arcade_active_inst.score_points += points;
  added_points = true;
}

/// @function armos_waypoints_set()
/// @desc Gives every living Armos its next waypoint in the current formation.
/// @self Id.Instance
function armos_waypoints_set() {
  for (var i = 0; i < armos_count; i++) {
    if (instance_exists(armos_inst[i])) {
      if (armos_inst[i].energy > 0) {
        armos_inst[i].circle_angle = circle_angle_start[i];
        armos_inst[i].waypoint_x = armos_clamp_waypoint_x(waypoints_x[waypoint_script_index][i]);
        armos_inst[i].waypoint_y = armos_clamp_waypoint_y(waypoints_y[waypoint_script_index][i]);
        armos_waypoints_calculate(armos_inst[i]);
      }
    }
  }

  circle_rotate = false;
  circle_expand = false;

  alarm[0] = waypoint_script[# 1, waypoint_script_index];

  if (waypoint_script_index == ARMOS_WAYPOINTS.CIRCLE)
    alarm[3] = 220; // Set the circle shrink delay
}

/// @function armos_clamp_waypoint_x(_waypoint)
/// @desc Keeps a waypoint inside the reachable width of the boss room.
/// @self Id.Instance
/// @param {Real} _waypoint Position to clamp
/// @return {Real} Clamped x position
function armos_clamp_waypoint_x(_waypoint) {
  return clamp(_waypoint, room_x + 56, room_x + 200);
}

/// @function armos_clamp_waypoint_y(_waypoint)
/// @desc Keeps a waypoint inside the reachable height of the boss room.
/// @self Id.Instance
/// @param {Real} _waypoint Position to clamp
/// @return {Real} Clamped y position
function armos_clamp_waypoint_y(_waypoint) {
  return clamp(_waypoint, room_y + 64, room_y + 208);
}

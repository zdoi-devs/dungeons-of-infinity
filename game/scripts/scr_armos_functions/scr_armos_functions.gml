/// @function armos_waypoints_calculate(_inst)
/// @desc Points an Armos towards its waypoint and sets its velocity.
/// @param {Id.Instance} _inst Instance to work on
function armos_waypoints_calculate(_inst) {
  var _d = point_direction(_inst.x, _inst.y_base, _inst.waypoint_x, _inst.waypoint_y);
  _inst.vx = lengthdir_x(obj_boss_armos_c.move_speed, _d);
  _inst.vy = lengthdir_y(obj_boss_armos_c.move_speed, _d);
}

/// @function armos_move_to_waypoint(_inst)
/// @desc Moves an Armos towards its waypoint, stopping each axis exactly on target.
/// @param {Id.Instance} _inst Instance to work on
/// @return {Bool} True once the Armos has arrived
function armos_move_to_waypoint(_inst) {
  with (_inst) {
    if (x != waypoint_x || y_base != waypoint_y) {
      if (vx != 0) {
        if ((vx > 0 && x + vx >= waypoint_x) || (vx < 0 && x + vx <= waypoint_x)) {
          x = waypoint_x;
          vx = 0;
        }
      }

      if (vy != 0) {
        if ((vy > 0 && y_base + vy >= waypoint_y) || (vy < 0 && y_base + vy <= waypoint_y)) {
          obj_set_y(waypoint_y);
          vy = 0;
        }
      }
    }

    return vx == 0 && vy == 0;
  }
}

/// @function armos_last_jump_init(_inst)
/// @desc Starts the last Armos' jump towards Link.
/// @param {Id.Instance} _inst Instance to work on
function armos_last_jump_init(_inst) {
  with (_inst) {
    waypoint_x = armos_clamp_waypoint_x(obj_link.x); // Clamp since last armos can't reach Link if he's by a wall because of wall collision, so restrict his waypoint
    waypoint_y = armos_clamp_waypoint_y(obj_link.y);
    var _dir = point_direction(x, y_base, waypoint_x, waypoint_y);
    var _dist = point_distance(x, y_base, waypoint_x, waypoint_y);
    vx = lengthdir_x(_dist, _dir) / obj_boss_armos_c.last_armos_jump_time;
    vy = lengthdir_y(_dist, _dir) / obj_boss_armos_c.last_armos_jump_time;
    obj_boss_armos_c.vz = obj_boss_armos_c.last_armos_vz_jump;
    obj_boss_armos_c.last_armos_jump = true;
  }
}

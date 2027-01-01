/// @function keese_link_is_near()
/// @desc Checks whether Link is close enough to wake up a Keese, as in A Link to the Past.
/// @self Id.Instance
/// @return {Bool} True if he is
function keese_link_is_near() {
  return abs(obj_link.x - x) <= KEESE_SIGHT_DISTANCE && abs(obj_link.y - y) <= KEESE_SIGHT_DISTANCE;
}

/// @function keese_start_flight()
/// @desc Makes a Keese take off like in A Link to the Past: diagonally, to one side of Link. If it is already
/// flying, it just goes on.
/// @self Id.Instance
function keese_start_flight() {
  if (flight_frames > 0)
    exit;

  flight_frames = KEESE_FLIGHT_TIME;
  turn_dir = 1;

  // Two angles counterclockwise from the closest straight direction to Link
  var _distance_x = obj_link.x - x;
  var _distance_y = obj_link.y - y;
  if (abs(_distance_x) >= abs(_distance_y))
    angle = (_distance_x < 0 ? 6 : 14);
  else
    angle = (_distance_y < 0 ? 10 : 2);
}

/// @function keese_step_flight()
/// @desc Flies in curves like in A Link to the Past, then lands.
/// @self Id.Instance
function keese_step_flight() {
  flight_frames--;
  if (flight_frames <= 0) {
    flight_frames = 0;
    vx = 0;
    vy = 0;
    enemy_update_state(ENEMY_STATE.STANDING);
    exit;
  }

  if (flight_frames mod KEESE_TURN_DELAY == 0) {
    angle = (angle + turn_dir + 16) mod 16;
    if (irandom(3) == 0)
      turn_dir = -turn_dir;
  }

  vx = global.enemy_circle_speed_x[angle] / ENEMY_SUBPIXELS;
  vy = global.enemy_circle_speed_y[angle] / ENEMY_SUBPIXELS;
}

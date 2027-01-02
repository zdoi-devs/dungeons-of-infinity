/// @function dir_face_angle(_angle)
/// @desc Converts an angle into the nearest of the four directions.
/// @param {Real} _angle Angle in degrees
/// @return {Real} Direction macro
function dir_face_angle(_angle) {
  // Returns the quadrant the inst should face based on angle

  if (_angle >= 45 && _angle < 135)
    return DIR_UP;
  else if ((_angle >= 0 && _angle < 45) || (_angle >= 315 && _angle <= 360))
    return DIR_RIGHT;
  else if (_angle >= 135 && _angle < 225)
    return DIR_LEFT;
  else if (_angle >= 225 && _angle < 315)
    return DIR_DOWN;
}

/// @function opposite_dir(_dir)
/// @desc Returns the opposite direction.
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
/// @return {Real} Direction macro
function opposite_dir(_dir) {
  switch (_dir) {
    case DIR_LEFT:
      return DIR_RIGHT;
    case DIR_RIGHT:
      return DIR_LEFT;
    case DIR_UP:
      return DIR_DOWN;
    case DIR_DOWN:
      return DIR_UP;
  }
}

/// @function dir_angle(_dir)
/// @desc Converts a direction into an angle.
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
/// @return {Real} Angle in degrees
function dir_angle(_dir) {
  // Returns the angle for the given dir index
  switch (_dir) {
    case DIR_LEFT:
      return 180;
    case DIR_RIGHT:
      return 0;
    case DIR_UP:
      return 90;
    case DIR_DOWN:
      return 270;
  }
}

/// @function random_dir()
/// @desc Picks a random direction.
/// @return {Real} Direction macro
function random_dir() {
  return choose(DIR_UP, DIR_DOWN, DIR_LEFT, DIR_RIGHT);
}

/// @function angle_check(_angle)
/// @desc Wraps an angle that went slightly out of range back between 0 and 360.
/// @param {Real} _angle Angle in degrees
/// @return {Real} Angle in degrees
function angle_check(_angle) {
  if (_angle < 0)
    return _angle + 360;
  if (_angle >= 360)
    return _angle - 360;
  return _angle;
}

/// @function dir_to_x(_dir)
/// @desc Returns the horizontal part of a direction.
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
/// @return {Real} -1, 0 or 1
function dir_to_x(_dir) {
  return (_dir == DIR_RIGHT ? 1 : 0) - (_dir == DIR_LEFT ? 1 : 0);
}

/// @function dir_to_y(_dir)
/// @desc Returns the vertical part of a direction.
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
/// @return {Real} -1, 0 or 1
function dir_to_y(_dir) {
  return (_dir == DIR_DOWN ? 1 : 0) - (_dir == DIR_UP ? 1 : 0);
}

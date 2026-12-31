/// @function dir_face_link()
/// @desc Returns the direction the caller should face to look at Link.
/// @self Id.Instance
/// @return {Real} Direction macro
function dir_face_link() {
  // Returns the angle the inst should face to look at Link

  var _d = point_direction(x, y, obj_link.x, obj_link.y);
  return dir_face_angle(_d);
}

/// @function dir_face_pos(_x, _y)
/// @desc Returns the direction the caller should face to look at a position.
/// @self Id.Instance
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @return {Real} Direction macro
function dir_face_pos(_x, _y) {
  // Returns the quadrant the inst should face to look at position

  var _d = point_direction(x, y, _x, _y);
  if (_d >= 45 && _d < 135)
    return DIR_UP;
  else if ((_d >= 0 && _d < 45) || (_d >= 315 && _d <= 360))
    return DIR_RIGHT;
  else if (_d >= 135 && _d < 225)
    return DIR_LEFT;
  else if (_d >= 225 && _d < 315)
    return DIR_DOWN;
}

/// @function sprite_set_by_dir(_dir, _spr_left, _spr_right, _spr_up, _spr_down)
/// @desc Sets the caller's sprite to the one that matches a direction. Nothing changes when the direction
/// is DIR_NONE.
/// @self Id.Instance
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
/// @param {Asset.GMSprite} _spr_left Sprite for DIR_LEFT
/// @param {Asset.GMSprite} _spr_right Sprite for DIR_RIGHT
/// @param {Asset.GMSprite} _spr_up Sprite for DIR_UP
/// @param {Asset.GMSprite} _spr_down Sprite for DIR_DOWN
function sprite_set_by_dir(_dir, _spr_left, _spr_right, _spr_up, _spr_down) {
  switch (_dir) {
    case DIR_LEFT:
      sprite_index = _spr_left;
      break;
    case DIR_RIGHT:
      sprite_index = _spr_right;
      break;
    case DIR_UP:
      sprite_index = _spr_up;
      break;
    case DIR_DOWN:
      sprite_index = _spr_down;
      break;
  }
}

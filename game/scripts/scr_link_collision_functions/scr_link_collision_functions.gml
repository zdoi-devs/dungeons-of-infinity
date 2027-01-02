// Feather disable GM2064

/// @function in_front_of_link(_x, _y)
/// @desc Checks whether a position is on the side Link is facing.
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @return {Bool} True if it is in front of him
function in_front_of_link(_x, _y) {
  switch (obj_link.facing) {
    case DIR_UP:
      if (_y <= obj_link.y)
        return true;
      break;
    case DIR_DOWN:
      if (_y >= obj_link.y)
        return true;
      break;
    case DIR_LEFT:
      if (_x <= obj_link.x)
        return true;
      break;
    case DIR_RIGHT:
      if (_x >= obj_link.x)
        return true;
      break;
  }
  return false;
}

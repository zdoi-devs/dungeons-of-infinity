/// @function soldier_simple_look_side_dir(_dir)
/// @desc Picks a random side for a soldier to look at.
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
/// @return {Real} A direction to the left or right of it
function soldier_simple_look_side_dir(_dir) {
  switch (_dir) {
    case DIR_LEFT:
    case DIR_RIGHT:
      return choose(DIR_UP, DIR_DOWN);
    case DIR_UP:
    case DIR_DOWN:
      return choose(DIR_LEFT, DIR_RIGHT);
  }
}

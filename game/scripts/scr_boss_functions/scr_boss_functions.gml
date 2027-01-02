// Feather disable GM2064

/// @function enemy_is_boss(_obj_index)
/// @desc Checks whether an object is a boss or a part of one.
/// @param {Asset.GMObject} _obj_index Object to look up
/// @return {Bool} True if the object belongs to a boss
function enemy_is_boss(_obj_index) {
  switch (_obj_index) {
    case obj_boss_armos:
    case obj_boss_lanmola:
    case obj_boss_lanmola_tail:
    case obj_boss_lanmola_body:
    case obj_boss_moldorm:
    case obj_boss_moldorm_tail:
    case obj_boss_moldorm_body_s:
    case obj_boss_moldorm_body_l:
      return true;
  }

  return false;
}

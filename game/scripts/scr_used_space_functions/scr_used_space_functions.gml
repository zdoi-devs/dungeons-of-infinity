// Feather disable GM2064

/// @function check_used_obj(_obj)
/// @desc Checks whether a kind of object was already placed in this room.
/// @param {Real} _obj Kind of object
/// @return {Bool} True if it was
function check_used_obj(_obj) {
  // Check if _obj was used already
  for (var _obj_index = 0; _obj_index < ds_list_size(global.used_objs); _obj_index++) {
    if (global.used_objs[| _obj_index] == _obj)
      return true;
  }

  return false;
}

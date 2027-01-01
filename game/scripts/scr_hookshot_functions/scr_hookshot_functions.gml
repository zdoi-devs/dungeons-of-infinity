/// @function hookshot_is_pulling()
/// @desc Checks whether the hookshot pulls Link right now. He can't be controlled or hurt meanwhile.
/// @return {Bool} True if it does
function hookshot_is_pulling() {
  return instance_exists(obj_hookshot) && obj_hookshot.is_pulling;
}

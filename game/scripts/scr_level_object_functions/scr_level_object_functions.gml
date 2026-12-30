/// @function effect_layer(_floor_level)
/// @desc Returns the layer an effect belongs on.
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
/// @return {String} Layer name
function effect_layer(_floor_level) {
  // Returns layer the effect should be on based on floor level
  return (_floor_level == LOWER ? "ObjsHigher_Lower" : "ObjsHighest");
}

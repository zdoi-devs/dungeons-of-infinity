/// @function get_gem_combo(_pond_inst)
/// @desc Takes the two gems out of a pond.
/// @self Id.Instance
/// @param {Id.Instance} _pond_inst Gem pond
/// @return {Array} The two GEM values
function get_gem_combo(_pond_inst) {
  // Returns an array of 2 elements for the 2 gems in the pond
  var _gem_count = 0;
  gem_combo = array_create(2);
  for (var i = 0; i < GEM_COUNT; i++) {
    if (_pond_inst.gems_in_water[i] > 0) {
      gem_combo[_gem_count++] = i;
      _pond_inst.gems_in_water[i]--;

      // If there's still a gem of the same type, the decrease i by 1 so the same gem index is used for the combo
      if (_pond_inst.gems_in_water[i] > 0)
        i--;

      if (_gem_count == 2) {
        // If 1st element is larger than 0th, switch them as there isn't a combo prize where 1st element is larger. See __gems script for prizes
        if (gem_combo[1] > gem_combo[0]) {
          var _combo0 = gem_combo[1];
          gem_combo[1] = gem_combo[0];
          gem_combo[0] = _combo0;
        }
        return gem_combo;
      }
    }
  }

  return -1;
}

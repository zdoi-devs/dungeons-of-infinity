/// @function sword_level(_sword_index)
/// @desc Checks whether Link's sword is at least a given level.
/// @param {Real} _sword_index Level to compare with
/// @return {Bool} True if it is
function sword_level(_sword_index) {
  return global.inventory.ItemData[ITEM_CLASS.SWORD].Index >= _sword_index;
}

/// @function sword_do_sword_poke()
/// @desc Makes Link poke with his sword if he is charging it.
/// @return {Bool} True if he did
function sword_do_sword_poke() {
  with (obj_link) {
    if (sword_charge > 0) {
      link_update_state(LINK_STATE.SWORD_POKE);
      return true;
    }
  }

  return false;
}

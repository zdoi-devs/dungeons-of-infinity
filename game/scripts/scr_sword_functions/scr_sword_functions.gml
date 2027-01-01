/// @function sword_level(_sword_index)
/// @desc Checks whether Link's sword is at least a given level.
/// @param {Real} _sword_index Level to compare with
/// @return {Bool} True if it is
function sword_level(_sword_index) {
  return global.inventory.ItemData[ITEM_CLASS.SWORD].Index >= _sword_index;
}

/// @function sword_can_destroy(_pickup_obj_inst)
/// @desc Checks whether Link's sword is good enough to destroy an object that he can lift.
/// @param {Id.Instance} _pickup_obj_inst The object
/// @return {Bool} True if it is
function sword_can_destroy(_pickup_obj_inst) {
  if (_pickup_obj_inst.object_index == obj_pot && !sword_level(SWORDS.STEEL) && obj_link.state != LINK_STATE.STAR)
    return false;

  return _pickup_obj_inst.destroyed_by_sword;
}

/// @function sword_do_sword_poke()
/// @desc Makes Link poke with his sword if he is charging it. A dash just goes on.
/// @return {Bool} True if he did
function sword_do_sword_poke() {
  with (obj_link) {
    if (sword_charge > 0 && state != LINK_STATE.DASH) {
      link_update_state(LINK_STATE.SWORD_POKE);
      return true;
    }
  }

  return false;
}

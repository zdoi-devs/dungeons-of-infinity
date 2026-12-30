/// @function pendant_check(_index)
/// @desc Checks whether a pendant is working: Link owns it and no curse disables it.
/// @param {Enum.PENDANT} _index Pendant to check
/// @return {Bool} True if it works
function pendant_check(_index) {
  if (curse_check(CURSE_EFFECTS.PENDANTS_NO_WORK))
    return false;

  return global.inventory.ItemData[ITEM_CLASS.PENDANT].Owns[_index];
}

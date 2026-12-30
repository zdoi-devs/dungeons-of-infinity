/// @function curse_get_item_uncurse_msg(_item_class, _item_index)
/// @desc Lifts the curse if the item Link just got can cure it, and shows a message.
/// @self Id.Instance
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _item_index Variant of the item inside its class (e.g. a SWORDS or POTION value)
function curse_get_item_uncurse_msg(_item_class, _item_index) {
  if (global.cursed) {
    if (_item_class == ITEM_CLASS.PENDANT && _item_index == PENDANT.IMMUNITY && global.curse_effect != CURSE_EFFECTS.PENDANTS_NO_WORK) {
      msg_box("You are now uncursed!",, snd_antidote, method(self, curse_done));
      global.cursed = false; // Add a curse false here even though curse_done will be called, if your task is done by getting the pendant of immunity, the msg_box in curse_check will also be called. So prevent that by cancelling the curse early
    }
  }
}

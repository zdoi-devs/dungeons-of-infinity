/// @function cheat_on(_key)
/// @desc Checks whether a cheat is enabled for the current user.
/// @param {String} _key Key of the cheat in global.cheat_list
/// @return {Bool} True if the cheat is enabled
function cheat_on(_key) {
  return global.users[global.user_index].Cheats[$ _key] == true;
}

/// @function cheats_any_enabled(_is_mid_game)
/// @desc Checks whether any cheat is enabled. Cheats that were on when a run started count for the rest
/// of that run.
/// @param {Bool} _is_mid_game True when checking in the middle of a playthrough
/// @return {Bool} True if any cheat is enabled
function cheats_any_enabled(_is_mid_game) {
  // If we're trying to turn off cheats mid-game and they're already enabled, cheats need to remain enabled.
  if (_is_mid_game && global.cheats_enabled)
    return true;

  var _num_cheats = array_length(global.cheat_list);

  for (var i = 0; i < _num_cheats; i++) {
    var _cheat = global.cheat_list[i].key;
    if (cheat_on(_cheat))
      return true;
  }

  return false;
}

/// @function cheat_is_container(_item_class)
/// @desc Checks whether an item is a container that affects how the inventory is organized, such as the
/// arrow quiver or bomb bag.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @return {Bool} True if the item is a container
function cheat_is_container(_item_class) {
  return _item_class == ITEM_CLASS.ARROW_QUIVER || item_class_to_inventory_bag(_item_class) != -1;
}

/// @function init_cheats_struct(_user)
/// @desc Adds any cheat missing from a user's Cheats struct, turned off. This supports older saves and
/// new cheats without overwriting existing settings.
/// @param {Struct} _user User whose Cheats should be filled in
function init_cheats_struct(_user) {
  if (!variable_struct_exists(_user, "Cheats"))
    variable_struct_set(_user, "Cheats", {});
  var _cheats_struct = _user.Cheats;

  for (var i = 0; i < array_length(global.cheat_list); i++) {
    var _key = global.cheat_list[i].key;
    if (!variable_struct_exists(_cheats_struct, _key))
      variable_struct_set(_cheats_struct, _key, false);
  }
}

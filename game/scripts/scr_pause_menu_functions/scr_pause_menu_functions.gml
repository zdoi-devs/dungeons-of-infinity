/// @function menu_get_pref(_row)
/// @desc Returns the preference a row is bound to.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @return {Any} The value
function menu_get_pref(_row) {
  return global.users[global.user_index].Prefs[_row.pref];
}

/// @function menu_set_pref(_value, _row)
/// @desc Sets the preference a row is bound to.
/// @param {Any} _value Value to use
/// @param {Struct} _row Menu row struct, as made by menu_item
function menu_set_pref(_value, _row) {
  global.users[global.user_index].Prefs[_row.pref] = _value;
}

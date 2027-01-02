/// @function menu_cheat_groups()
/// @desc Lists the groups that cheats are sorted into, for the pages of the cheat menu.
/// @return {Array} Names of the groups
function menu_cheat_groups() {
  var _groups = [];
  for (var i = 0; i < array_length(global.cheat_list); i++) {
    var _group = global.cheat_list[i][$ "group"];
    if (_group != undefined && !array_contains(_groups, _group))
      array_push(_groups, _group);
  }
  return _groups;
}

/// @function menu_get_cheat(_row)
/// @desc Returns whether a cheat is on for the current user. The key of the row is the name of the cheat.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @return {Bool} True if the cheat is on
function menu_get_cheat(_row) {
  return global.users[global.user_index].Cheats[$ _row.key] == true;
}

/// @function menu_set_cheat(_value, _row)
/// @desc Turns a cheat on or off for the current user. The key of the row is the name of the cheat.
/// @param {Any} _value Value to use
/// @param {Struct} _row Menu row struct, as made by menu_item
function menu_set_cheat(_value, _row) {
  global.users[global.user_index].Cheats[$ _row.key] = _value;
}

/// @function menu_pick_gear(_row)
/// @desc Picks the starting gear of the row and returns to the start page.
/// @self Id.Instance
/// @param {Struct} _row Menu row struct, as made by menu_item
function menu_pick_gear(_row) {
  global.starting_gear = _row.gear;
  win_options_swap(MENU_INDEX.NEW_GAME_START);
}

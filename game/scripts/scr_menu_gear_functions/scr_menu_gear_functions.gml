/// @function menu_draw_gear_preview(_row, _win_x, _y)
/// @desc Draws the selected starting gear next to the row.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @param {Real} _win_x X position of the menu window
/// @param {Real} _y Y position of the row
function menu_draw_gear_preview(_row, _win_x, _y) {
  var _gear = global.gear_info[global.starting_gear];
  menu_draw_gear(global.starting_gear, _win_x + 102, _y + 17 + _gear.offset_y);
}

/// @function menu_draw_gear(_gear_index, _x, _y)
/// @desc Draws the icon of a starting gear, plus the amount it gives if it is stackable.
/// @param {Enum.STARTING_GEAR} _gear_index Gear to draw
/// @param {Real} _x X position on screen
/// @param {Real} _y Y position on screen
function menu_draw_gear(_gear_index, _x, _y) {
  var _gear = global.gear_info[_gear_index];
  draw_sprite(_gear.sprite, _gear.image, _x, _y);

  var _amount = undefined;
  var _amount_x = 0;
  switch (_gear_index) {
    case STARTING_GEAR.RUPEES:
      _amount = STARTING_GEAR_RUPEES;
      _amount_x = -1;
      break;
    case STARTING_GEAR.ROD:
      _amount = global.max_rod_charge[ROD.STONE];
      break;
    case STARTING_GEAR.ORBS:
      _amount = STARTING_GEAR_ORBS;
      _amount_x = 3;
      break;
  }
  if (_amount == undefined)
    return;

  draw_set_font(global.font_item_values);
  draw_text(_x + _amount_x, _y - 6, string(_amount));
  draw_set_font(global.menu_font);
}

/// @function menu_draw_gear_row(_row, _win_x, _y)
/// @desc Draws the gear that belongs to a row of the starting gear page.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @param {Real} _win_x X position of the menu window
/// @param {Real} _y Y position of the row
function menu_draw_gear_row(_row, _win_x, _y) {
  var _gear = global.gear_info[_row.gear];
  menu_draw_gear(_row.gear, _win_x + 123 + _gear.offset_x, _y + 17 + _gear.offset_y);
}

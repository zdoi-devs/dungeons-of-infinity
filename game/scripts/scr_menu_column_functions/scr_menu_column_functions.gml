// Rows with several toggles next to each other, one for each column of the page. See menu_cells_row.

/// @function menu_row_has_cells(_row)
/// @desc Checks whether a row has a toggle for each column of its page.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @return {Bool} True if it does
function menu_row_has_cells(_row) {
  return _row.cell_count > 0;
}

/// @function menu_get_cells(_row)
/// @desc Returns the toggles of a row as one number, with a bit for each one that is on. The page needs this to
/// notice changes and to put them back.
/// @param {Struct} _row Menu row struct, as made by menu_cells_row
/// @return {Real} The number
function menu_get_cells(_row) {
  var _bits = 0;
  for (var i = 0; i < _row.cell_count; i++) {
    if (_row.get_cell(_row, i) == MENU_CELL.ON)
      _bits |= (1 << i);
  }
  return _bits;
}

/// @function menu_set_cells(_bits, _row)
/// @desc Sets all toggles of a row from a number made by menu_get_cells().
/// @param {Real} _bits The number
/// @param {Struct} _row Menu row struct, as made by menu_cells_row
function menu_set_cells(_bits, _row) {
  for (var i = 0; i < _row.cell_count; i++) {
    if (_row.get_cell(_row, i) != MENU_CELL.NONE)
      _row.set_cell((_bits & (1 << i)) != 0, _row, i);
  }
}

/// @function menu_get_field_cell(_row, _cell)
/// @desc Returns a toggle that is stored in a field of the row's source struct.
/// @param {Struct} _row Menu row struct, as made by menu_fields_row
/// @param {Real} _cell Index of the column
/// @return {Enum.MENU_CELL} The state. NONE if the struct does not have the field
function menu_get_field_cell(_row, _cell) {
  var _value = _row.source[$ _row.fields[_cell]];
  if (_value == undefined)
    return MENU_CELL.NONE;
  return _value ? MENU_CELL.ON : MENU_CELL.OFF;
}

/// @function menu_set_field_cell(_value, _row, _cell)
/// @desc Changes a toggle that is stored in a field of the row's source struct.
/// @param {Bool} _value Value to use
/// @param {Struct} _row Menu row struct, as made by menu_fields_row
/// @param {Real} _cell Index of the column
function menu_set_field_cell(_value, _row, _cell) {
  _row.source[$ _row.fields[_cell]] = _value;
}

/// @function menu_get_bulk_cell(_row, _cell)
/// @desc Sums up one column of all rows that a bulk row controls.
/// @param {Struct} _row Menu row struct, as made by menu_enable_all_row
/// @param {Real} _cell Index of the column
/// @return {Enum.MENU_CELL} The state. MIXED if some are on and some are off
function menu_get_bulk_cell(_row, _cell) {
  var _state = MENU_CELL.NONE;
  for (var i = 0; i < array_length(_row.rows); i++) {
    var _target = _row.rows[i];
    var _target_state = _target.get_cell(_target, _cell);
    if (_target_state == MENU_CELL.NONE)
      continue;
    if (_state != MENU_CELL.NONE && _state != _target_state)
      return MENU_CELL.MIXED;
    _state = _target_state;
  }
  return _state;
}

/// @function menu_set_bulk_cell(_value, _row, _cell)
/// @desc Changes one column of all rows that a bulk row controls.
/// @param {Bool} _value Value to use
/// @param {Struct} _row Menu row struct, as made by menu_enable_all_row
/// @param {Real} _cell Index of the column
function menu_set_bulk_cell(_value, _row, _cell) {
  for (var i = 0; i < array_length(_row.rows); i++) {
    var _target = _row.rows[i];
    if (_target.get_cell(_target, _cell) != MENU_CELL.NONE)
      _target.set_cell(_value, _target, _cell);
  }
}

/// @function menu_cell_text(_state)
/// @desc Returns the text that shows the state of a toggle.
/// @param {Enum.MENU_CELL} _state The state
/// @return {String} The text
function menu_cell_text(_state) {
  switch (_state) {
    case MENU_CELL.ON:
      return text_get("menu.on");
    case MENU_CELL.OFF:
      return text_get("menu.off");
  }
  return "-";
}

/// @function menu_draw_tickbox(_x, _y, _state)
/// @desc Draws a tickbox: filled for on, empty for off, and with a line for mixed.
/// @param {Real} _x X position of its middle
/// @param {Real} _y Y position of its row
/// @param {Enum.MENU_CELL} _state The state
function menu_draw_tickbox(_x, _y, _state) {
  _x -= 4;
  _y += 4;

  if (_state == MENU_CELL.OFF)
    draw_sprite(spr_check_box_innactive, 0, _x, _y);
  else
    draw_sprite(spr_checkbox, _state == MENU_CELL.ON ? 1 : 0, _x, _y);

  if (_state == MENU_CELL.MIXED) {
    draw_set_color(c_white);
    draw_rectangle(_x + 2, _y + 3, _x + 5, _y + 4, false);
  }
}

/// @function menu_column_x(_column, _column_count, _right, [_column_w])
/// @desc Returns where the middle of a column is.
/// @param {Real} _column Index of the column
/// @param {Real} _column_count Number of columns
/// @param {Real} _right X position where the values of the page end
/// @param {Real} [_column_w] Pixels between the columns
/// @return {Real} X position
function menu_column_x(_column, _column_count, _right, _column_w = MENU_COLUMN_W) {
  return _right - (_column_w * 0.4) - ((_column_count - 1 - _column) * _column_w);
}

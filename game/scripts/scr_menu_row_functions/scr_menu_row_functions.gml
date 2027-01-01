/// @function menu_get_global(_row)
/// @desc Returns the global variable a row is bound to.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @return {Any} The value
function menu_get_global(_row) {
  return variable_global_get(_row.global_name);
}

/// @function menu_set_global(_value, _row)
/// @desc Sets the global variable a row is bound to, then runs the row's on_set function.
/// @param {Any} _value Value to use
/// @param {Struct} _row Menu row struct, as made by menu_item
function menu_set_global(_value, _row) {
  variable_global_set(_row.global_name, _value);
  if (_row.on_set != undefined)
    _row.on_set(_row);
}

/// @function menu_row_has_value(_row)
/// @desc Checks whether a row holds a value, like a toggle or slider.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @return {Bool} True if it does
function menu_row_has_value(_row) {
  return _row.get != undefined;
}

/// @function menu_row_value_text(_row)
/// @desc Returns the value of a row as text.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @return {String} "On", "Off", the row's own name for the value, or a percentage
function menu_row_value_text(_row) {
  var _value = _row.get(_row);
  if (_row.slider)
    return string(round(_value * 100)) + "%";
  if (_row.value_names != undefined)
    return _row.value_names[_value ? 1 : 0];
  return _value ? text_get("menu.on") : text_get("menu.off");
}

/// @function menu_row_fraction(_row)
/// @desc Returns how full the bar of a slider is.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @return {Real} Value from 0 to 1
function menu_row_fraction(_row) {
  return clamp((_row.get(_row) - _row.min_value) / (_row.max_value - _row.min_value), 0, 1);
}

/// @function menu_row_label(_row, _has_changes)
/// @desc Returns the label of a row. Back rows read "Discard" while their page has unsaved changes.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @param {Bool} _has_changes True if the page has unsaved changes
/// @return {String} The label
function menu_row_label(_row, _has_changes) {
  return (_row.is_back && _has_changes) ? text_get("menu.discard") : _row.label;
}

/// @function menu_row_description(_row, _column)
/// @desc Returns the text that explains a row.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @param {Real} _column Index of the picked column, for rows that have a description for each one
/// @return {String} The description, or an empty text if it has none
function menu_row_description(_row, _column) {
  var _description = _row.description;
  if (is_array(_description))
    _description = _description[min(_column, array_length(_description) - 1)];
  return _description ?? "";
}

/// @function menu_draw_row_value(_row, _right, _y)
/// @desc Draws the value of a row, aligned to the right. Sliders also get a bar to the left of the value. It is
/// always MENU_SLIDER_W wide, so the page has to be wide enough for it and the label.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @param {Real} _right X position where the value ends
/// @param {Real} _y Y position of the row
function menu_draw_row_value(_row, _right, _y) {
  draw_set_halign(fa_right);
  draw_text(_right, _y, menu_row_value_text(_row));
  draw_set_halign(fa_left);

  if (!_row.slider)
    return;
  var _bx = _right - string_width("100%") - 6 - MENU_SLIDER_W;
  var _by = _y + 6;
  var _fill = round(MENU_SLIDER_W * menu_row_fraction(_row));
  draw_set_color(c_dkgray);
  draw_rectangle(_bx, _by, _bx + MENU_SLIDER_W, _by + 3, false);
  draw_set_color(c_white);
  draw_rectangle(_bx, _by, _bx + _fill, _by + 3, false);
  draw_rectangle(_bx + _fill - 1, _by - 2, _bx + _fill + 1, _by + 5, false);
}

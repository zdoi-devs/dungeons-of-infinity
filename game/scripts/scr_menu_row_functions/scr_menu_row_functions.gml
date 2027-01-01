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
  menu_draw_slider_meter(_right - string_width("100%") - 6 - MENU_SLIDER_W, _y + 4, menu_row_fraction(_row));
}

/// @function menu_draw_slider_meter(_x, _y, _fraction)
/// @desc Draws the bar of a slider, which looks like the magic meter of the HUD with a gold filling.
/// @param {Real} _x Left edge
/// @param {Real} _y Top edge
/// @param {Real} _fraction How full it is, from 0 to 1
function menu_draw_slider_meter(_x, _y, _fraction) {
  var _x2 = _x + MENU_SLIDER_W;
  var _y2 = _y + MENU_SLIDER_H;

  // The frame is 2 pixels wide at the sides, and its corners are left out
  lighting_fill_area({ x1: _x + 1, y1: _y, x2: _x2 - 1, y2: _y2 }, MENU_SLIDER_COLOR_FRAME);
  lighting_fill_area({ x1: _x, y1: _y + 1, x2: _x2, y2: _y2 - 1 }, MENU_SLIDER_COLOR_FRAME);
  lighting_fill_area({ x1: _x + 2, y1: _y + 1, x2: _x2 - 2, y2: _y2 - 1 }, c_black);

  var _fill_w = round((MENU_SLIDER_W - 4) * _fraction);
  if (_fill_w == 0)
    return;

  // The filling ends with a light edge
  var _fill_x2 = _x + 2 + _fill_w;
  lighting_fill_area({ x1: _x + 2, y1: _y + 1, x2: _fill_x2, y2: _y2 - 1 }, MENU_SLIDER_COLOR_FILL);
  lighting_fill_area({ x1: _fill_x2 - 1, y1: _y + 2, x2: _fill_x2, y2: _y2 - 2 }, MENU_SLIDER_COLOR_FRAME);
}

// Rows with several toggles next to each other, one for each column of the page. Left and right pick a column,
// and confirm flips its toggle. To use them on a page, name the columns in the "columns" setting of menu_create
// and build its rows with these functions. The menu object keeps the picked column in menu_column.

/// @function menu_cells_row(_label, _cell_count, _get_cell, _set_cell, [_fields])
/// @desc Builds a row with a toggle for each column.
/// @self Id.Instance
/// @param {String} _label Text shown on the menu row
/// @param {Real} _cell_count Number of columns
/// @param {Function} _get_cell Called as get_cell(row, column), returns a MENU_CELL
/// @param {Function} _set_cell Called as set_cell(value, row, column), stores a new value
/// @param {Struct} [_fields] Extra fields copied onto the row
/// @return {Struct} The row
function menu_cells_row(_label, _cell_count, _get_cell, _set_cell, _fields = undefined) {
  var _item = menu_toggle(_label, menu_get_cells, menu_set_cells, _fields);
  _item.on_select = menu_bind(menu_flip_cells);
  _item.cell_count = _cell_count;
  _item.get_cell = menu_bind(_get_cell);
  _item.set_cell = menu_bind(_set_cell);
  return _item;
}

/// @function menu_fields_row(_label, _source, _fields, [_description])
/// @desc Builds a row with toggles that are stored in the fields of a struct. If the struct does not have one of
/// the fields, that column stays empty.
/// @self Id.Instance
/// @param {String} _label Text shown on the menu row
/// @param {Struct} _source Struct that holds the values
/// @param {Array<String>} _fields Name of the field for each column
/// @param {Array<String>} [_description] Description of each column
/// @return {Struct} The row
function menu_fields_row(_label, _source, _fields, _description = undefined) {
  return menu_cells_row(_label, array_length(_fields), menu_get_field_cell, menu_set_field_cell,
    { source: _source, fields: _fields, description: _description });
}

/// @function menu_enable_all_row(_rows)
/// @desc Builds a row with a tickbox for each column, which turns that column of other rows on or off.
/// @self Id.Instance
/// @param {Array<Struct>} _rows Rows to control, as made by menu_cells_row
/// @return {Struct} The row
function menu_enable_all_row(_rows) {
  var _item = menu_cells_row(text_get("menu.enable_all"), _rows[0].cell_count, menu_get_bulk_cell, menu_set_bulk_cell, {
    rows: _rows, has_tickboxes: true, description: text_get("menu.enable_all.info")
  });

  // The rows it controls already keep track of their changes
  _item.get = undefined;
  _item.set = undefined;
  return _item;
}

/// @function menu_picked_column(_row)
/// @desc Returns the column that confirm would flip.
/// @self Id.Instance
/// @param {Struct} _row Menu row struct, as made by menu_cells_row
/// @return {Real} Index of the column
function menu_picked_column(_row) {
  return min(menu_column, _row.cell_count - 1);
}

/// @function menu_flip_cells(_row)
/// @desc Flips the toggle of a row in the picked column. A mixed one is turned on.
/// @self Id.Instance
/// @param {Struct} _row Menu row struct, as made by menu_cells_row
function menu_flip_cells(_row) {
  var _column = menu_picked_column(_row);
  var _state = _row.get_cell(_row, _column);
  if (_state == MENU_CELL.NONE) {
    sound_play(SND_ERROR);
    return;
  }

  _row.set_cell(_state != MENU_CELL.ON, _row, _column);
  sound_play(SND_TEXT);
}

/// @function menu_move_column(_row, _dir)
/// @desc Picks the column to the left or right.
/// @self Id.Instance
/// @param {Struct} _row Menu row struct, as made by menu_cells_row
/// @param {Real} _dir Columns to move (-1 or 1)
function menu_move_column(_row, _dir) {
  var _column = clamp(menu_picked_column(_row) + _dir, 0, _row.cell_count - 1);
  if (_column != menu_column)
    sound_play(SND_TEXT);
  menu_column = _column;
}

/// @function menu_draw_cells(_row, _right, _y, _is_selected)
/// @desc Draws the toggles of a row below the names of their columns, with a box behind the picked one.
/// @self Id.Instance
/// @param {Struct} _row Menu row struct, as made by menu_cells_row
/// @param {Real} _right X position where the values of the page end
/// @param {Real} _y Y position of the row
/// @param {Bool} _is_selected True if this is the selected row
function menu_draw_cells(_row, _right, _y, _is_selected) {
  draw_set_halign(fa_center);

  for (var i = 0; i < _row.cell_count; i++) {
    var _state = _row.get_cell(_row, i);
    var _text = menu_cell_text(_state);
    var _x = menu_column_x(i, _row.cell_count, _right);

    draw_set_font(_state == MENU_CELL.ON ? global.menu_font : global.menu_font_innactive);
    if (_is_selected && i == menu_picked_column(_row)) {
      var _half_w = (_row.has_tickboxes ? 4 : string_width(_text) / 2) + 3;
      draw_set_color(MENU_PICKED_COLOR);
      draw_rectangle(_x - _half_w, _y - 2, _x + _half_w, _y + string_height(_text), false);
    }

    if (_row.has_tickboxes) {
      menu_draw_tickbox(_x, _y, _state);
    } else {
      draw_set_color(_state == MENU_CELL.ON ? c_white : c_gray);
      draw_text(_x, _y, _text);
    }
  }

  draw_set_halign(fa_left);
  draw_set_font(global.menu_font);
  draw_set_color(c_white);
}

/// @function menu_draw_bindings(_row, _right, _y, _is_selected)
/// @desc Draws the buttons of a row below the names of their columns, with a box behind the picked one. The others
/// have a color that shows that they can be changed.
/// @self Id.Instance
/// @param {Struct} _row Menu row struct, as made by menu_binding_row
/// @param {Real} _right X position where the values of the page end
/// @param {Real} _y Y position of the row
/// @param {Bool} _is_selected True if this is the selected row
function menu_draw_bindings(_row, _right, _y, _is_selected) {
  draw_set_halign(fa_center);

  for (var i = 0; i < _row.cell_count; i++) {
    var _text = binding_get_name(_row.input_index, binding_read(_row.input_index, _row.verb_index, i));
    var _x = menu_column_x(i, _row.cell_count, _right, MENU_BINDING_COLUMN_W);
    var _text_y = _y;

    draw_set_font(global.menu_font);
    var _h = string_height(_text);
    if (string_width(_text) > MENU_BINDING_COLUMN_W - 6) {
      // The small font has no lower case
      draw_set_font(global.font_small);
      _text = string_upper(_text);
      _text_y += 5;
    }

    if (_is_selected && i == menu_picked_column(_row)) {
      var _half_w = (string_width(_text) / 2) + 3;
      draw_set_color(MENU_PICKED_COLOR);
      draw_rectangle(_x - _half_w, _y - 2, _x + _half_w, _y + _h, false);
      draw_set_color(c_white);
    } else {
      draw_set_color(MENU_BINDING_COLOR);
    }
    draw_text(_x, _text_y, _text);
  }

  draw_set_color(c_white);
  draw_set_halign(fa_left);
  draw_set_font(global.menu_font);
}

/// @function menu_draw_column_names(_menu_index, _right, _top_y)
/// @desc Draws the names of the columns above the rows of a page. They stay there when the page scrolls.
/// @self Id.Instance
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
/// @param {Real} _right X position where the values of the page end
/// @param {Real} _top_y Y position of the first row
function menu_draw_column_names(_menu_index, _right, _top_y) {
  var _names = menu_config[_menu_index][$ "columns"];
  if (_names == undefined)
    return;

  draw_set_font(global.font_small);
  draw_set_halign(fa_center);
  var _count = array_length(_names);
  var _column_w = menu_config[_menu_index][$ "column_w"] ?? MENU_COLUMN_W;
  for (var i = 0; i < _count; i++) {
    draw_text(menu_column_x(i, _count, _right, _column_w), _top_y - MENU_COLUMN_NAMES_H, string_upper(_names[i]));
  }
  draw_set_halign(fa_left);
  draw_set_font(global.menu_font);
}

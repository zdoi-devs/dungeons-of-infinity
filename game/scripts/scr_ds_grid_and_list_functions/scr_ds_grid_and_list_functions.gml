/// @function ds_grid_delete_row(_grid, _row)
/// @desc Removes a row from a grid and moves the rows below it up.
/// @param {Id.DsGrid} _grid Grid to change
/// @param {Real} _row Row to remove
function ds_grid_delete_row(_grid, _row) {
  var _w = ds_grid_width(_grid);
  var _h = ds_grid_height(_grid);

  if (_h <= 1) {
    ds_grid_resize(_grid, _w, 0);
  } else {
    ds_grid_set_grid_region(_grid, _grid, 0, _row + 1, _w - 1, _h - 1, 0, _row);
    ds_grid_resize(_grid, _w, _h - 1);
  }
}

/// @function ds_list_find_delete(_list, _value)
/// @desc Removes the first entry with a value from a list.
/// @param {Id.DsList} _list List to work on
/// @param {Any} _value Value to use
function ds_list_find_delete(_list, _value) {
  ds_list_delete(_list, ds_list_find_index(_list, _value));
}

/// @function ds_list_find_delete_all(_list, _value)
/// @desc Removes every entry with a value from a list.
/// @param {Id.DsList} _list List to work on
/// @param {Any} _value Value to use
function ds_list_find_delete_all(_list, _value) {
  while (1) {
    var _pos = ds_list_find_index(_list, _value);
    if (_pos == -1)
      break;
    else
      ds_list_delete(_list, _pos);
  }
}

/// @function ds_list_create_sequence_shuffled(_min, _max)
/// @desc Creates a list holding every whole number from _min to _max, in random order.
/// @param {Real} _min Lowest value
/// @param {Real} _max Highest value
/// @return {Id.DsList} The new list; destroy it after use
function ds_list_create_sequence_shuffled(_min, _max) {
  var _list = ds_list_create_sequence(_min, _max);
  ds_list_shuffle(_list);
  return _list;
}

/// @function ds_list_create_sequence(_min, _max)
/// @desc Creates a list holding every whole number from _min to _max.
/// @param {Real} _min Lowest value
/// @param {Real} _max Highest value
/// @return {Id.DsList} The new list; destroy it after use
function ds_list_create_sequence(_min, _max) {
  var _list = ds_list_create();
  for (var i = _min; i <= _max; i++) {
    ds_list_add(_list, i);
  }
  return _list;
}

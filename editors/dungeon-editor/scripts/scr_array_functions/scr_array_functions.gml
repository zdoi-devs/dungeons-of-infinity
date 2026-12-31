/// @function array_create_2d(_size_x, _size_y, [_default_value])
/// @desc Creates a 2D array, read as array[y][x].
/// @param {Real} _size_x Number of columns
/// @param {Real} _size_y Number of rows
/// @param {Any} [_default_value] Value of every cell
/// @return {Array} The new array
function array_create_2d(_size_x, _size_y, _default_value = 0) {
  var _new_array = 0;

  for (var _y = 0; _y < _size_y; _y++) {
    _new_array[_y] = array_create(_size_x, _default_value);
  }

  return _new_array;
}

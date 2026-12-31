/// @function string_shuffle(_str)
/// @desc Puts the characters of a string in a random order.
/// @param {String} _str Text to use
/// @return {String} The shuffled string
function string_shuffle(_str) {
  // Returns a string with contents shuffled.

  var _shuffled_str = "";
  var i = 1;
  // For each character in source,
  repeat (string_length(_str)) {
    // Insert character at random
    // Position into destination string
    _shuffled_str = string_insert(string_char_at(_str, i), _shuffled_str, irandom(i));
    i += 1;
  }
  return _shuffled_str;
}

/// @function split_str_to_array(_str, _split_str, [_convert_to_real])
/// @desc Splits a string at every separator.
/// @param {String} _str Text to use
/// @param {String} _split_str Separator
/// @param {Bool} [_convert_to_real] True to convert the parts to numbers
/// @return {Array} The parts
function split_str_to_array(_str, _split_str, _convert_to_real = false) {
  // Returns array of split strings from Str split at split_str

  var _splits_array = array_create(0);

  var _slot = 0;
  var _str2 = ""; // Var to hold the current split we're working on building

  var i;
  for (i = 1; i < (string_length(_str) + 1); i++) {
    var _curr_str = string_copy(_str, i, 1);
    if (_curr_str == _split_str) {
      _splits_array[_slot] = _convert_to_real ? real(_str2) : _str2; // Add this split to the array of all splits
      _slot++;
      _str2 = "";
    } else {
      _str2 = _str2 + _curr_str;
      _splits_array[_slot] = _convert_to_real ? real(_str2) : _str2;
    }
  }

  return _splits_array;
}

/// @function csv_to_list(_str)
/// @desc Converts comma separated text to a list.
/// @param {String} _str Text to use
/// @return {Id.DsList} The new list; destroy it after use
function csv_to_list(_str) {
  // Returns ds_list of split strings from comma-seperated Str   "1,2,3,4" -> [| 1,2,3,4]

  var _split_list = ds_list_create();
  ds_list_clear(_split_list);

  var _temp_str = "";
  for (var i = 1; i <= string_length(_str); i++) {
    _temp_str += string_char_at(_str, i);
    if (string_char_at(_str, i + 1) == ",") {
      ds_list_add(_split_list, _temp_str);
      _temp_str = "";
      i++;
    }
  }
  ds_list_add(_split_list, _temp_str); // Last value

  return _split_list;
}

/// @function array_to_csv(_array)
/// @desc Converts an array to comma separated text.
/// @param {Array} _array Values to convert
/// @return {String} The text
function array_to_csv(_array) {
  // Takes an array of values and convert it to a csv

  var _array_len = array_length(_array);

  var _csv = "";

  for (var _array_index = 0; _array_index < _array_len; _array_index++) {
    _csv = string_concat(_csv, string(_array[_array_index]), _array_index == _array_len - 1 ? "" : ",");
  }

  return _csv;
}

/// @function split_sentence_to_array(_sentence, _font, _max_pixel_len)
/// @desc Splits a sentence into lines that fit a width, without breaking words.
/// @param {String} _sentence Text to split
/// @param {Asset.GMFont} _font Font to measure with
/// @param {Real} _max_pixel_len Maximum width in pixels
/// @return {Array} The lines
function split_sentence_to_array(_sentence, _font, _max_pixel_len) {
  // This function splits the sentence string in an array taking the words and max pixel length into account

  _sentence += " "; // Need this buffer

  var _array = [];

  var _sentence_len = string_length(_sentence);

  var _line_no = 0;
  var _line_start = 1;

  draw_set_font(_font);

  var _word_start;
  do {
    var _line_done = false;
    var _line = "";
    _word_start = _line_start;

    do {
      var _next_space = string_pos_ext(" ", _sentence, _word_start);

      var _line_try = string_copy(_sentence, _line_start, _next_space - _line_start);
      var _str_w = string_width(_line_try);
      if (_str_w >= _max_pixel_len) {
        _line_start += (string_length(_line) + 1);
        _word_start = _line_start;
        _line_done = true;
      } else {
        _line = _line_try;
        _word_start = _line_start + string_length(_line) + 1;
      }
    } until (_line_done || _word_start > _sentence_len);

    _array[_line_no++] = _line;
  } until (_word_start > _sentence_len);

  return _array;
}

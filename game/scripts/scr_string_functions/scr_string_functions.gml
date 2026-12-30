/// @function string_shuffle(_str)
/// @desc Shuffles the characters of a string.
/// @param {String} _str Text to work on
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
/// @param {String} _str Text to work on
/// @param {String} _split_str Separator
/// @param {Bool} [_convert_to_real] True to convert the parts to numbers
/// @return {Array} The parts
function split_str_to_array(_str, _split_str, _convert_to_real = false) {
  // Returns array of split strings from Str split at SplitStr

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
/// @param {String} _str Text to work on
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

/// @function string_to_snake_case(_name)
/// @desc Converts a PascalCase name to snake_case ("ArcadeKid1" becomes "arcade_kid1").
/// @param {String} _name Name to look up
/// @return {String} The converted name
function string_to_snake_case(_name) {
  var _result = "";
  var _length = string_length(_name);

  for (var i = 1; i <= _length; i++) {
    var _char = string_char_at(_name, i);
    var _previous = (i > 1) ? string_char_at(_name, i - 1) : "";
    var _next = (i < _length) ? string_char_at(_name, i + 1) : "";
    var _is_upper = string_lower(_char) != _char;
    var _follows_word = _previous != "" && _previous != "_" && string_upper(_previous) != _previous;
    var _follows_digit = _previous != "" && string_digits(_previous) == _previous;
    var _follows_acronym = _previous != "" && string_lower(_previous) != _previous && _next != "" && string_upper(_next) != _next;

    // A capital starts a new word after a lowercase letter or digit, and at the end of an acronym ("TMNTDon")
    if (_is_upper && (_follows_word || _follows_digit || _follows_acronym)) {
      _result += "_";
    }

    _result += string_lower(_char);
  }

  return _result;
}

/// @function asset_name_from_template(_name)
/// @desc Converts an object name stored in a room template ("oItem_Sword") into the name of the object in
/// the project ("obj_item_sword").
/// @param {String} _name Name from the room template
/// @return {String} Name of the object
function asset_name_from_template(_name) {
  if (string_char_at(_name, 1) != "o") {
    return _name;
  }

  return "obj_" + string_to_snake_case(string_delete(_name, 1, 1));
}

/// @function text_init()
/// @desc Loads all text of the game from the text workbook (GAME_FILE_TEXT) into global.text, in the language
/// global.text_language. Every tab with a "Key" header is read, so tabs can be added, renamed or moved freely.
function text_init() {
  // An .xlsx file is a zip archive with one XML file per tab
  var _zip_file = "text_unpack.zip";
  var _dir = "text_unpack";

  global.text = {};

  var _workbook_buffer = buffer_load(GAME_FILE_TEXT);
  if (_workbook_buffer != -1) {
    buffer_save(_workbook_buffer, _zip_file);
    buffer_delete(_workbook_buffer);
    zip_unzip(_zip_file, _dir + "/");

    var _shared_strings = text_workbook_read_shared_strings(file_read_text(_dir + "/xl/sharedStrings.xml"));
    var _sheet_index = 1;
    var _sheet_file = _dir + "/xl/worksheets/sheet1.xml";
    while (file_exists(_sheet_file)) {
      text_add_sheet(file_read_text(_sheet_file), _shared_strings);
      _sheet_index++;
      _sheet_file = _dir + "/xl/worksheets/sheet" + string(_sheet_index) + ".xml";
    }

    file_delete(_zip_file);
    directory_destroy(_dir);
  }

  if (struct_names_count(global.text) == 0) {
    error_report("The text of the game could not be loaded from " + GAME_FILE_TEXT + ".", true);
  }
}

/// @function text_get(_key, [_values])
/// @desc Returns a text from the text workbook.
/// @param {String} _key Key of the text, from the "Key" column
/// @param {Array} [_values] Values for the placeholders {0}, {1}... in the text
/// @return {String} The text, or the key if the workbook doesn't have it
function text_get(_key, _values = undefined) {
  var _text = text_get_or(_key, _key);
  return is_undefined(_values) ? _text : string_ext(_text, _values);
}

/// @function text_get_or(_key, _fallback)
/// @desc Returns a text from the text workbook, or another value if the workbook doesn't have it.
/// @param {String} _key Key of the text, from the "Key" column
/// @param {Any} _fallback Value to use without a text
/// @return {Any} The text or the other value
function text_get_or(_key, _fallback) {
  return global.text[$ _key] ?? _fallback;
}

/// @function text_get_lines(_key, [_fallback])
/// @desc Returns the numbered texts "<key>.1", "<key>.2"... from the text workbook.
/// @param {String} _key Key of the texts, without the number
/// @param {Array} [_fallback] Lines to use if the workbook has none
/// @return {Array} The lines
function text_get_lines(_key, _fallback = []) {
  var _lines = [];
  var _line = text_get_or(_key + ".1", undefined);

  while (!is_undefined(_line)) {
    array_push(_lines, _line);
    _line = text_get_or(_key + "." + string(array_length(_lines) + 1), undefined);
  }

  return array_length(_lines) > 0 ? _lines : _fallback;
}

/// @function text_add_sheet(_xml, _shared_strings)
/// @desc Adds the texts of one tab of the text workbook to global.text. Texts without a translation use
/// TEXT_LANGUAGE_DEFAULT.
/// @param {String} _xml Contents of the XML file of the tab
/// @param {Array} _shared_strings Texts that the cells refer to
function text_add_sheet(_xml, _shared_strings) {
  var _rows = string_split(string_split(_xml, "</sheetData>")[0], "<row ");
  if (array_length(_rows) < 2) {
    return;
  }

  // The first row has the names of the columns
  var _header = text_workbook_read_row(_rows[1], _shared_strings);
  var _columns = struct_get_names(_header);
  var _key_column = "";
  var _default_column = "";
  var _language_column = "";
  for (var i = 0; i < array_length(_columns); i++) {
    var _title = string_trim(_header[$ _columns[i]]);
    if (_title == "Key") {
      _key_column = _columns[i];
    }
    if (_title == TEXT_LANGUAGE_DEFAULT) {
      _default_column = _columns[i];
    }
    if (_title == global.text_language) {
      _language_column = _columns[i];
    }
  }

  // Tabs without keys are notes for the people who edit the workbook
  if (_key_column == "") {
    return;
  }

  for (var i = 2; i < array_length(_rows); i++) {
    var _cells = text_workbook_read_row(_rows[i], _shared_strings);
    var _key = string_trim(_cells[$ _key_column] ?? "");
    if (_key == "") {
      continue;
    }

    if (struct_exists(global.text, _key)) {
      show_debug_message("Text workbook: the key " + _key + " is used more than once.");
    }

    var _text = _cells[$ _language_column] ?? "";
    global.text[$ _key] = (_text != "") ? _text : (_cells[$ _default_column] ?? "");
  }
}

/// @function text_workbook_read_shared_strings(_xml)
/// @desc Reads the list of texts that the cells of an .xlsx file refer to.
/// @param {String} _xml Contents of sharedStrings.xml
/// @return {Array} The texts
function text_workbook_read_shared_strings(_xml) {
  var _items = string_split(string_replace_all(_xml, "<si/>", "<si></si>"), "<si>");
  var _shared_strings = [];

  for (var i = 1; i < array_length(_items); i++) {
    array_push(_shared_strings, text_xml_read(_items[i], "t"));
  }

  return _shared_strings;
}

/// @function text_workbook_read_row(_row_xml, _shared_strings)
/// @desc Reads the cells of one row of an .xlsx file.
/// @param {String} _row_xml XML of the row
/// @param {Array} _shared_strings Texts that the cells refer to
/// @return {Struct} The text of each cell, by the letters of its column
function text_workbook_read_row(_row_xml, _shared_strings) {
  var _cells = {};
  var _cells_xml = string_split(_row_xml, "<c ");

  for (var i = 1; i < array_length(_cells_xml); i++) {
    var _cell_xml = _cells_xml[i];
    var _attributes = " " + string_copy(_cell_xml, 1, string_pos(">", _cell_xml));
    var _reference = string_split(_attributes, " r=\"");
    if (array_length(_reference) < 2) {
      continue;
    }

    var _text;
    if (string_pos(" t=\"s\"", _attributes) > 0) {
      var _index = text_xml_read(_cell_xml, "v");
      _text = (_index != "") ? _shared_strings[real(_index)] : "";
    } else if (string_pos(" t=\"inlineStr\"", _attributes) > 0) {
      _text = text_xml_read(_cell_xml, "t");
    } else {
      _text = text_xml_read(_cell_xml, "v");
    }

    // "B5" is column B
    var _column = string_letters(string_split(_reference[1], "\"")[0]);
    _cells[$ _column] = _text;
  }

  return _cells;
}

/// @function text_xml_read(_xml, _tag)
/// @desc Returns the text inside all elements with a name. Text with mixed formatting is stored in several
/// elements, which are joined.
/// @param {String} _xml XML to read
/// @param {String} _tag Name of the elements
/// @return {String} The text
function text_xml_read(_xml, _tag) {
  // Everything after the first <rPh> is pronunciation, which Excel adds to Japanese text
  var _elements = string_split(string_split(_xml, "<rPh")[0], "<" + _tag);
  var _text = "";

  for (var i = 1; i < array_length(_elements); i++) {
    var _element = _elements[i];
    var _first_char = string_char_at(_element, 1);
    var _start = string_pos(">", _element);
    // Skip longer names that start the same, and empty elements ("<t/>")
    if ((_first_char != ">" && _first_char != " ") || string_char_at(_element, _start - 1) == "/") {
      continue;
    }

    var _end = string_pos("</" + _tag + ">", _element);
    _text += string_copy(_element, _start + 1, _end - _start - 1);
  }

  return text_xml_decode(_text);
}

/// @function text_xml_decode(_text)
/// @desc Replaces the codes that XML uses for special characters with the characters.
/// @param {String} _text Text from an XML file
/// @return {String} The readable text
function text_xml_decode(_text) {
  // Characters by number, such as "&#233;"
  var _parts = string_split(_text, "&#");
  var _decoded = _parts[0];
  for (var i = 1; i < array_length(_parts); i++) {
    var _end = string_pos(";", _parts[i]);
    var _code = string_copy(_parts[i], 1, _end - 1);
    if (_code != "" && string_digits(_code) == _code) {
      _decoded += chr(real(_code)) + string_delete(_parts[i], 1, _end);
    } else {
      _decoded += "&#" + _parts[i];
    }
  }

  // Windows line breaks have an extra character
  _decoded = string_replace_all(_decoded, "_x000D_", "");
  _decoded = string_replace_all(_decoded, "\r", "");

  _decoded = string_replace_all(_decoded, "&lt;", "<");
  _decoded = string_replace_all(_decoded, "&gt;", ">");
  _decoded = string_replace_all(_decoded, "&quot;", "\"");
  _decoded = string_replace_all(_decoded, "&apos;", "'");
  return string_replace_all(_decoded, "&amp;", "&"); // Last, so that "&amp;lt;" becomes "&lt;"
}

/// @function file_read_text(_file)
/// @desc Reads a whole text file.
/// @param {String} _file Path of the file
/// @return {String} The contents, or an empty string if the file can't be read
function file_read_text(_file) {
  var _buffer = buffer_load(_file);
  if (_buffer == -1) {
    return "";
  }

  var _text = buffer_read(_buffer, buffer_text);
  buffer_delete(_buffer);
  return _text;
}

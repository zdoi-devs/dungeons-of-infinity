/// @function json_save(_filename, _struct)
/// @desc Saves a struct or array as a JSON file.
/// @param {String} _filename Path of the file
/// @param {Struct,Array} _struct Data to save
function json_save(_filename, _struct) {
  var _json_str = json_stringify(_struct);
  var _json_buffer = buffer_create(string_byte_length(_json_str) + 1, buffer_fixed, 1);
  buffer_write(_json_buffer, buffer_string, _json_str);
  buffer_save(_json_buffer, _filename);
  buffer_delete(_json_buffer);
}

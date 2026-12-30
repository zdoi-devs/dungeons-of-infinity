/// @function error_report(_msg, _game_end)
/// @desc Shows an error message and adds it to Errors.txt.
/// @param {String} _msg Text of the message
/// @param {Bool} _game_end True to close the game afterwards
function error_report(_msg, _game_end) {
  show_message(_msg);
  show_debug_message(_msg);
  if (_game_end)
    game_end();
  var _file = file_text_open_append("Errors.txt");
  file_text_write_string(_file, _msg);
  file_text_writeln(_file);
  file_text_close(_file);
}

// Feather disable GM2064

/// @function msg_box(_str, [_yes_no], [_play_sound], [_method], [_y], [_center_text])
/// @desc Shows a message box. If a dialogue is already open, the message waits in a queue.
/// @param {String} _str Text to work on
/// @param {Bool} [_yes_no] True to ask a yes or no question
/// @param {Asset.GMSound} [_play_sound] Sound to play when the box opens, or noone
/// @param {Function} [_method] Called when the box closes
/// @param {Real} [_y] Y position on screen
/// @param {Bool} [_center_text] True to center the text
/// @return {Id.Instance} The message box, or noone if it was queued
function msg_box(_str, _yes_no = false, _play_sound = noone, _method = undefined, _y = 144, _center_text = false) {
  var _inst = noone;
  if (global.db_inst != noone) {
    ds_queue_enqueue(global.db_msg_box_queue, [_str, _yes_no, _play_sound, _method, _center_text]);
  } else {
    _inst = instance_create_layer(0, 0, "System", obj_dialogue_box_msg, { msg: _str, yes_no: _yes_no, text_method: _method, Y: _y, center_text: _center_text });
    if (_play_sound != noone)
      audio_play_sound_stopall(_play_sound);
  }

  return _inst;
}

/// @function dialogue_cycle(_dialogue_array, _saved_dialogue_array)
/// @desc Picks a dialogue the user has not seen yet. Once all have been seen, the list starts over. The
/// seen list is saved with the user.
/// @param {Array} _dialogue_array Dialogues to pick from
/// @param {Array} _saved_dialogue_array Dialogues the user has already seen
/// @return {Real} Index of the dialogue
function dialogue_cycle(_dialogue_array, _saved_dialogue_array) {
  // This function makes sure a new dialogue is selected from a dialogue array while avoiding dialogues used from a user array which is saved.
  // Examples that use this is the fortune teller prisoner and catacomb grave headings. They are used once per level and the ones used are saved so the next time it picks a new one.
  // Once all are used then the user array is cleared
  // See user script to see how to add and save a dialogue array

  var _dialogues = array_length(_dialogue_array);

  // If all readings have been used, array will be filled with all fortune indexes, so erase it
  var _saved_array_size = array_length(_saved_dialogue_array);
  if (_saved_array_size >= _dialogues) {
    array_delete(_saved_dialogue_array, 0, _saved_array_size);
  }

  // Add all unused dialogues to array
  var _unused_dialogues = [];
  for (var i = 0; i < _dialogues; i++) {
    if (!array_contains(_saved_dialogue_array, i))
      array_push(_unused_dialogues, i);
  }

  _unused_dialogues = array_shuffle(_unused_dialogues);

  var _dialogue_index = _unused_dialogues[0];

  array_push(_saved_dialogue_array, _dialogue_index);
  user_save();

  return _dialogue_index;
}

/// @function dialogue_script_set_row(_script, _row, _code, _value, [_next_rows])
/// @desc Fills one row of a dialogue script. The table above DB_SCRIPT_CODE lists what each code needs.
/// @param {Id.DsGrid} _script Script to change
/// @param {Real} _row Row to fill
/// @param {Enum.DB_SCRIPT_CODE} _code What the row does
/// @param {Any} _value Text, method, exit code or next row, depending on the code
/// @param {Array} [_next_rows] Rows to continue with, one for each choice or result
function dialogue_script_set_row(_script, _row, _code, _value, _next_rows = []) {
  _script[# 0, _row] = _code;
  _script[# 1, _row] = _value;

  for (var i = 0; i < array_length(_next_rows); i++)
    _script[# 2 + i, _row] = _next_rows[i];
}

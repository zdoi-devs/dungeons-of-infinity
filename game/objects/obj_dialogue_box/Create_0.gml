/// @description obj_dialogue_box Create Event - Dialogue box that runs a dialogue script

if (!variable_instance_exists(id, "Y"))
  Y = 144;
if (!variable_instance_exists(id, "center_text"))
  center_text = false;

text_color = c_white;

surface = -1;
surface_w = DIALOGUE_BOX_W - 14;
surface_h = 0;
surface_max_h = 48;
surface_y = 0;
surface_shift_delay = 0;
surface_shift_delay_last_state = 0;

box_center = surface_w / 2;

show_box = true;

script = -1;
script_pos = 0;
script_code = 0;
script_next = true;
input_choice = 0;
input_choices = 0;
dialogue_array = "";
lines_left = 0;

Status = -1;
goto_flag = false;

depth = -2000;

/// @function dialogue_box_play_text_sound(_sound)
/// @desc Plays a sound of the text, unless the current row of the script is a silent one.
/// @self Id.Instance
/// @param {String} _sound Sound to play
function dialogue_box_play_text_sound(_sound) {
  if (script_code != DB_SCRIPT_CODE.DIALOGUE_NO_SOUND)
    sound_play(_sound);
}

/// @function dialogue_box_wait(_next_status)
/// @desc Waits a few frames before the box continues with a status. This sets the speed of the text.
/// @self Id.Instance
/// @param {Enum.DIALOGUE_BOX_STATUS} _next_status Status after the wait
function dialogue_box_wait(_next_status) {
  surface_shift_delay = 4;
  surface_shift_delay_last_state = _next_status;
  Status = DIALOGUE_BOX_STATUS.SHIFT_DELAY;
}

/// @function dialogue_box_go_to_row(_row)
/// @desc Leaves the current row of the script. The next End Step event runs the new one.
/// @self Id.Instance
/// @param {Real} _row Row to continue with
function dialogue_box_go_to_row(_row) {
  script_pos = _row;
  script_next = true;
}

/// @function dialogue_box_split_text(_text)
/// @desc Splits a text into the lines of the box.
/// @self Id.Instance
/// @param {String} _text Text to split
/// @return {Array} The lines
function dialogue_box_split_text(_text) {
  // The text sets its own line breaks with "\\"
  if (string_count("\\", _text) > 0)
    return split_str_to_array(_text, "\\");

  // "^" ends a title, which stays on a line of its own. Only the rest wraps to the width of the box
  if (string_count("^", _text) > 0) {
    title = split_str_to_array(_text, "^");
    var _lines = split_sentence_to_array(title[1], global.font_blue, surface_w);
    array_insert(_lines, 0, title[0]);
    return _lines;
  }

  return split_sentence_to_array(_text, global.font_blue, surface_w);
}

/// @function dialogue_box_start_text()
/// @desc Loads the text of the current row and starts to show it from the first line.
/// @self Id.Instance
function dialogue_box_start_text() {
  var _text = is_method(script[# 1, script_pos]) ? script[# 1, script_pos]() : script[# 1, script_pos];

  dialogue_array = dialogue_box_split_text(_text);
  lines_left = array_length(dialogue_array);
  surface_h = 0;
  surface_y = 0;
  surface_shift_delay = 4;
  input_choice = 0;
  Status = DIALOGUE_BOX_STATUS.INIT_FIRST_LINES;
}

/// @function dialogue_box_run_script()
/// @desc Runs the script from the current row until it reaches one that shows a text or ends the dialogue.
/// @self Id.Instance
function dialogue_box_run_script() {
  // Checks and sounds take no time, so keep going in the same frame until there is something to wait for
  do {
    goto_flag = false;
    script_code = script[# 0, script_pos];

    switch (script_code) {
      case DB_SCRIPT_CODE.DIALOGUE:
      case DB_SCRIPT_CODE.DIALOGUE_NO_SOUND:
      case DB_SCRIPT_CODE.DIALOGUE_YES_NO:
      case DB_SCRIPT_CODE.DIALOGUE_BUY:
      case DB_SCRIPT_CODE.DIALOGUE_CHESS_END:
        dialogue_box_start_text();
        break;

      case DB_SCRIPT_CODE.IF_GOTO:
        var _condition = script[# 1, script_pos]();
        script_pos = _condition ? script[# 2, script_pos] : script[# 3, script_pos];
        goto_flag = true;
        break;

      case DB_SCRIPT_CODE.ERROR:
        sound_restart(SND_ERROR);
        script_pos = script[# 1, script_pos];
        goto_flag = true;
        break;

      case DB_SCRIPT_CODE.END:
        global.db_exit_code = script[# 1, script_pos];
        Status = DIALOGUE_BOX_STATUS.CLOSE;
        break;
    }
  } until (!goto_flag);
}

/// @function dialogue_box_show_first_lines()
/// @desc Makes room for one more line, until the box is full.
/// @self Id.Instance
function dialogue_box_show_first_lines() {
  if (surface_h >= surface_max_h)
    return;

  // The lines are all drawn from the start. They appear one by one because the surface grows
  surface_h += 16;
  dialogue_box_play_text_sound(SND_TEXT);

  if (surface_h >= surface_max_h) {
    surface_h = surface_max_h;
    Status = DIALOGUE_BOX_STATUS.NEXT_LINE_WAIT;
    dialogue_box_play_text_sound(SND_TEXT_DONE);
  } else {
    dialogue_box_wait(DIALOGUE_BOX_STATUS.INIT_FIRST_LINES);
  }

  if (!surface_exists(surface))
    surface = surface_create(surface_w, floor(surface_h));
  else
    surface_resize(surface, surface_w, floor(surface_h));
}

/// @function dialogue_box_wait_for_player()
/// @desc Waits for a button before it shows more lines or continues the script. Questions start the input
/// as soon as their last lines are visible.
/// @self Id.Instance
function dialogue_box_wait_for_player() {
  var _key = input_check_pressed("sword") || input_check_pressed("action");

  // The box shows 3 lines at a time
  if (lines_left > 3) {
    if (_key)
      Status = DIALOGUE_BOX_STATUS.SHIFT_LINE;
    return;
  }

  var _question = global.db_questions[script_code];
  if (_question != undefined) {
    input_choices = array_length(_question.arrow_x);
    Status = DIALOGUE_BOX_STATUS.INPUT;
  } else if (_key) {
    dialogue_box_go_to_row(script[# 2, script_pos]);
  }
}

/// @function dialogue_box_scroll()
/// @desc Moves the text up by half a line, until the next 3 lines are in the box.
/// @self Id.Instance
function dialogue_box_scroll() {
  surface_y -= 8;
  dialogue_box_play_text_sound(SND_TEXT);

  if (surface_y mod (clamp(lines_left, 1, 3) * 16) == 0) {
    lines_left = max(lines_left - 3, 0);
    Status = DIALOGUE_BOX_STATUS.NEXT_LINE_WAIT;
    dialogue_box_play_text_sound(SND_TEXT_DONE);
  } else {
    dialogue_box_wait(DIALOGUE_BOX_STATUS.SHIFT_LINE);
  }
}

/// @function dialogue_box_update_question()
/// @desc Moves the arrow between the choices and continues the script with the one the player picks.
/// @self Id.Instance
function dialogue_box_update_question() {
  if (input_check_pressed("left")) {
    input_choice -= 1;
    if (input_choice < 0)
      input_choice = input_choices - 1;
  }
  if (input_check_pressed("right"))
    input_choice = (input_choice + 1) mod input_choices;

  // The rows of the choices start at column 2 of the script
  if (input_check_pressed("sword") || input_check_pressed("action"))
    dialogue_box_go_to_row(script[# 2 + input_choice, script_pos]);
}

/// @function dialogue_box_close()
/// @desc Closes the box and gives the control back to Link, or to the inventory if it is open.
/// @self Id.Instance
function dialogue_box_close() {
  if (!instance_exists(obj_inventory)) {
    global.paused = false;
    with (obj_link) {
      link_close_menu();
      if (ds_queue_empty(global.db_msg_box_queue))
        dash_item_dialogue = false; // Otherwise the next message opens right away
    }
  } else {
    // The game stays paused, because the inventory is still open
    with (obj_link)
      link_open_menu();
  }

  instance_destroy(id);
}

/// @function dialogue_box_draw_question(_last_line_y)
/// @desc Draws the choices of a question with an arrow in front of the selected one.
/// @self Id.Instance
/// @param {Real} _last_line_y Y position of the last line of the text
function dialogue_box_draw_question(_last_line_y) {
  var _question = global.db_questions[script_code];
  if (_question == undefined)
    return;

  // The choices keep half a line of space to the text. After 2 lines, a yes or no question has to do without
  // it to still fit in the box
  var _choices_y = _last_line_y + 24;
  if (script_code == DB_SCRIPT_CODE.DIALOGUE_YES_NO && array_length(dialogue_array) mod 3 == 2)
    _choices_y = _last_line_y + 16;

  draw_set_halign(fa_center);
  draw_text(box_center, _choices_y, text_get(_question.text_key));
  draw_text(box_center + _question.arrow_x[input_choice], _choices_y, chr(136)); // Arrow
}

if (variable_instance_exists(id, "text_method")) {
  if (text_method != undefined) {
    text_method();
  }
}

camera_exists = instance_exists(obj_camera);
if (!camera_exists)
  exit;

if (obj_camera.room_transition == DIR_NONE && obj_link.state != LINK_STATE.AUTO_MOVE) {
  with (obj_link)
    link_open_dialogue();
  global.paused = true;
}

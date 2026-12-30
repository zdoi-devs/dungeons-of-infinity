/// @description obj_dialogue_box End Step Event

if (camera_exists) {
  if (obj_camera.room_transition != DIR_NONE || obj_link.state == LINK_STATE.AUTO_MOVE)
    exit;

  if (obj_link.state != LINK_STATE.DIALOGUE || !global.paused) {
    with (obj_link)
      link_update_state(LINK_STATE.DIALOGUE);
    global.paused = true;
  }
}

if (script_next) {
  script_next = false;

  do {
    goto_flag = false;

    script_code = script[# 0, script_pos];

    switch (script_code) {
      case DB_SCRIPT_CODE.DIALOGUE_YES_NO:
      case DB_SCRIPT_CODE.DIALOGUE_BUY:
      case DB_SCRIPT_CODE.DIALOGUE_CHESS_END:
      case DB_SCRIPT_CODE.DIALOGUE_NO_SOUND:
      case DB_SCRIPT_CODE.DIALOGUE:

        var _dialogue_str = is_method(script[# 1, script_pos]) ? script[# 1, script_pos]() : script[# 1, script_pos];

        // If dialogue string has "\\" in it, then use split_str_to_array which splits the lines at every \\.
        // Otherwise use split_sentence_to_array which splits it automatically based on the width of the container
        // ^ splits only the first line, then the rest gets split using split_sentence_to_array.

        if (string_count("\\", _dialogue_str) > 0) {
          dialogue_array = split_str_to_array(_dialogue_str, "\\");
        } else if (string_count("^", _dialogue_str) > 0) {
          title = split_str_to_array(_dialogue_str, "^");
          dialogue_array = split_sentence_to_array(title[1], global.font_blue, surface_w);
          array_insert(dialogue_array, 0, title[0]);
        } else {
          dialogue_array = split_sentence_to_array(_dialogue_str, global.font_blue, surface_w);
        }

        lines_left = array_length(dialogue_array);
        surface_h = 0;
        surface_y = 0;
        surface_shift_delay = 4;
        input_choice = 0;
        Status = DIALOGUE_BOX_STATUS.INIT_FIRST_LINES;
        break;

      case DB_SCRIPT_CODE.IF_GOTO:
        var _condition = script[# 1, script_pos]();
        script_pos = _condition ? script[# 2, script_pos] : script[# 3, script_pos];
        goto_flag = true;
        break;

      case DB_SCRIPT_CODE.ERROR:
        audio_play_sound_stopall(snd_error);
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

switch (Status) {
  case DIALOGUE_BOX_STATUS.INIT_FIRST_LINES:

    if (surface_h < surface_max_h) {
      surface_h += 16;
      if (script_code != DB_SCRIPT_CODE.DIALOGUE_NO_SOUND) {
        audio_play_sound(snd_text, 1, false);
      }

      if (surface_h >= surface_max_h) {
        surface_h = surface_max_h;
        Status = DIALOGUE_BOX_STATUS.NEXT_LINE_WAIT;
        if (script_code != DB_SCRIPT_CODE.DIALOGUE_NO_SOUND) {
          audio_play_sound(snd_text_done, 1, false);
        }
      } else {
        surface_shift_delay = 4;
        Status = DIALOGUE_BOX_STATUS.SHIFT_DELAY;
        surface_shift_delay_last_state = DIALOGUE_BOX_STATUS.INIT_FIRST_LINES;
      }
      if (!surface_exists(surface)) {
        surface = surface_create(surface_w, floor(surface_h));
      } else {
        surface_resize(surface, surface_w, floor(surface_h));
      }
    }
    break;

  case DIALOGUE_BOX_STATUS.NEXT_LINE_WAIT:

    var _key = input_check_pressed("sword") || input_check_pressed("action");

    if (lines_left <= 3) {
      switch (script_code) {
        case DB_SCRIPT_CODE.DIALOGUE:
        case DB_SCRIPT_CODE.DIALOGUE_NO_SOUND:
          if (_key) {
            script_pos = script[# 2, script_pos];
            script_next = true;
            exit;
          }
          break;

        case DB_SCRIPT_CODE.DIALOGUE_YES_NO:
          Status = DIALOGUE_BOX_STATUS.INPUT;
          input_choices = 2;

          break;
        case DB_SCRIPT_CODE.DIALOGUE_BUY:
        case DB_SCRIPT_CODE.DIALOGUE_CHESS_END:
          Status = DIALOGUE_BOX_STATUS.INPUT;
          input_choices = 3;
          break;
      }
    } else {
      if (_key)
        Status = DIALOGUE_BOX_STATUS.SHIFT_LINE;
    }
    break;

  case DIALOGUE_BOX_STATUS.SHIFT_LINE:
    surface_y -= 8;
    if (script_code != DB_SCRIPT_CODE.DIALOGUE_NO_SOUND) {
      audio_play_sound(snd_text, 1, false);
    }
    if (surface_y mod (clamp(lines_left, 1, 3) * 16) == 0) {
      lines_left -= 3;
      if (lines_left < 0)
        lines_left = 0;
      Status = DIALOGUE_BOX_STATUS.NEXT_LINE_WAIT;
      if (script_code != DB_SCRIPT_CODE.DIALOGUE_NO_SOUND) {
        audio_play_sound(snd_text_done, 1, false);
      }
    } else {
      surface_shift_delay = 4;
      Status = DIALOGUE_BOX_STATUS.SHIFT_DELAY;
      surface_shift_delay_last_state = DIALOGUE_BOX_STATUS.SHIFT_LINE;
    }
    break;

  case DIALOGUE_BOX_STATUS.SHIFT_DELAY:
    surface_shift_delay--;
    if (surface_shift_delay == 0)
      Status = surface_shift_delay_last_state;
    break;

  case DIALOGUE_BOX_STATUS.INPUT:
    if (input_check_pressed("left")) {
      input_choice -= 1;
      if (input_choice < 0)
        input_choice = input_choices - 1;
    }
    if (input_check_pressed("right")) {
      input_choice = (input_choice + 1) mod input_choices;
    }
    if (input_check_pressed("sword") || input_check_pressed("action")) {
      script_pos = script[# 2 + input_choice, script_pos];
      script_next = true;
      exit;
    }
    break;

  case DIALOGUE_BOX_STATUS.CLOSE:

    if (!instance_exists(obj_inventory)) {
      global.paused = false;
      with (obj_link)
        link_update_state(LINK_STATE.STANDING);
    } else {
      with (obj_link)
        link_update_state(LINK_STATE.INVENTORY);
    }

    instance_destroy(id);
    exit;
}

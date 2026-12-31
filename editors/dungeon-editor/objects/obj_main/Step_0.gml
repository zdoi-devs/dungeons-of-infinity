/// @description obj_main Step Event - Keyboard shortcuts

// Don't open a second message box while one is open
if (!global.msg_box_flag) {
  if (keyboard_check_pressed(vk_escape)) {
    msg_box_quit = msg_box_create("Close the editor? Changes since the last save will be lost.", true);
  } else {
    // The key codes of F1 to F4 follow each other
    for (var _test_index = 0; _test_index < array_length(test_actions); _test_index++) {
      if (!keyboard_check_pressed(vk_f1 + _test_index))
        continue;

      var _test_action = test_actions[_test_index];
      if (is_callable(_test_action))
        _test_action();
      else
        msg_box_create("F" + string(_test_index + 1) + " is free for quick tests. Set it in the Create event of obj_main. (Enter)", false);
      break;
    }
  }
}

switch (msg_box_check(msg_box_quit)) {
  case MSG_BOX.NO:
    instance_destroy(msg_box_quit);
    break;
  case MSG_BOX.YES:
    game_end();
    break;
}

if (keyboard_check(vk_control) && keyboard_check_pressed(ord("S")))
  dungeons_save();

if (++fps_update_counter mod 30 == 0) {
  fps_shown = fps_real;
  fps_updates++;
  fps_average_addition += fps_shown;
  fps_average = fps_average_addition / fps_updates;
}

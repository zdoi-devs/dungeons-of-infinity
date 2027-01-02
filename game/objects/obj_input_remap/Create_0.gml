/// @description obj_input_remap Create Event - Waits for a new button or key for one slot of a verb

// input_index, verb_index and slot are set by menu_remap_binding()

frames = 0;
is_done = false;
done_frames = 0;

// A press only counts after all buttons were up for BINDING_RELEASE_FRAMES. This goes for the button that opened the
// prompt, and for the new one before the menu comes back. Some systems list a gamepad twice, and one is late
release_frames = 0;
is_listening = false;

// The D-pad and the left stick always move Link and the menu selector
gamepad_buttons = [gp_face1, gp_face2, gp_face3, gp_face4, gp_select, gp_start, gp_shoulderl, gp_shoulderr, gp_shoulderlb, gp_shoulderrb, gp_stickl, gp_stickr, gp_paddle1, gp_paddle2, gp_paddle3, gp_paddle4];

/// @function finish(_is_changed, [_sound])
/// @desc Stops waiting.
/// @param {Bool} _is_changed False if the button could not be used
/// @param {String} [_sound] Sound to play if it could
finish = function(_is_changed, _sound = SND_TEXT_DONE) {
  is_done = true;
  sound_play(_is_changed ? _sound : SND_ERROR);
};

/// @function gamepad_is_held()
/// @desc Checks whether a button is held on any gamepad, including one that is listed twice. Triggers are left out,
/// because they do not rest at 0 on every gamepad.
/// @return {Bool} True if so
gamepad_is_held = function() {
  for (var i = 0; i < array_length(INPUT_GAMEPAD); i++) {
    if (!input_gamepad_is_connected(i))
      continue;
    if (input_gamepad_check(i, gp_padu) || input_gamepad_check(i, gp_padd))
      return true;

    for (var j = 0; j < array_length(gamepad_buttons); j++) {
      var _button = gamepad_buttons[j];
      if (_button != gp_shoulderlb && _button != gp_shoulderrb && input_gamepad_check(i, _button))
        return true;
    }
  }
  return false;
};

/// @function step_gamepad()
/// @desc Looks for a button that was just pressed on any gamepad.
step_gamepad = function() {
  var _duplicate = controller_find_duplicate();
  for (var i = 0; i < array_length(INPUT_GAMEPAD); i++) {
    if (i == _duplicate || !input_gamepad_is_connected(i))
      continue;

    if (input_gamepad_check_pressed(i, gp_padu)) {
      finish(true, SND_THROW);
      return;
    }
    if (input_gamepad_check_pressed(i, gp_padd)) {
      finish(binding_clear(input_index, verb_index, slot), SND_THROW);
      return;
    }

    for (var j = 0; j < array_length(gamepad_buttons); j++) {
      if (!input_gamepad_check_pressed(i, gamepad_buttons[j]))
        continue;

      finish(binding_assign(input_index, verb_index, slot, input_binding_gamepad_button(gamepad_buttons[j])));
      return;
    }
  }
};

if (input_index == INPUT_INDEX.KEYBOARD) {
  // The Input library can only look for keys while a device is in use, which a gamepad that was unplugged is not
  input_source_set(INPUT_KEYBOARD, 0, INPUT_HOTSWAP_AUTO_PROFILE);

  input_binding_scan_params_set([vk_backspace],
    [vk_left, vk_right, vk_up, vk_down, vk_lcontrol, vk_rcontrol, vk_lalt, vk_ralt, vk_space, vk_shift, vk_enter, vk_escape, vk_home, vk_end, vk_pageup, vk_pagedown, vk_insert, vk_delete,
      vk_comma, vk_period, vk_fslash, vk_bslash, vk_apostrophe, vk_hyphen, vk_equals, vk_semicolon, vk_apostrophe, vk_lbracket, vk_rbracket,
      vk_f1, vk_f2, vk_f3, vk_f4, vk_f5, vk_f6, vk_f7, vk_f8, vk_f9, vk_f10, vk_f11, vk_f12,
      vk_numpad0, vk_numpad1, vk_numpad2, vk_numpad3, vk_numpad4, vk_numpad5, vk_numpad6, vk_numpad7, vk_numpad8, vk_numpad9, vk_decimal, vk_divide, vk_multiply, vk_subtract, vk_add,
      "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z", "1", "2", "3", "4", "5", "6", "7", "8", "9", "0"],
    [INPUT_KEYBOARD]);

  input_binding_scan_start(method(id, function(_binding) {
    finish(binding_assign(input_index, verb_index, slot, _binding));
  }), method(id, function() {
    if (!is_done)
      finish(true, SND_THROW);
  }));
}

obj_menu.bindings_remap = true;
obj_menu.menu_active = false;

/// @description obj_input_remap Step Event

if (is_done) {
  // Otherwise the menu would react to the button that was just set
  if (!keyboard_check(vk_anykey) && !input_gamepad_check(pressed_gamepad, pressed_button)) {
    input_binding_scan_params_clear();
    input_clear_momentary(true);
    obj_menu.bindings_remap = false;
    obj_menu.menu_active = true;
    instance_destroy();
  }
  exit;
}

// The button that opened the prompt still counts as just pressed in the first frame
frames++;
if (frames == 1)
  exit;

if (keyboard_check_pressed(vk_backspace) || frames > BINDING_PROMPT_FRAMES) {
  finish(true, SND_THROW);
  input_binding_scan_abort();
  exit;
}

if (input_index == INPUT_INDEX.GAMEPAD) {
  if (keyboard_check_pressed(vk_delete))
    finish(binding_clear(input_index, verb_index, slot), SND_THROW);
  else
    step_gamepad();
}

/// @description obj_input_remap Step Event

release_frames = gamepad_is_held() ? 0 : release_frames + 1;

if (is_done) {
  // Otherwise the menu would react to the button that was just set
  done_frames++;
  if (!keyboard_check(vk_anykey) && (release_frames >= BINDING_RELEASE_FRAMES || done_frames > BINDING_RELEASE_FRAMES_MAX)) {
    input_binding_scan_params_clear();
    input_clear_momentary(true);
    input_verb_consume(all); // A button that is still held has to be pressed again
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
  else if (is_listening)
    step_gamepad();
  else
    is_listening = (release_frames >= BINDING_RELEASE_FRAMES || frames > BINDING_RELEASE_FRAMES_MAX);
}

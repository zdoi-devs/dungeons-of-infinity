/// @description obj_input_remap Step Event

if (keyboard_check_pressed(vk_backspace)) {
  input_binding_scan_set_failure(0);
}

if (global.binding_remap_next) {
  io_clear();
  input_clear_momentary(true);
  input_binding_scan_start(input_binding_scan_set_success, input_binding_scan_set_failure);
  global.binding_remap_next = false;
}

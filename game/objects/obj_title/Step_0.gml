/// @description obj_title Step Event

alt_tab_check();

if (global.alt_tab)
  alarm[6]++;

if (allow_start || DEBUG || global.can_skip_title) {
  if (!instance_exists(obj_credits) && !keyboard_check(vk_alt) && input_check_pressed("menu_input")) {
    sound_stop_all();
    room_goto_next();
    exit;
  }
}

if (DEBUG) {
  if (keyboard_check_pressed(vk_escape))
    game_end();
}

if (show_bg) {
  _contrast -= 0.03;
  if (_contrast <= 1)
    _contrast = 1;
  _brightness += 0.03;
  if (_brightness >= 1)
    _brightness = 1;

  fx_set_parameter(fx_contrast, "g_ContrastIntensity", _contrast);
  fx_set_parameter(fx_contrast, "g_ContrastBrightness", _brightness);

  if (_contrast == 1 && _brightness == 1) {
    show_bg = false;
    allow_start = true;
  }
}

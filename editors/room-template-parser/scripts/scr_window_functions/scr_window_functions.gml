/// @function alt_tab_check()
/// @desc Works around vsync turning off after switching to another window and back.
function alt_tab_check() {
  // This function checks for Alt-tab and mutes the audio
  var _window_focus = window_has_focus();

  if (_window_focus && global.alt_tab) {
    audio_set_master_gain(0, global.alt_tab_old_gain);
    global.alt_tab = false;
  }

  if (!_window_focus && !global.alt_tab) {
    global.alt_tab_old_gain = audio_get_master_gain(0);
    audio_set_master_gain(0, 0);
    global.alt_tab = true;
  }
}

/// @function alt_tab_check()
/// @desc Works around vsync turning off after switching to another window and back.
function alt_tab_check() {
  // Switching to another window and back turns vsync off, which makes the scrolling uneven, so turn it on again
  var _current_win_focus = window_has_focus();
  if (!global.old_win_focus && _current_win_focus) {
    display_reset(0, true);
    display_set_timing_method(tm_countvsyncs);
  }
  global.old_win_focus = _current_win_focus;

  if (!global.alt_tab_pause)
    exit;

  // Mute the audio
  if (_current_win_focus && global.alt_tab) {
    audio_set_master_gain(0, global.alt_tab_old_gain);
    global.alt_tab = false;
  }

  if (!_current_win_focus && !global.alt_tab) {
    global.alt_tab_old_gain = audio_get_master_gain(0);
    audio_set_master_gain(0, 0);
    global.alt_tab = true;
  }
}

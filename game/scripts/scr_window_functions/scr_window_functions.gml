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

/// @function window_start_scaling()
/// @desc Keeps the picture at a whole number of screen pixels per game pixel from now on, in every room.
function window_start_scaling() {
  // The game draws the finished picture itself, since GameMaker would stretch it to the size of the window
  application_surface_draw_enable(false);

  // The old one is gone if the game was restarted
  if (!is_undefined(global.window_time_source) && time_source_exists(global.window_time_source))
    exit;

  global.window_time_source = time_source_create(
    time_source_global, 1, time_source_units_frames, window_update_scaling, [], -1
  );
  time_source_start(global.window_time_source);
  window_update_scaling();
}

/// @function window_update_scaling()
/// @desc Places the GUI layer, which the finished picture is drawn on, in the middle of the window at the largest whole
/// scale that fits. The rest of the window stays black. In a browser the picture always fills its area instead, whose size
/// in pixels is not known.
function window_update_scaling() {
  if (os_browser != browser_not_a_browser || os_type == os_operagx)
    exit;

  var _window_w = window_get_width();
  var _window_h = window_get_height();
  if (_window_w <= 0 || _window_h <= 0)
    exit; // Minimized

  var _scale = max(1, floor(min(_window_w / SCREEN_W, _window_h / SCREEN_H)));
  display_set_gui_maximise(_scale / SCREEN_SURFACE_SCALE, _scale / SCREEN_SURFACE_SCALE,
    floor((_window_w - (SCREEN_W * _scale)) / 2), floor((_window_h - (SCREEN_H * _scale)) / 2));
}

/// @function window_draw_picture()
/// @desc Draws the finished picture to the window. Call it in Draw GUI Begin, in rooms without obj_render.
function window_draw_picture() {
  gpu_set_blendenable(false);
  draw_surface(application_surface, 0, 0);
  gpu_set_blendenable(true);
}

/// @function window_get_mouse_pos()
/// @desc Returns where the mouse is in the room. mouse_x and mouse_y do not know where the picture is in the window.
/// @return {Struct} Position in the main view as { x, y }
function window_get_mouse_pos() {
  return {
    x: camera_get_view_x(view_camera[1]) + ((device_mouse_x_to_gui(0) - view_get_xport(1)) / SCREEN_SURFACE_SCALE),
    y: camera_get_view_y(view_camera[1]) + ((device_mouse_y_to_gui(0) - view_get_yport(1)) / SCREEN_SURFACE_SCALE)
  };
}

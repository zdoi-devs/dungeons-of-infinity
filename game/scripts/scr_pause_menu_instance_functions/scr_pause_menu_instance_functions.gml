/// @function game_menu_open(_page, [_sound])
/// @desc Opens a page of the pause menu: resets its selector and scrolling, and fits the frame to it.
/// @self Id.Instance
/// @param {Enum.GAME_MENU_PAGE} _page Page to open
/// @param {Asset.GMSound} [_sound] Sound to play, or noone
function game_menu_open(_page, _sound = snd_text_done) {
  menu_active_index = _page;
  selector_pos = 0;
  menu_scroll[_page] = 0;
  menu_hold_frames = 0;
  frame_w = menu_tile_w[_page] * 8;
  frame_x = obj_camera.X + ((CAM_W - frame_w) / 2);
  frame_centre = frame_x + (frame_w / 2);
  if (_sound != noone)
    audio_play_sound(_sound, 1, false);
}

/// @function game_menu_link(_label, _page, [_fields])
/// @desc Builds a row that opens another page of the pause menu and takes a snapshot of its values.
/// @self Id.Instance
/// @param {String} _label Text shown on the menu row
/// @param {Enum.GAME_MENU_PAGE} _page Page to open
/// @param {Struct} [_fields] Extra fields copied onto the row
/// @return {Struct} The row
function game_menu_link(_label, _page, _fields = {}) {
  _fields.target = _page;
  return menu_item(_label, function(_row) {
    game_menu_open(_row.target);
    menu_take_snapshot(_row.target);
  }, _fields);
}

/// @function game_menu_close()
/// @desc Closes the pause menu and brings the music back up.
/// @self Id.Instance
function game_menu_close() {
  close = true;
  music_fade(1, 6);
  audio_play_sound(snd_throw, 1, false);
}

/// @function game_menu_ask_quit(_row)
/// @desc Opens the page that asks whether to quit. The row holds where to quit to and the question to
/// show.
/// @self Id.Instance
/// @param {Struct} _row Menu row struct, as made by menu_item
function game_menu_ask_quit(_row) {
  // quit_to is passed on to obj_quit; Prompt is shown above Cancel/OK.
  quit_to = _row.quit_to;
  menu_title[GAME_MENU_PAGE.QUIT] = _row.prompt;
  game_menu_open(GAME_MENU_PAGE.QUIT);
}

/// @function game_menu_quit()
/// @desc Stops all audio and quits after a short delay.
/// @self Id.Instance
function game_menu_quit() {
  music_stop();
  audio_stop_all();
  audio_play_sound(snd_text_done, 1, false);
  quitting = true;
  alarm[0] = quit_delay;
}

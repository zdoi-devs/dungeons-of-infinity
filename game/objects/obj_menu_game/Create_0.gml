/// @description obj_menu_game Create Event - Pause menu with all its pages

time_pause_start();
TimePlayed = time_str(time_playing_total());

quit_to = 0;
quitting = false;
quit_delay = 30;

depth = -1000;

alpha = 0;
alpha_speed = 0.18;

open = true;
close = false;

frame_w = 128;
frame_h = 154;
frame_x = obj_camera.X + ((CAM_W - frame_w) / 2);
frame_y = obj_camera.Y + ((CAM_H - frame_h) / 2);
frame_centre = frame_x + (frame_w / 2);

play_time_y = frame_y + frame_h - 25;

selector_pos = 0;
menu_hold_frames = 0;
menu_column = 0;
menu_description_init();
menu_last_blip = 0;

#region Menu pages
// Same page/row system as the title menu (see menu_create and menu_item). Positions here are relative to frame_y.
// Extra page settings used by this menu: centered (labels centered, no values) and title_y (where the page title is drawn).

menu_create(GAME_MENU_PAGE.MAIN, "", [
  menu_item(text_get("menu.pause.resume_game"), game_menu_close),
  menu_item(text_get("menu.new_game"), game_menu_ask_quit, { quit_to: 0, prompt: text_get("menu.pause.new_game_question") }),
  game_menu_link(text_get("menu.options"), GAME_MENU_PAGE.OPTIONS),
  menu_item(text_get("menu.quit_to_title"), game_menu_ask_quit, { quit_to: 1, prompt: text_get("menu.pause.quit_to_title_question") }),
  menu_item(text_get("menu.quit_to_desktop"), game_menu_ask_quit, { quit_to: 2, prompt: text_get("menu.pause.quit_to_desktop_question") })
], { tile_w: 16, top_y: 24, y_space: 20, centered: true, on_back: game_menu_close });

/// @function _back_to_main(_sound)
/// @desc Returns to the main page of the pause menu.
/// @param {String} _sound Sound to play
var _back_to_main = function(_sound) {
  game_menu_open(GAME_MENU_PAGE.MAIN, _sound);
};

// Options apply live; Save writes them (HUD, CRT and item messages to the user file, the rest to options.ini), Back puts them back
var _sound_rows = menu_sound_rows(text_get("menu.pause.music"), text_get("menu.pause.sound"));
menu_create(GAME_MENU_PAGE.OPTIONS, text_get("menu.options"), array_concat([
  menu_back_item(),
  menu_save_item()
], _sound_rows, [
  menu_fullscreen_row(),
  menu_scaling_row(),
  menu_toggle(text_get("menu.pause.hud"), menu_get_pref, menu_set_pref, { pref: PREF.HUD }),
  menu_toggle(text_get("menu.pause.crt_effect"), menu_get_pref, menu_set_pref, { pref: PREF.CRT }),
  menu_global_toggle(text_get("menu.settings.gore"), "gore"),
  menu_toggle(text_get("menu.pause.item_msgs"), menu_get_pref, menu_set_pref, { pref: PREF.ITEM_MSG }),
  game_menu_link("{s}" + text_get("menu.qol.title"), GAME_MENU_PAGE.QOL),
  game_menu_link(text_get("menu.cheats"), GAME_MENU_PAGE.CHEATS)
]), {
  tile_w: 20, top_y: 28, title_y: 8, y_space: 18, visible_rows: 5, on_back: _back_to_main,
  on_save: function() {
    user_save();
    settings_save_ini();
  }
});

// The same options and groups as in the title menu
menu_create_qol_pages(GAME_MENU_PAGE.QOL, {
  tile_w: 30, top_y: 28, title_y: 8, y_space: 15, visible_rows: 5, shows_description: true,
  on_save: settings_save_ini,
  on_back: function(_sound) {
    game_menu_open(GAME_MENU_PAGE.OPTIONS, _sound);
  }
}, {
  tile_w: 30, top_y: 28, title_y: 8, y_space: 15, visible_rows: 5, shows_description: true,
  on_save: settings_save_ini,
  on_back: function(_sound) {
    game_menu_open(GAME_MENU_PAGE.QOL, _sound);
  }
}, {
  tile_w: 30, top_y: 26, title_y: 8, y_space: 15, visible_rows: 5, shows_description: true,
  on_save: settings_save_ini,
  on_back: function(_sound) {
    game_menu_open(GAME_MENU_PAGE.QOL, _sound);
  }
}, game_menu_link);

// The same cheats and groups as in the title menu.
// Save also applies newly enabled cheats to this play session.
menu_create_cheat_pages(GAME_MENU_PAGE.CHEATS, {
  tile_w: 26, top_y: 28, title_y: 8, y_space: 19, visible_rows: 5, on_save: game_menu_save_cheats,
  on_back: function(_sound) {
    game_menu_open(GAME_MENU_PAGE.OPTIONS, _sound);
  }
}, {
  tile_w: 26, top_y: 28, title_y: 8, y_space: 19, visible_rows: 5, on_save: game_menu_save_cheats,
  on_back: function(_sound) {
    game_menu_open(GAME_MENU_PAGE.CHEATS, _sound);
  }
}, game_menu_link);

// "Enable Cheats?" confirmation. OK saves the cheat page it came from; Cancel/Back returns to it with the changes still unsaved.
cheat_warning_return_page = GAME_MENU_PAGE.CHEATS;

/// @function menu_open_cheat_warning()
/// @desc Opens the "Enable Cheats?" page and remembers the page it came from.
menu_open_cheat_warning = function() {
  cheat_warning_return_page = menu_active_index;
  game_menu_open(GAME_MENU_PAGE.CHEAT_WARNING, SND_BOSS_HIT);
};

/// @function menu_close_cheat_warning(_confirm)
/// @desc Returns to the cheat page.
/// @param {Bool} _confirm True to save the cheats
menu_close_cheat_warning = function(_confirm) {
  game_menu_open(cheat_warning_return_page, _confirm ? noone : SND_THROW);
  selector_pos = 1; // Back on the Save row
  if (_confirm)
    menu_save();
};
menu_create(GAME_MENU_PAGE.CHEAT_WARNING, text_get("menu.cheats.enable_question"), menu_cheat_warning_rows(), {
  tile_w: 24, top_y: 94, title_y: 10, y_space: 16, centered: true, message_text: CHEAT_WARNING_MSG, message_y: 28,
  on_back: function() {
    menu_close_cheat_warning(false);
  }
});

// "Discard changes?" confirmation, shown in place of the page with unsaved changes.
unsaved_warning_return_page = GAME_MENU_PAGE.OPTIONS;
unsaved_warning_return_row = 0;

/// @function menu_open_unsaved_warning()
/// @desc Opens the "Discard changes?" page and remembers the page it came from, and where the selector was.
menu_open_unsaved_warning = function() {
  unsaved_warning_return_page = menu_active_index;
  unsaved_warning_return_row = selector_pos;
  game_menu_open(GAME_MENU_PAGE.UNSAVED_WARNING, SND_BOSS_HIT);
};

/// @function menu_close_unsaved_warning(_is_discarding)
/// @desc Returns to the page with the unsaved changes, or discards them and leaves that page too.
/// @param {Bool} _is_discarding True to discard the changes
menu_close_unsaved_warning = function(_is_discarding) {
  // game_menu_open scrolls the page back to the top
  var _page = unsaved_warning_return_page;
  var _scroll = menu_scroll[_page];
  game_menu_open(_page, _is_discarding ? noone : SND_THROW);
  menu_scroll[_page] = _scroll;
  selector_pos = unsaved_warning_return_row;
  if (_is_discarding)
    menu_discard();
};
menu_create(GAME_MENU_PAGE.UNSAVED_WARNING, text_get("menu.unsaved_warning.question"), menu_unsaved_warning_rows(), {
  tile_w: 24, top_y: 94, title_y: 10, y_space: 16, centered: true, message_text: text_get("menu.unsaved_warning"), message_y: 28,
  on_back: function() {
    menu_close_unsaved_warning(false);
  }
});

menu_create(GAME_MENU_PAGE.QUIT, "", [
  menu_back_item(text_get("menu.cancel")),
  menu_item(text_get("menu.ok"), game_menu_quit)
], { tile_w: 16, top_y: 48, title_y: 24, y_space: 20, centered: true, on_back: _back_to_main });

menu_active_index = GAME_MENU_PAGE.MAIN;

#endregion

global.paused = true;

if (sound_is_playing(obj_link.low_health_sound))
  sound_pause(obj_link.low_health_sound);

sound_play(SND_PICKUP);

music_fade(0.25, 6);

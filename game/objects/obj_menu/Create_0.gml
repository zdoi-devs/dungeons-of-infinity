/// @description obj_menu Create Event - Title menu with all its pages

#region Windows
// The main (left) window lists the pages to go to. Some pages open in the options (right) window
// instead, and the main window slides to the side to make room for it.

menu_win_main_menu_index = MENU_INDEX.NAME_SELECT;
menu_win_main_active = true;
menu_win_main_x_default = 144;
menu_win_main_x_end = 0;

menu_win_main_shift = false;
menu_win_main_shift_dir = -1;
menu_win_main_shift_v = 5;

menu_win_options_menu_index = MENU_INDEX.OPTIONS;
menu_win_options_active = false;

selector_index_main = 0;
selector_index_options = 0;
menu_hold_frames = 0;
menu_column = 0;
menu_description_init();
menu_last_blip = 0;
selector_frame = 0;
alarm[0] = 8;

#endregion

// The whole menu waits while this message box exists
error_msg_inst = noone;

// Sum of the best segments on the stats page, and whether it was calculated yet
so_b_debounce = false;
sum_of_best = 0;

user_load_file();

global.link_character_index = 0;
menu_create_character_sprites();

global.challenge_options = array_create(array_length(global.challenge_option_info), 0);
global.challenges = array_create(array_length(global.challenge_info), false);

#region Name entry

letter_grid_axis_x = new letter_grid_axis(global.letter_grid_spacing_w, global.letter_grid_columns, 8);
letter_grid_axis_y = new letter_grid_axis(global.letter_grid_spacing_h, global.letter_grid_rows, 13);

name_entry_name = "";
name_entry_rename = false;

#endregion

// True while obj_input_remap waits for a button
bindings_remap = false;

#region Menu pages
// Each page lists its rows in display order. See menu_create for the page settings and menu_item for
// the available row types.

menu_create_user_pages();
menu_create_start_pages();
menu_create_options_pages();
menu_create_qol_pages(MENU_INDEX.QOL, {
  tile_w: 32, y_space: 15, visible_rows: MENU_VISIBLE_ROWS, shows_description: true, parent: MENU_INDEX.OPTIONS,
  on_save: settings_save_ini
}, {
  tile_w: 32, y_space: 15, visible_rows: MENU_VISIBLE_ROWS, shows_description: true, on_save: settings_save_ini,
  on_back: function(_sound) {
    win_options_swap(MENU_INDEX.QOL, _sound);
  }
}, {
  tile_w: 32, y_space: 15, visible_rows: MENU_VISIBLE_ROWS - 1, shows_description: true, on_save: settings_save_ini,
  on_back: function(_sound) {
    win_options_swap(MENU_INDEX.QOL, _sound);
  }
}, menu_link_swap);

// Cheats are toggles on the current user. Save writes them to the user file; Back puts them back the way
// they were.

/// @function _save_cheats()
/// @desc Saves the cheats of the current user.
var _save_cheats = function() {
  user_save();
  global.cheats_enabled = cheats_any_enabled(false);
};
menu_create_cheat_pages(MENU_INDEX.CHEATS, {
  tile_w: 25, visible_rows: MENU_VISIBLE_ROWS, parent: MENU_INDEX.OPTIONS, on_save: _save_cheats
}, {
  tile_w: 32, visible_rows: MENU_VISIBLE_ROWS, on_save: _save_cheats,
  on_back: function(_sound) {
    win_options_swap(MENU_INDEX.CHEATS, _sound);
  }
}, menu_link_swap);

// "Enable Cheats?" confirmation, shown in place of the cheat page being saved.
cheat_warning_return_page = MENU_INDEX.CHEATS;

/// @function menu_open_cheat_warning()
/// @desc Opens the "Enable Cheats?" page and remembers the page it came from.
menu_open_cheat_warning = function() {
  cheat_warning_return_page = menu_active_index;
  win_options_swap(MENU_INDEX.CHEAT_WARNING, SND_BOSS_HIT);
};

/// @function menu_close_cheat_warning(_confirm)
/// @desc Returns to the cheat page.
/// @param {Bool} _confirm True to save the cheats
menu_close_cheat_warning = function(_confirm) {
  // Not win_options_swap, because that would scroll the page back to the top
  var _page = cheat_warning_return_page;
  menu_active_index = _page;
  menu_win_options_menu_index = _page;
  selector_index_options = 1; // Back on the Save row
  menu_hold_frames = 0;
  if (_confirm)
    menu_save();
  else
    sound_play(SND_THROW);
};
menu_create(MENU_INDEX.CHEAT_WARNING, text_get("menu.cheats.enable_question"), menu_cheat_warning_rows(), {
  top_y: 140, message_text: CHEAT_WARNING_MSG,
  on_back: function() {
    menu_close_cheat_warning(false);
  }
});

// "Discard changes?" confirmation, shown in place of the page with unsaved changes.
unsaved_warning_return_page = MENU_INDEX.SETTINGS;
unsaved_warning_return_row = 0;

/// @function menu_open_unsaved_warning()
/// @desc Opens the "Discard changes?" page and remembers the page it came from, and where the selector was.
menu_open_unsaved_warning = function() {
  unsaved_warning_return_page = menu_active_index;
  unsaved_warning_return_row = selector_index_options;
  win_options_swap(MENU_INDEX.UNSAVED_WARNING, SND_BOSS_HIT);
};

/// @function menu_close_unsaved_warning(_is_discarding)
/// @desc Returns to the page with the unsaved changes, or discards them and leaves that page too.
/// @param {Bool} _is_discarding True to discard the changes
menu_close_unsaved_warning = function(_is_discarding) {
  // Not win_options_swap, because that would scroll the page back to the top
  menu_active_index = unsaved_warning_return_page;
  menu_win_options_menu_index = unsaved_warning_return_page;
  selector_index_options = unsaved_warning_return_row;
  menu_hold_frames = 0;
  if (_is_discarding)
    menu_discard();
  else
    sound_play(SND_THROW);
};
menu_create(MENU_INDEX.UNSAVED_WARNING, text_get("menu.unsaved_warning.question"), menu_unsaved_warning_rows(), {
  top_y: 140, message_text: text_get("menu.unsaved_warning"),
  on_back: function() {
    menu_close_unsaved_warning(false);
  }
});

#endregion

win_main_activate(menu_win_main_menu_index);

depth = -100;

var _menu_music = sound_play(MUS_FAIRY_MAIN, true);
sound_set_gain(_menu_music, 0.5, 0);

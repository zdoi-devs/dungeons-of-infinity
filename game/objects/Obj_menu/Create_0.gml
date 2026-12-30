/// @description obj_menu Create Event - Title menu with all its pages

menu_win_main_menu_index = MENU_INDEX.NAME_SELECT;
menu_win_main_active = true;
menu_win_main_x_default = 144;
menu_win_main_x_end = 0;

menu_win_main_shift = false;
menu_win_main_shift_dir = -1;
menu_win_main_shift_v = 5;

menu_win_options_menu_index = MENU_INDEX.OPTIONS;
menu_win_options_active = false;

error_msg_inst = noone;
so_b_debounce = false;

var _create_new_file = false;
if (file_exists(USERS_FILE)) {
  var _buffer = xzip_read(USERS_FILE, XZIP_FILE_USERS);
  if (_buffer == -1) {
    error_msg_inst = msg_box(text_get("message.user_file_error"),,,, 80);

    _create_new_file = true;
  } else {
    var _json_str = buffer_read(_buffer, buffer_string);
    buffer_delete(_buffer);

    global.users = json_parse(_json_str);
  }
} else {
  _create_new_file = true;
}

if (_create_new_file) {
  global.users = array_create(0);

  repeat (global.max_users) {
    array_insert(global.users, array_length(global.users), new user_create());
  }

  xzip_create(USERS_FILE, XZIP_FILE_USERS);

  high_scores = array_create(8);
  high_scores[ARCADE_GAME.PITFALL] = 5000;
  high_scores[ARCADE_GAME.ZERBERK] = 3000;
  high_scores[ARCADE_GAME.SPORK_INVADERS] = 100;
  var _high_scores_buffer = encode_data_to_buffer(high_scores);
  xzip_write(USERS_FILE, _high_scores_buffer, XZIP_FILE_ARCADES);
  buffer_delete(_high_scores_buffer);

  user_save();
}

global.link_character_index = 0;

var _spr_w = 16;
var _spr_h = 24;
var _spr_surface = surface_create(_spr_w, _spr_h);
surface_set_target(_spr_surface);

for (var _character_index = 0; _character_index < LINK_CHARACTERS; _character_index++) {
  var _sprite_sheet = global.link_character_spr[_character_index];
  draw_clear_alpha(c_black, 0.0);
  draw_sprite_part(_sprite_sheet, 0, 48, 16, 16, 16, 0, 8); // Source body
  draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 0); // Source head
  if (_character_index == 0) {
    global.character_sprites = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 0, 0);
  } else {
    sprite_add_from_surface(global.character_sprites, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }
}

surface_reset_target();
surface_free(_spr_surface);

global.challenge_options = array_create(array_length(global.challenge_option_info), 0);
global.challenges = array_create(array_length(global.challenge_info), false);

selector_index_main = 0;
selector_index_options = 0;
menu_hold_frames = 0;
menu_last_blip = 0;
selector_frame = 0;
alarm[0] = 8;

letter_grid_x = 0;
letter_grid_y = 0;

name_entry_cross_x = 0;
name_entry_cross_y = 0;
name_entry_cross_grid_x = 0;
name_entry_cross_grid_y = 0;
name_entry_cross_move = false;
name_entry_cross_move_v = 2;
name_entry_cross_move_dir_x = 0;
name_entry_cross_move_dir_y = 0;
name_entry_cross_move_end_x = 0;
name_entry_cross_move_end_y = 0;
name_entry_cross_rebound_x = false;
name_entry_cross_rebound_y = false;

name_entry_name = "";
name_entry_rename = false;

bindings_remap = false;
bindings_get_icons(INPUT_INDEX.GAMEPAD);
bindings_get_icons(INPUT_INDEX.KEYBOARD);

#region Menu pages
// Each page lists its rows in display order; see menu_create / menu_item in __menu for the available row types and page settings.

var _user_rows = [];
for (var i = 0; i < global.max_users; i++) {
  array_push(_user_rows, menu_item(string(i + 1) + ".", menu_select_user, { user: i, on_draw: menu_draw_user_name }));
}
array_push(_user_rows, menu_item("{s}" + text_get("menu.title.exit"), function() {
  game_end();
}));
menu_create(MENU_INDEX.NAME_SELECT, text_get("menu.title.select_user"), _user_rows);

menu_create(MENU_INDEX.NEW_USER, text_get("menu.title.register_your_name"), [], { tile_w: 24, selector: false });

/// @function _back_to_users()
/// @desc Returns to the user page, on the current user.
var _back_to_users = function() {
  win_main_activate(MENU_INDEX.NAME_SELECT,, snd_throw);
  selector_index_main = global.user_index;
};
menu_create(MENU_INDEX.NEW_GAME, "", [
  menu_link_side(text_get("menu.new_game"), MENU_INDEX.NEW_GAME_START),
  menu_link_main("{s}" + text_get("menu.options"), MENU_INDEX.OPTIONS),
  menu_link_side("{s}" + text_get("menu.title.stats"), MENU_INDEX.STATS),
  menu_back_item("{s}" + text_get("menu.back"))
], { on_back: _back_to_users });
menu_create(MENU_INDEX.CONTINUE_GAME, "", [
  menu_item(text_get("menu.title.continue"), menu_try_continue),
  menu_link_side("{s}" + text_get("menu.new_game"), MENU_INDEX.NEW_GAME_START),
  menu_link_main("{s}" + text_get("menu.options"), MENU_INDEX.OPTIONS),
  menu_link_side("{s}" + text_get("menu.title.stats"), MENU_INDEX.STATS),
  menu_back_item("{s}" + text_get("menu.back"))
], { on_back: _back_to_users });

/// @function _back_to_user_home()
/// @desc Returns to the main page of the current user.
var _back_to_user_home = function() {
  win_main_activate(menu_user_home(),, snd_throw);
};

/// @function _back_to_start_game()
/// @desc Returns to the Start Game page.
var _back_to_start_game = function() {
  win_options_swap(MENU_INDEX.NEW_GAME_START);
};

menu_create(MENU_INDEX.NEW_GAME_START, text_get("menu.title.start_game"), [
  menu_item(text_get("menu.title.start"), menu_start_game),
  menu_link_swap("{s}" + text_get("menu.title.character"), MENU_INDEX.CHARACTER, { on_draw: menu_draw_character_preview }),
  menu_link_swap("{s}" + text_get("menu.title.bonus_item"), MENU_INDEX.GEAR, { on_draw: menu_draw_gear_preview }),
  menu_link_swap("{s}" + text_get("menu.title.challenges"), MENU_INDEX.CHALLENGES, { on_draw: menu_draw_challenge_skull }),
  menu_back_item("{s}" + text_get("menu.back"))
], { tile_w: 18, on_back: _back_to_user_home });

menu_create(MENU_INDEX.CHARACTER, text_get("menu.title.select_a_character"), [], { tile_w: 18, selector: false, on_back: _back_to_start_game });

var _gear_rows = [];
for (var i = 0; i < array_length(global.gear_info); i++) {
  array_push(_gear_rows, menu_item(text_get(global.gear_info[i].label, global.gear_info[i][$ "label_values"]), menu_pick_gear, { gear: i, on_draw: menu_draw_gear_row }));
}
// Backing out also keeps the highlighted item, like confirming it
menu_create(MENU_INDEX.GEAR, text_get("menu.title.pick_a_bonus_item"), _gear_rows, { tile_w: 18, on_back: function() {
  menu_pick_gear(menu_selected_row());
} });

var _challenge_rows = [menu_back_item(text_get("menu.challenges.back"))];
for (var i = 0; i < array_length(global.challenge_option_info); i++) {
  array_push(_challenge_rows, menu_item(text_get(global.challenge_option_info[i].label), menu_cycle_challenge_option, { option: i, title: menu_challenge_option_title, on_draw: menu_draw_challenge_option }));
}
for (var i = 0; i < array_length(global.challenge_info); i++) {
  array_push(_challenge_rows, menu_item(text_get(global.challenge_info[i].label), menu_toggle_challenge, { challenge: i, title: menu_challenge_title, on_draw: menu_draw_challenge_checkbox }));
}
menu_create(MENU_INDEX.CHALLENGES, text_get("menu.title.enable_challenges"), _challenge_rows, {
  tile_w: 18, y_space: 10, font: global.font_small, text_offset_y: 4,
  on_back: function() {
    win_options_swap(MENU_INDEX.NEW_GAME_START, snd_throw);
  }
});

menu_create(MENU_INDEX.STATS, text_get("menu.title.stats"), [], { tile_w: 22, selector: false, on_back: _back_to_user_home });

menu_create(MENU_INDEX.OPTIONS, text_get("menu.options"), [
  menu_back_item(),
  menu_link_side("{s}" + text_get("menu.title.settings"), MENU_INDEX.SETTINGS),
  menu_link_main("{s}" + text_get("menu.title.controls"), MENU_INDEX.CONTROLS),
  menu_link_main("{s}" + text_get("menu.title.user"), MENU_INDEX.USER),
  menu_link_side("{s}" + text_get("menu.cheats"), MENU_INDEX.CHEATS)
], { on_back: _back_to_user_home });

// Cheats are toggles on the current user, listed from global.cheat_list. Ungrouped cheats go on the Cheats page,
// Followed by a link to each group's own sub-page, in the order the groups first appear in the list.
// Save writes them to the user file; Back puts them back the way they were.
/// @function _save_cheats()
/// @desc Saves the cheats of the current user.
var _save_cheats = function() {
  user_save();
  global.cheats_enabled = cheats_any_enabled(false);
};
var _cheat_page = array_concat([menu_back_item(), menu_cheat_save_item()], menu_cheat_rows());
var _cheat_groups = menu_cheat_groups();
for (var i = 0; i < array_length(_cheat_groups); i++) {
  var _group = _cheat_groups[i];
  var _group_page = menu_new_page_index();
  menu_create(_group_page, text_get(_group), array_concat([menu_back_item(), menu_cheat_save_item()], menu_cheat_rows(_group)), {
    tile_w: 32, visible_rows: MENU_VISIBLE_ROWS, on_save: _save_cheats,
    on_back: function(_sound) {
      win_options_swap(MENU_INDEX.CHEATS, _sound);
    }
  });
  array_push(_cheat_page, menu_link_swap((i == 0 ? "{s}" : "") + text_get(_group), _group_page));
}
menu_create(MENU_INDEX.CHEATS, text_get("menu.cheats"), _cheat_page, {
  tile_w: 25, visible_rows: MENU_VISIBLE_ROWS, parent: MENU_INDEX.OPTIONS, on_save: _save_cheats
});

// "Enable Cheats?" confirmation, shown in place of the cheat page being saved.
cheat_warning_return_page = MENU_INDEX.CHEATS;

/// @function menu_open_cheat_warning()
/// @desc Opens the "Enable Cheats?" page and remembers the page it came from.
menu_open_cheat_warning = function() {
  cheat_warning_return_page = menu_active_index;
  win_options_swap(MENU_INDEX.CHEAT_WARNING, snd_boss_hit);
};

/// @function menu_close_cheat_warning(_confirm)
/// @desc Returns to the cheat page.
/// @param {Bool} _confirm True to save the cheats
menu_close_cheat_warning = function(_confirm) {
  var _page = cheat_warning_return_page;
  menu_active_index = _page;
  menu_win_options_menu_index = _page;
  selector_index_options = 1; // Back on the Save row
  menu_hold_frames = 0;
  if (_confirm)
    menu_save();
  else
    audio_play_sound(snd_throw, 1, false);
};
menu_create(MENU_INDEX.CHEAT_WARNING, text_get("menu.cheats.enable_question"), menu_cheat_warning_rows(), {
  top_y: 140, message_text: CHEAT_WARNING_MSG,
  on_back: function() {
    menu_close_cheat_warning(false);
  }
});

// Settings apply live so they can be previewed; Save writes them to options.ini, Back puts them back
menu_create(MENU_INDEX.SETTINGS, text_get("menu.title.settings"), [
  menu_back_item(),
  menu_save_item(),
  menu_global_slider(text_get("menu.settings.music_volume"), "music_vol", 0, 1, user_update_music_sfx),
  menu_global_slider(text_get("menu.settings.sound_volume"), "sfx_vol", 0, 1, user_update_music_sfx, true),
  menu_global_toggle(text_get("menu.settings.fullscreen"), "fullscreen", function() {
    window_set_fullscreen(global.fullscreen);
  }),
  menu_global_toggle(text_get("menu.settings.speedrunning_mode"), "speedrun"),
  menu_global_toggle(text_get("menu.settings.equip_on_hover"), "hover_equip"),
  menu_global_toggle(text_get("menu.settings.gore"), "gore"),
  menu_global_toggle(text_get("menu.settings.lighting"), "global_lighting"),
  menu_global_toggle(text_get("menu.settings.alt_tab_pause"), "alt_tab_pause"),
  menu_global_toggle(text_get("menu.settings.stair_pause"), "stair_pause"),
  menu_global_toggle(text_get("menu.settings.save_version_check"), "save_version_check"),
  menu_global_toggle(text_get("menu.settings.skip_intro"), "can_skip_title"),
  menu_global_slider(text_get("menu.settings.stick_sens"), "gamepad_analogue_threshold", 0.05, 0.95)
], { tile_w: 32, visible_rows: MENU_VISIBLE_ROWS, parent: MENU_INDEX.OPTIONS, on_save: settings_save_ini });

menu_create(MENU_INDEX.CONTROLS, text_get("menu.title.controls"), [
  menu_back_item(),
  menu_link_side("{s}" + text_get("menu.controls.gamepad"), MENU_INDEX.CONTROLS_GAMEPAD),
  menu_link_side("{s}" + text_get("menu.controls.keyboard"), MENU_INDEX.CONTROLS_KEYBOARD)
], { tile_w: 30, parent: MENU_INDEX.OPTIONS });

menu_create(MENU_INDEX.CONTROLS_GAMEPAD, text_get("menu.controls.remap_gamepad"), [
  menu_back_item(),
  menu_item(text_get("menu.controls.remap"), menu_remap_controls, { input: INPUT_INDEX.GAMEPAD }),
  menu_item(text_get("menu.controls.default"), menu_reset_controls, { input: INPUT_INDEX.GAMEPAD })
], { tile_w: 25, parent: MENU_INDEX.CONTROLS });

menu_create(MENU_INDEX.CONTROLS_KEYBOARD, text_get("menu.controls.remap_keyboard"), [
  menu_back_item(),
  menu_item(text_get("menu.controls.remap"), menu_remap_controls, { input: INPUT_INDEX.KEYBOARD }),
  menu_item(text_get("menu.controls.default"), menu_reset_controls, { input: INPUT_INDEX.KEYBOARD })
], { tile_w: 25, parent: MENU_INDEX.CONTROLS });

menu_create(MENU_INDEX.USER, text_get("menu.title.user"), [
  menu_back_item(),
  menu_item("{s}" + text_get("menu.user.rename"), function() {
    name_entry_rename = true;
    win_options_activate(MENU_INDEX.NEW_USER, snd_throw);
    letter_grid_init();
  }),
  menu_link_side("{s}" + text_get("menu.user.delete"), MENU_INDEX.USER_DELETE, snd_throw)
], { parent: MENU_INDEX.OPTIONS });

menu_create(MENU_INDEX.USER_DELETE, text_get("menu.user.delete_question"), [
  menu_back_item(text_get("menu.user.no")),
  menu_item(text_get("menu.user.yes"), function() {
    user_delete();
    win_main_activate(MENU_INDEX.NAME_SELECT, true, snd_kinstone_connect);
  })
], { tile_w: 10, parent: MENU_INDEX.USER });

#endregion

win_main_activate(menu_win_main_menu_index);

depth = -100;

var _menu_music = audio_play_sound(mus_fairy_main, 1, true);
audio_sound_gain(_menu_music, 0.5, 0);

/// @function menu_start_game()
/// @desc Starts a new run. Speedruns also get a new order of dungeons.
/// @self Id.Instance
function menu_start_game() {
  if (global.speedrun) {
    reshuffle_dungeon_sequence();
  }
  audio_stop_all();
  audio_play_sound(snd_text_done, 1, false);
  user_load_personal_best();
  room_goto(rm_dungeon);
}

/// @function win_main_activate(_menu_index, [_reset_selector], [_sound])
/// @desc Opens a page in the main (left) window and slides the windows into place.
/// @self Id.Instance
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
/// @param {Bool} [_reset_selector] True to move the selector back to the first row
/// @param {Asset.GMSound} [_sound] Sound to play
function win_main_activate(_menu_index, _reset_selector = true, _sound = snd_text_done) {
  menu_win_main_active = true;
  menu_win_main_menu_index = _menu_index;

  menu_win_main_x_end = menu_win_main_x_default;

  menu_win_main_shift = true;
  menu_win_main_shift_dir = 1;

  menu_win_options_active = false;

  menu_active = false;
  menu_active_index = _menu_index;

  menu_win_inst_main.sprite_index = spr_menu_win;
  menu_win_inst_title1.sprite_index = spr_menu_win;
  menu_win_inst_options.visible = false;
  menu_win_inst_title2.visible = false;

  if (_reset_selector) {
    selector_index_main = 0;
    menu_scroll[_menu_index] = 0;
  }

  audio_play_sound(_sound, 1, false);
}

/// @function win_main_set_x(_x)
/// @desc Moves the main window together with its title.
/// @self Id.Instance
/// @param {Real} _x X position on screen
function win_main_set_x(_x) {
  menu_win_inst_main.x = _x;
  menu_win_inst_title1.x = _x;
}

/// @function win_options_activate(_menu_index, [_sound])
/// @desc Opens a page in the options (right) window and slides the windows into place.
/// @self Id.Instance
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
/// @param {Asset.GMSound} [_sound] Sound to play
function win_options_activate(_menu_index, _sound = snd_text_done) {
  menu_active_index = _menu_index;

  menu_win_options_menu_index = _menu_index;
  menu_win_options_active = true;

  var _scr_w = camera_get_view_width(view_camera[0]);

  menu_win_inst_options.W = menu_tile_w[_menu_index] * 8;

  menu_win_main_x_end = (_scr_w - (menu_win_inst_main.W + menu_win_inst_options.W + 8)) / 2;

  menu_win_inst_options.x = menu_win_main_x_end + menu_win_inst_main.W + 8;

  menu_win_inst_title2.W = menu_win_inst_options.W;
  menu_win_inst_title2.x = menu_win_inst_options.x;

  menu_win_inst_main.sprite_index = spr_menu_win_innactive;
  menu_win_inst_title1.sprite_index = spr_menu_win_innactive;
  menu_win_inst_options.visible = false;
  menu_win_inst_title2.visible = false;

  menu_win_main_active = false;
  menu_win_main_shift = true;
  menu_win_main_shift_dir = menu_win_main_x_end >= menu_win_inst_main.x ? 1 : -1;

  menu_active = false;

  selector_index_options = 0;
  menu_scroll[_menu_index] = 0;
  menu_hold_frames = 0;

  audio_play_sound(_sound, 1, false);
}

/// @function win_options_swap(_menu_index, [_sound])
/// @desc Swaps the options window to another page without sliding the windows again (e.g. Start Game to
/// Character).
/// @self Id.Instance
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
/// @param {Asset.GMSound} [_sound] Sound to play
function win_options_swap(_menu_index, _sound = snd_text_done) {
  menu_active_index = _menu_index;
  menu_win_options_menu_index = _menu_index;
  selector_index_options = 0;
  menu_scroll[_menu_index] = 0;
  menu_hold_frames = 0;
  audio_play_sound(_sound, 1, false);
}

/// @function menu_bind(_fn)
/// @desc Binds a function to the calling menu, so it can use the menu's variables.
/// @self Id.Instance
/// @param {Function} _fn Function to bind
/// @return {Function} The bound function, or the value itself if it is not a function
function menu_bind(_fn) {
  return is_callable(_fn) ? method(self, _fn) : _fn;
}

/// @function menu_create(_menu_index, _title, _items, [_config])
/// @desc Creates a menu page and lays out its rows. The settings in _config, with their defaults:
///   - tile_w (20): width of the options window, in tiles
///   - selector (true): draws the selector arrow and allows moving it
///   - y_space (16): pixels between rows
///   - visible_rows (all): rows shown at once; the rest scroll
///   - font, text_offset_y: font and y offset of the row labels
///   - parent: page in the main window that Back returns to, keeping its selector
///   - on_back(sound): called by Back and Save if there is no parent; it should play the sound
///   - on_save(): called by the Save row to write the values to disk
///   - top_y (MENU_TOP_Y): y position of the first row
///   Anything else is kept in menu_config for the menu object's own use.
/// @self Id.Instance
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
/// @param {String} _title Title of the page
/// @param {Array} _items Rows built with menu_item and friends. Pages drawn by hand (name entry,
/// stats...) pass []
/// @param {Struct} [_config] Optional page settings
function menu_create(_menu_index, _title, _items, _config = {}) {
  var _count = array_length(_items);

  menu[_menu_index] = _items;
  menu_count[_menu_index] = _count;
  menu_title[_menu_index] = _title;
  menu_tile_w[_menu_index] = _config[$ "tile_w"] ?? 20;
  menu_selector[_menu_index] = _config[$ "selector"] ?? true;
  menu_visible_rows[_menu_index] = min(_config[$ "visible_rows"] ?? _count, _count);
  menu_font[_menu_index] = _config[$ "font"] ?? global.menu_font;
  menu_text_offset_y[_menu_index] = _config[$ "text_offset_y"] ?? 0;
  menu_parent[_menu_index] = _config[$ "parent"];
  menu_on_back[_menu_index] = menu_bind(_config[$ "on_back"]);
  menu_on_save[_menu_index] = menu_bind(_config[$ "on_save"]);
  menu_snapshot[_menu_index] = undefined;
  menu_scroll[_menu_index] = 0;
  menu_config[_menu_index] = _config;

  // Unscrolled row positions; menu_row_y applies the scroll
  var _y_space = _config[$ "y_space"] ?? 16;
  var _y = _config[$ "top_y"] ?? MENU_TOP_Y;
  menu_y[_menu_index] = array_create(_count);
  for (var i = 0; i < _count; i++) {
    if (i > 0)
      _y += _y_space + (_items[i].gap ? 8 : 0);
    menu_y[_menu_index][i] = _y;
  }
}

/// @function menu_new_page_index()
/// @desc Returns a free page index for pages that have no MENU_INDEX entry.
/// @self Id.Instance
/// @return {Real} The index
function menu_new_page_index() {
  var _used = variable_instance_exists(id, "menu") ? array_length(menu) : 0;
  return max(_used, MENU_INDEX.FIRST_GENERATED);
}

/// @function menu_move_selector(_menu_index, _index, _dir)
/// @desc Moves the selector of a page, wrapping around, and scrolls to keep it visible.
/// @self Id.Instance
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
/// @param {Real} _index Current index
/// @param {Real} _dir Rows to move (-1 or 1)
/// @return {Real} New index of the selected row
function menu_move_selector(_menu_index, _index, _dir) {
  var _count = menu_count[_menu_index];
  _index = (_index + _dir + _count) mod _count;

  var _visible = menu_visible_rows[_menu_index];
  var _scroll = menu_scroll[_menu_index];
  if (_index < _scroll)
    _scroll = _index;
  if (_index >= _scroll + _visible)
    _scroll = _index - _visible + 1;
  menu_scroll[_menu_index] = clamp(_scroll, 0, _count - _visible);

  audio_play_sound(snd_text, 1, false);
  return _index;
}

/// @function menu_take_snapshot(_menu_index)
/// @desc Remembers the values of a page, so Back can restore them.
/// @self Id.Instance
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
function menu_take_snapshot(_menu_index) {
  var _values = array_create(menu_count[_menu_index], undefined);
  for (var i = 0; i < menu_count[_menu_index]; i++) {
    var _row = menu[_menu_index][i];
    if (menu_row_has_value(_row))
      _values[i] = _row.get(_row);
  }
  menu_snapshot[_menu_index] = _values;
}

/// @function menu_has_changes(_menu_index)
/// @desc Checks whether any value of a page differs from its snapshot.
/// @self Id.Instance
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
/// @return {Bool} True if there are unsaved changes
function menu_has_changes(_menu_index) {
  var _snapshot = menu_snapshot[_menu_index];
  if (_snapshot == undefined)
    return false;
  for (var i = 0; i < menu_count[_menu_index]; i++) {
    var _row = menu[_menu_index][i];
    if (menu_row_has_value(_row) && _row.get(_row) != _snapshot[i])
      return true;
  }
  return false;
}

/// @function menu_restore_snapshot(_menu_index)
/// @desc Restores the values that changed since the snapshot. It goes through each row's set function, so
/// side effects such as the volume are applied again.
/// @self Id.Instance
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
function menu_restore_snapshot(_menu_index) {
  var _snapshot = menu_snapshot[_menu_index];
  if (_snapshot == undefined)
    return;
  for (var i = 0; i < menu_count[_menu_index]; i++) {
    var _row = menu[_menu_index][i];
    if (menu_row_has_value(_row) && _row.get(_row) != _snapshot[i])
      _row.set(_snapshot[i], _row);
  }
}

/// @function menu_back()
/// @desc Leaves the active page and discards unsaved changes.
/// @self Id.Instance
function menu_back() {
  menu_restore_snapshot(menu_active_index);
  menu_leave();
}

/// @function menu_save()
/// @desc Saves the active page and every page it was opened from, then leaves it. For example, Options >
/// Cheats in the pause menu saves both. The saved values become the new snapshot.
/// @self Id.Instance
function menu_save() {
  for (var i = 0; i < array_length(menu_snapshot); i++) {
    if (menu_snapshot[i] == undefined && i != menu_active_index)
      continue;
    if (menu_on_save[i] != undefined)
      menu_on_save[i]();
    if (menu_snapshot[i] != undefined)
      menu_take_snapshot(i);
  }
  menu_leave(snd_item_get);
}

/// @function menu_leave([_sound])
/// @desc Goes to the parent of the active page, or runs its on_back function.
/// @self Id.Instance
/// @param {Asset.GMSound} [_sound] Sound to play; Back and Save sound different
function menu_leave(_sound = snd_throw) {
  var _menu_index = menu_active_index;
  menu_snapshot[_menu_index] = undefined;
  if (menu_parent[_menu_index] != undefined)
    win_main_activate(menu_parent[_menu_index], false, _sound);
  else if (menu_on_back[_menu_index] != undefined)
    menu_on_back[_menu_index](_sound);
}

/// @function menu_draw_scroll_arrows(_menu_index, _x, _top_y, _bottom_y)
/// @desc Draws arrows when rows are scrolled out of view: one pointing up above the rows, one pointing
/// down below them.
/// @self Id.Instance
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
/// @param {Real} _x Center of the arrows
/// @param {Real} _top_y Top of the rows
/// @param {Real} _bottom_y Bottom of the rows
function menu_draw_scroll_arrows(_menu_index, _x, _top_y, _bottom_y) {
  var _scroll = menu_scroll[_menu_index];
  draw_set_color(c_white);
  if (_scroll > 0)
    draw_triangle(_x - 4, _top_y - 4, _x + 4, _top_y - 4, _x, _top_y - 10, false);
  if (_scroll + menu_visible_rows[_menu_index] < menu_count[_menu_index])
    draw_triangle(_x - 4, _bottom_y, _x + 4, _bottom_y, _x, _bottom_y + 6, false);
}

/// @function menu_select_user(_row)
/// @desc Selects a user slot: asks for a name if it is empty, otherwise checks the user data and opens
/// the user's main page.
/// @self Id.Instance
/// @param {Struct} _row Menu row struct, as made by menu_item
function menu_select_user(_row) {
  global.user_index = _row.user;

  if (global.users[global.user_index].Name == "") {
    win_options_activate(MENU_INDEX.NEW_USER);
    letter_grid_init();
    return;
  }

  var _sound = snd_text_done;
  switch (user_verify_integrity()) {
    case 1:
      error_msg_inst = msg_box(text_get("message.keyboard_profile_error"),,,, 80);
      _sound = snd_error;
      break;
    case 2:
      error_msg_inst = msg_box(text_get("message.gamepad_profile_error"),,,, 80);
      _sound = snd_error;
      break;
  }
  // On the title screen, cheats count as on when this user has any saved
  global.cheats_enabled = cheats_any_enabled(false);
  win_main_activate(menu_user_home(),, _sound);
  menu_title[MENU_INDEX.CONTINUE_GAME] = global.users[global.user_index].Name;
  menu_title[MENU_INDEX.NEW_GAME] = global.users[global.user_index].Name;
  input_profile_import(global.users[global.user_index].InputProfile_Gamepad, "gamepad");
  input_profile_import(global.users[global.user_index].InputProfile_Keyboard, "keyboard");
  bindings_get_icons(INPUT_INDEX.GAMEPAD);
  bindings_get_icons(INPUT_INDEX.KEYBOARD);
}

/// @function menu_try_continue()
/// @desc Continues the saved game, or shows an error if another version of the game made the save.
/// @self Id.Instance
function menu_try_continue() {
  if (!global.save_version_check || global.users[global.user_index].SaveData.GameVersion == VERSION) {
    menu_continue_game();
  } else {
    error_msg_inst = msg_box(text_get("message.save_version_error"),, snd_error,, 80);
  }
}

/// @function menu_draw_options_page(_options_title)
/// @desc Draws the rows of an options page.
/// @self Id.Instance
/// @param {String} _options_title Title of the page
/// @return {String} Title of the page
function menu_draw_options_page(_options_title) {
  var _page = menu_win_options_menu_index;
  var _win_x = menu_win_inst_options.x;
  var _changed = menu_has_changes(_page);
  if (_changed)
    _options_title = text_get("menu.unsaved_title", [_options_title]);

  var _msg = menu_config[_page][$ "message_text"];
  if (_msg != undefined) {
    menu_draw_message(_msg, _win_x + 16, MENU_TOP_Y, menu_win_inst_options.W - 32);
    draw_set_font(global.menu_font);
  }

  for (var i = 0; i < menu_count[_page]; i++) {
    if (!menu_is_row_visible(_page, i))
      continue;
    var _row = menu[_page][i];
    var _row_y = menu_row_y(_page, i);

    var _label = menu_row_label(_row, _changed);
    draw_set_font(menu_font[_page]);
    draw_text(_win_x + 32, _row_y + menu_text_offset_y[_page], _label);
    var _label_right = _win_x + 32 + string_width(_label);
    draw_set_font(global.menu_font);

    if (menu_row_has_value(_row))
      menu_draw_row_value(_row, _label_right, _win_x + menu_win_inst_options.W - 16, _row_y);
    if (_row.on_draw != undefined)
      _row.on_draw(_row, _win_x, _row_y);
  }
  menu_draw_scroll_arrows(_page, _win_x + menu_win_inst_options.W - 16, MENU_TOP_Y, menu_win_inst_options.y + menu_win_inst_options.H - 22);

  var _selected = menu_count[_page] > 0 ? menu[_page][selector_index_options] : undefined;
  if (_selected != undefined && _selected.title != undefined)
    _options_title = _selected.title(_selected);

  return _options_title;
}

/// @function menu_draw_new_user()
/// @desc Draws the letters and the name of the new user page.
/// @self Id.Instance
function menu_draw_new_user() {
  // letters
  draw_set_halign(fa_center);
  draw_set_valign(fa_center);
  var _chr = 0;
  for (var _y = 0; _y < global.letter_grid_rows; _y++) {
    if (_y == global.letter_grid_rows - 1) {
      draw_set_halign(fa_left);
      draw_set_valign(fa_left);
    }

    for (var _x = 0; _x < global.letter_grid_columns; _x++) {
      var _letter = global.new_user_chr_map[_chr];
      var _pos_x = letter_grid_x + (_x * global.letter_grid_spacing_w) + (_y < global.letter_grid_rows - 1 ? 3 : 0);
      var _pos_y = letter_grid_y + (_y * global.letter_grid_spacing_h) + (_y < global.letter_grid_rows - 1 ? 8 : 0);
      switch (_letter) {
        case "!":
          draw_text(_pos_x, _pos_y, text_get("menu.name_entry.ok"));
          break;
        case "@":
          draw_text(_pos_x, _pos_y, "");
          break;
        case "#":
          draw_text(_pos_x, _pos_y, text_get("menu.name_entry.back"));
          break;
        case "$":
          draw_text(_pos_x, _pos_y, "");
          break;
        default:
          draw_text(_pos_x, _pos_y, _letter);
          break;
      }
      _chr++;
    }
  }

  // crosshair
  letter_grid_draw_cross_hair_h();
  letter_grid_draw_cross_hair_v();
}

/// @function menu_draw_stats()
/// @desc Draws the statistics page.
/// @self Id.Instance
function menu_draw_stats() {
  draw_set_halign(fa_right);

  var _pos_x = menu_win_inst_options.x + 112;
  var _pos_y = menu_win_inst_options.y + 14;
  var _stats = global.users[global.user_index].Stats;

  draw_text(_pos_x, _pos_y, text_get("menu.stats.games_played"));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, text_get("menu.stats.games_won"));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, text_get("menu.stats.deaths"));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, text_get("menu.stats.monsters_killed"));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, text_get("menu.stats.rupees_collected"));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, text_get("menu.stats.treasures_opened"));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, text_get("menu.stats.best_time"));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, text_get("menu.stats.sum_of_best_floors"));
  _pos_y += 16;

  // Compute sum of best
  if (!(array_contains(_stats[STAT.BEST_SEGMENTS], 0)) && (so_b_debounce == false)) {
    sum_of_best = 0;
    for (var i = 0; i < 13; i++) {
      sum_of_best += _stats[STAT.BEST_SEGMENTS][i];
    }
    so_b_debounce = true;
  }

  draw_set_halign(fa_left);
  _pos_x = menu_win_inst_options.x + 116;
  _pos_y = menu_win_inst_options.y + 14;
  draw_text(_pos_x, _pos_y, string(_stats[STAT.GAMES_PLAYED]));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, string(_stats[STAT.GAMES_WON]));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, string(_stats[STAT.DEATHS]));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, string(_stats[STAT.MONSTERS]));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, string(_stats[STAT.RUPEES]));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, string(_stats[STAT.TREASURES]));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, _stats[STAT.BEST_TIME] == 0 ? "0" : time_str(_stats[STAT.BEST_TIME]));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, array_contains(_stats[STAT.BEST_SEGMENTS], 0) ? "0" : time_str(sum_of_best));
  _pos_y += 16;
}

/// @function menu_draw_controls_gamepad(_options_title)
/// @desc Draws the gamepad controls page.
/// @self Id.Instance
/// @param {String} _options_title Title of the page
/// @return {String} Title of the page
function menu_draw_controls_gamepad(_options_title) {
  draw_set_halign(fa_right);

  var _pos_x = menu_win_inst_options.x + 136;
  var _pos_y = menu_win_inst_options.y + 14;

  draw_text(_pos_x, _pos_y, text_get("menu.controls.gamepad.sword"));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.gamepad.action"));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.gamepad.item"));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.gamepad.map"));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.gamepad.strafe"));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.gamepad.inventory"));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.gamepad.menu"));
  _pos_y += 16;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.gamepad.hud"));
  _pos_y += 16;

  draw_set_halign(fa_left);
  _pos_x = menu_win_inst_options.x + 140;
  _pos_y = menu_win_inst_options.y + 14;

  for (var i = 0; i < global.binding_icon_count[INPUT_INDEX.GAMEPAD]; i++) {
    if (bindings_remap) {
      _options_title = text_get("menu.controls.backspace_to_skip");
      if (i == global.binding_remap_verb_index)
        draw_rectangle(_pos_x, _pos_y, _pos_x + 36, _pos_y + 15, false);
      else
        draw_text(_pos_x, _pos_y, global.binding_icons[INPUT_INDEX.GAMEPAD][i]);
    } else {
      draw_text(_pos_x, _pos_y, global.binding_icons[INPUT_INDEX.GAMEPAD][i]);
    }

    _pos_y += 16;
  }

  return _options_title;
}

/// @function menu_draw_controls_keyboard(_options_title)
/// @desc Draws the keyboard controls page.
/// @self Id.Instance
/// @param {String} _options_title Title of the page
/// @return {String} Title of the page
function menu_draw_controls_keyboard(_options_title) {
  draw_set_halign(fa_right);
  draw_set_font(global.font_small);

  var _pos_x = menu_win_inst_options.x + 136;
  var _pos_y = menu_win_inst_options.y + 22;
  var _text_sep = 9;

  draw_text(_pos_x, _pos_y, text_get("menu.controls.keyboard.up"));
  _pos_y += _text_sep;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.keyboard.down"));
  _pos_y += _text_sep;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.keyboard.left"));
  _pos_y += _text_sep;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.keyboard.right"));
  _pos_y += _text_sep;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.keyboard.sword"));
  _pos_y += _text_sep;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.keyboard.action"));
  _pos_y += _text_sep;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.keyboard.item"));
  _pos_y += _text_sep;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.keyboard.map"));
  _pos_y += _text_sep;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.keyboard.strafe"));
  _pos_y += _text_sep;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.keyboard.inventory"));
  _pos_y += _text_sep;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.keyboard.menu"));
  _pos_y += _text_sep;
  draw_text(_pos_x, _pos_y, text_get("menu.controls.keyboard.hud"));
  _pos_y += _text_sep;

  draw_set_halign(fa_left);
  _pos_x = menu_win_inst_options.x + 140;
  _pos_y = menu_win_inst_options.y + 22;

  for (var i = 0; i < global.binding_icon_count[INPUT_INDEX.KEYBOARD]; i++) {
    var _binding_icon = string_upper(global.binding_icons[INPUT_INDEX.KEYBOARD][i]);
    _binding_icon = string_replace(_binding_icon, "empty", "");

    if (bindings_remap) {
      _options_title = text_get("menu.controls.backspace_to_skip");
      if (i == global.binding_remap_verb_index)
        draw_rectangle(_pos_x, _pos_y, _pos_x + 36, _pos_y + 5, false);
      else
        draw_text(_pos_x, _pos_y, _binding_icon);
    } else {
      draw_text(_pos_x, _pos_y, _binding_icon);
    }

    _pos_y += _text_sep;
  }

  return _options_title;
}

/// @function menu_step_new_user(_input_menu_input, _input_menu_back)
/// @desc Moves the cursor of the new user page, and types the name.
/// @self Id.Instance
/// @param {Bool} _input_menu_input True when the confirm button was pressed
/// @param {Bool} _input_menu_back True when the back button was pressed
/// @return {Bool} True if the caller has to stop here
function menu_step_new_user(_input_menu_input, _input_menu_back) {
  var _key_up = input_check("menu_up");
  var _key_down = input_check("menu_down");
  var _key_left = input_check("menu_left");
  var _key_right = input_check("menu_right");

  if (name_entry_cross_x != name_entry_cross_move_end_x) {
    name_entry_cross_x += (name_entry_cross_move_v * name_entry_cross_move_dir_x);

    switch (name_entry_cross_move_dir_x) {
      case 1: // Moving right
        if (name_entry_cross_x >= name_entry_cross_move_end_x) {
          if (_key_right && letter_grid_get_grid_x(name_entry_cross_move_end_x) < global.letter_grid_columns - 1) {
            name_entry_cross_move_end_x += global.letter_grid_spacing_w;
          } else {
            name_entry_cross_x = name_entry_cross_move_end_x;
            name_entry_cross_rebound_x = false;
          }
        } else if (!_key_right && !name_entry_cross_rebound_x && name_entry_cross_x <= name_entry_cross_move_end_x - 8) {
          name_entry_cross_move_end_x -= global.letter_grid_spacing_w;
          name_entry_cross_move_dir_x = -1;
          name_entry_cross_rebound_x = true;
        }
        break;

      case -1: // Moving left
        if (name_entry_cross_x <= name_entry_cross_move_end_x) {
          if (_key_left && name_entry_cross_grid_x > 0) {
            name_entry_cross_move_end_x -= global.letter_grid_spacing_w;
          } else {
            name_entry_cross_x = name_entry_cross_move_end_x;
            name_entry_cross_rebound_x = false;
          }
        } else if (!_key_left && !name_entry_cross_rebound_x && name_entry_cross_x >= name_entry_cross_move_end_x + 8) {
          name_entry_cross_move_end_x += global.letter_grid_spacing_w;
          name_entry_cross_move_dir_x = 1;
          name_entry_cross_rebound_x = true;
        }
        break;
    }
  } else {
    if (_key_right && name_entry_cross_grid_x < global.letter_grid_columns - 1) {
      name_entry_cross_move_dir_x = 1;
      name_entry_cross_move_end_x += global.letter_grid_spacing_w;
    }
    if (_key_left && name_entry_cross_grid_x > 0) {
      name_entry_cross_move_dir_x = -1;
      name_entry_cross_move_end_x -= global.letter_grid_spacing_w;
    }
  }

  if (name_entry_cross_y != name_entry_cross_move_end_y) {
    name_entry_cross_y += (name_entry_cross_move_v * name_entry_cross_move_dir_y);

    switch (name_entry_cross_move_dir_y) {
      case 1: // Moving down
        if (name_entry_cross_y >= name_entry_cross_move_end_y) {
          if (_key_down && letter_grid_get_grid_y(name_entry_cross_move_end_y) < global.letter_grid_rows - 1) {
            name_entry_cross_move_end_y += global.letter_grid_spacing_h;
          } else {
            name_entry_cross_y = name_entry_cross_move_end_y;
            name_entry_cross_rebound_y = false;
          }
        } else if (!_key_down && !name_entry_cross_rebound_y && name_entry_cross_y <= name_entry_cross_move_end_y - 13) {
          name_entry_cross_move_end_y -= global.letter_grid_spacing_h;
          name_entry_cross_move_dir_y = -1;
          name_entry_cross_rebound_y = true;
        }
        break;

      case -1: // Moving up
        if (name_entry_cross_y <= name_entry_cross_move_end_y) {
          if (_key_up && name_entry_cross_grid_y > 0) {
            name_entry_cross_move_end_y -= global.letter_grid_spacing_h;
          } else {
            name_entry_cross_y = name_entry_cross_move_end_y;
            name_entry_cross_rebound_y = false;
          }
        } else if (!_key_up && !name_entry_cross_rebound_y && name_entry_cross_y >= name_entry_cross_move_end_y + 13) {
          name_entry_cross_move_end_y += global.letter_grid_spacing_h;
          name_entry_cross_move_dir_y = 1;
          name_entry_cross_rebound_y = true;
        }
        break;
    }
  } else {
    if (_key_down && name_entry_cross_grid_y < global.letter_grid_rows - 1) {
      name_entry_cross_move_dir_y = 1;
      name_entry_cross_move_end_y += global.letter_grid_spacing_h;
    }
    if (_key_up && name_entry_cross_grid_y > 0) {
      name_entry_cross_move_dir_y = -1;
      name_entry_cross_move_end_y -= global.letter_grid_spacing_h;
    }
  }

  name_entry_cross_grid_x = letter_grid_get_grid_x(name_entry_cross_x);
  name_entry_cross_grid_y = letter_grid_get_grid_y(name_entry_cross_y);

  if (name_entry_name == "")
    menu_title[menu_win_options_menu_index] = text_get("menu.title.register_your_name");
  else
    menu_title[menu_win_options_menu_index] = name_entry_name;

  if (_input_menu_input) {
    var _letter = letter_grid_get_letter();

    switch (_letter) {
      default:
        if (string_length(name_entry_name) < 8) {
          name_entry_name += _letter;
          audio_play_sound(snd_text, 1, false);
        }
        break;

      case "!":
      case "@": // Ok

        if (name_entry_name == "") {
          audio_play_sound(snd_error, 1, false);
          break;
        }
        if (name_entry_rename) {
          global.users[global.user_index].Name = name_entry_name;
        } else {
          global.users[global.user_index] = new user_create();
          global.users[global.user_index].Name = name_entry_name;
          dungeon_seq_init(global.user_index);
        }

        user_save();
        win_main_activate(MENU_INDEX.NAME_SELECT,, snd_kinstone_connect);
        selector_index_main = global.user_index;
        name_entry_rename = false;
        break;

      case "#":
      case "$": // Back
        win_main_activate(MENU_INDEX.NAME_SELECT,, snd_throw);
        break;
    }

    input_clear_momentary(true);

    return true;
  }

  if (name_entry_name != "" && _input_menu_back) {
    name_entry_name = string_copy(name_entry_name, 1, string_length(name_entry_name) - 1);
    input_clear_momentary(true);
    return true;
  }

  return false;
}

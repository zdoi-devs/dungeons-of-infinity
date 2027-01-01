// Feather disable GM2064

/// @function menu_start_game()
/// @desc Starts a new run. Speedruns also get a new order of dungeons.
/// @self Id.Instance
function menu_start_game() {
  if (global.speedrun) {
    reshuffle_dungeon_sequence();
  }
  sound_stop_all();
  sound_play(SND_TEXT_DONE);
  user_load_personal_best();
  room_goto(rm_dungeon);
}

/// @function win_main_activate(_menu_index, [_reset_selector], [_sound])
/// @desc Opens a page in the main (left) window and slides the windows into place.
/// @self Id.Instance
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
/// @param {Bool} [_reset_selector] True to move the selector back to the first row
/// @param {String} [_sound] Sound to play
function win_main_activate(_menu_index, _reset_selector = true, _sound = SND_TEXT_DONE) {
  menu_win_main_active = true;
  menu_win_main_menu_index = _menu_index;

  // The options window closes, so the main window slides back to the middle.
  // Input stays off until it arrives (see the Step event)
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

  sound_play(_sound);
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
/// @param {String} [_sound] Sound to play
function win_options_activate(_menu_index, _sound = SND_TEXT_DONE) {
  menu_active_index = _menu_index;

  menu_win_options_menu_index = _menu_index;
  menu_win_options_active = true;

  var _scr_w = camera_get_view_width(view_camera[0]);

  menu_win_inst_options.W = menu_tile_w[_menu_index] * 8;

  // Center both windows on screen as a pair, with a gap of 8 pixels
  menu_win_main_x_end = (_scr_w - (menu_win_inst_main.W + menu_win_inst_options.W + 8)) / 2;

  menu_win_inst_options.x = menu_win_main_x_end + menu_win_inst_main.W + 8;

  menu_win_inst_title2.W = menu_win_inst_options.W;
  menu_win_inst_title2.x = menu_win_inst_options.x;

  // The options window stays hidden while the main window makes room for it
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

  sound_play(_sound);
}

/// @function win_options_swap(_menu_index, [_sound])
/// @desc Swaps the options window to another page without sliding the windows again (e.g. Start Game to
/// Character).
/// @self Id.Instance
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
/// @param {String} [_sound] Sound to play
function win_options_swap(_menu_index, _sound = SND_TEXT_DONE) {
  menu_active_index = _menu_index;
  menu_win_options_menu_index = _menu_index;
  selector_index_options = 0;
  menu_scroll[_menu_index] = 0;
  menu_hold_frames = 0;
  sound_play(_sound);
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
///   - tile_w (20): width of the options window, in tiles. Pages opened by menu_link_swap keep the width of the
///     page before them
///   - selector (true): draws the selector arrow and allows moving it
///   - y_space (16): pixels between rows
///   - visible_rows (all): rows shown at once; the rest scroll
///   - font, text_offset_y: font and y offset of the row labels
///   - parent: page in the main window that Back returns to, keeping its selector
///   - on_back(sound): called by Back and Save if there is no parent; it should play the sound
///   - on_save(): called by the Save row to write the values to disk
///   - warns_unsaved: true to ask before Back discards unsaved changes. Only for pages in the options window
///   - top_y (MENU_TOP_Y): y position of the first row
///   - columns: names of the columns, for rows made by menu_cells_row. They are drawn above the first row, which
///     moves down to make room
///   - column_w (MENU_COLUMN_W): pixels between the columns
///   - shows_description: true to explain the selected row at the bottom, see menu_draw_description. Leave
///     MENU_DESCRIPTION_H pixels for it below the rows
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
  if (_config[$ "columns"] != undefined)
    _y += MENU_COLUMN_NAMES_H;
  menu_top_y[_menu_index] = _y;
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

  sound_play(SND_TEXT);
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
/// @desc Leaves the active page and discards unsaved changes. Pages with warns_unsaved ask first.
/// @self Id.Instance
function menu_back() {
  if ((menu_config[menu_active_index][$ "warns_unsaved"] ?? false) && menu_has_changes(menu_active_index)) {
    menu_open_unsaved_warning();
    exit;
  }

  menu_restore_snapshot(menu_active_index);
  menu_leave();
}

/// @function menu_save()
/// @desc Saves the active page and every page it was opened from, then leaves it. For example, Options >
/// Cheats in the pause menu saves both. The saved values become the new snapshot.
/// @self Id.Instance
function menu_save() {
  // Pages keep their snapshot until they are left, so the ones that have one are the pages that are
  // still open behind this one
  for (var i = 0; i < array_length(menu_snapshot); i++) {
    if (menu_snapshot[i] == undefined && i != menu_active_index)
      continue;
    if (menu_on_save[i] != undefined)
      menu_on_save[i]();
    if (menu_snapshot[i] != undefined)
      menu_take_snapshot(i);
  }
  menu_leave(SND_ITEM_GET);
}

/// @function menu_leave([_sound])
/// @desc Goes to the parent of the active page, or runs its on_back function.
/// @self Id.Instance
/// @param {String} [_sound] Sound to play; Back and Save sound different
function menu_leave(_sound = SND_THROW) {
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

  var _sound = SND_TEXT_DONE;
  switch (user_verify_integrity()) {
    case 1:
      error_msg_inst = msg_box(text_get("message.keyboard_profile_error"),,,, 80);
      _sound = SND_ERROR;
      break;
    case 2:
      error_msg_inst = msg_box(text_get("message.gamepad_profile_error"),,,, 80);
      _sound = SND_ERROR;
      break;
  }
  // On the title screen, cheats count as on when this user has any saved
  global.cheats_enabled = cheats_any_enabled(false);
  win_main_activate(menu_user_home(),, _sound);
  menu_title[MENU_INDEX.CONTINUE_GAME] = global.users[global.user_index].Name;
  menu_title[MENU_INDEX.NEW_GAME] = global.users[global.user_index].Name;
  input_profile_import(global.users[global.user_index].InputProfile_Gamepad, "gamepad");
  bindings_restore_letters();
  input_profile_import(global.users[global.user_index].InputProfile_Keyboard, "keyboard");
  bindings_restore_menu_keys();
}

/// @function menu_try_continue()
/// @desc Continues the saved game, or shows an error if another version of the game made the save.
/// @self Id.Instance
function menu_try_continue() {
  if (!global.save_version_check || global.users[global.user_index].SaveData.GameVersion == VERSION) {
    menu_continue_game();
  } else {
    error_msg_inst = msg_box(text_get("message.save_version_error"),, SND_ERROR,, 80);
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
  var _value_right = _win_x + menu_win_inst_options.W - 16;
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

    // The first visible row has nothing above it to be set apart from
    if (_row.has_separator && i > menu_scroll[_page])
      menu_draw_separator(menu_win_inst_options.sprite_index, 1, _win_x + 5, _win_x + menu_win_inst_options.W - 5, _row_y - 7);

    var _label = menu_row_label(_row, _changed);
    draw_set_font(menu_font[_page]);
    draw_set_color(_row.color);
    draw_text(_win_x + 32, _row_y + menu_text_offset_y[_page], _label);
    draw_set_color(c_white);
    draw_set_font(global.menu_font);

    if (menu_row_is_binding(_row))
      menu_draw_bindings(_row, _value_right, _row_y, i == selector_index_options);
    else if (menu_row_has_cells(_row))
      menu_draw_cells(_row, _value_right, _row_y, i == selector_index_options);
    else if (menu_row_has_value(_row))
      menu_draw_row_value(_row, _value_right, _row_y);
    if (_row.on_draw != undefined)
      _row.on_draw(_row, _win_x, _row_y);
  }
  menu_draw_column_names(_page, _value_right, menu_top_y[_page]);

  var _selected = menu_count[_page] > 0 ? menu[_page][selector_index_options] : undefined;
  var _bottom = menu_win_inst_options.y + menu_win_inst_options.H;
  var _arrow_y = _bottom - 22;
  if (_selected != undefined && (menu_config[_page][$ "shows_description"] ?? false)) {
    // The border of the window is 5 pixels wide, and the first one is the same color as the background
    _bottom -= 5;
    _arrow_y = _bottom - MENU_DESCRIPTION_H - 9;
    menu_draw_description(_selected, menu_win_inst_options.sprite_index, 1, _win_x + 5,
      _win_x + menu_win_inst_options.W - 5, _bottom);
  }
  menu_draw_scroll_arrows(_page, _value_right, menu_top_y[_page], _arrow_y);

  if (_selected != undefined && _selected.title != undefined)
    _options_title = _selected.title(_selected);

  return _options_title;
}

/// @function menu_draw_main_page(_main_title)
/// @desc Draws the rows of the page in the main window.
/// @self Id.Instance
/// @param {String} _main_title Title of the page
/// @return {String} Title of the page
function menu_draw_main_page(_main_title) {
  var _page = menu_win_main_menu_index;
  var _win_x = menu_win_inst_main.x;
  var _changed = menu_has_changes(_page);
  if (_changed)
    _main_title = text_get("menu.unsaved_title", [_main_title]);

  // The main window turns grey while the options window has the focus
  draw_set_font(menu_win_main_active ? global.menu_font : global.menu_font_innactive);
  for (var i = 0; i < menu_count[_page]; i++) {
    if (!menu_is_row_visible(_page, i))
      continue;
    var _row = menu[_page][i];
    var _row_y = menu_row_y(_page, i);
    draw_text(_win_x + 32, _row_y, menu_row_label(_row, _changed));
    if (_row.on_draw != undefined)
      _row.on_draw(_row, _win_x, _row_y);
  }
  menu_draw_scroll_arrows(_page, _win_x + menu_win_inst_main.W - 16, MENU_TOP_Y, menu_win_inst_main.y + menu_win_inst_main.H - 22);

  return _main_title;
}

/// @function menu_draw_characters()
/// @desc Draws the character page: a grid of characters, with a frame around the picked one.
/// @self Id.Instance
function menu_draw_characters() {
  for (var i = 0; i < LINK_CHARACTERS; i++) {
    var _x = menu_win_inst_options.x + 24 + ((i mod MENU_CHARACTER_COLUMNS) * 42);
    var _y = menu_win_inst_options.y + 21 + ((i div MENU_CHARACTER_COLUMNS) * 48);
    draw_sprite(global.character_sprites, i, _x, _y);
    if (i == global.link_character_index)
      draw_sprite(spr_character_selector, 0, _x - 3, _y - 2);
  }
}

/// @function menu_draw_new_user()
/// @desc Draws the letters and the crosshair of the new user page.
/// @self Id.Instance
function menu_draw_new_user() {
  letter_grid_draw_letters();
  letter_grid_draw_cross_hair_h();
  letter_grid_draw_cross_hair_v();
}

/// @function menu_draw_stats()
/// @desc Draws the statistics page.
/// @self Id.Instance
function menu_draw_stats() {
  var _stats = global.users[global.user_index].Stats;

  // A segment of 0 has never been finished, so there is no sum until all of them have a time.
  // This page is drawn every frame, so the times are only added up once
  var _has_all_segments = !array_contains(_stats[STAT.BEST_SEGMENTS], 0);
  if (_has_all_segments && !so_b_debounce) {
    sum_of_best = 0;
    for (var i = 0; i < SPLIT_COUNT; i++) {
      sum_of_best += _stats[STAT.BEST_SEGMENTS][i];
    }
    so_b_debounce = true;
  }

  // Text key of the label, value
  var _rows = [
    ["menu.stats.games_played", string(_stats[STAT.GAMES_PLAYED])],
    ["menu.stats.games_won", string(_stats[STAT.GAMES_WON])],
    ["menu.stats.deaths", string(_stats[STAT.DEATHS])],
    ["menu.stats.monsters_killed", string(_stats[STAT.MONSTERS])],
    ["menu.stats.rupees_collected", string(_stats[STAT.RUPEES])],
    ["menu.stats.treasures_opened", string(_stats[STAT.TREASURES])],
    ["menu.stats.best_time", _stats[STAT.BEST_TIME] == 0 ? "0" : time_str(_stats[STAT.BEST_TIME])],
    ["menu.stats.sum_of_best_floors", _has_all_segments ? time_str(sum_of_best) : "0"]
  ];

  // Labels end and values start at the same column
  for (var i = 0; i < array_length(_rows); i++) {
    var _y = menu_win_inst_options.y + 14 + (i * 16);
    draw_set_halign(fa_right);
    draw_text(menu_win_inst_options.x + 112, _y, text_get(_rows[i][0]));
    draw_set_halign(fa_left);
    draw_text(menu_win_inst_options.x + 116, _y, _rows[i][1]);
  }
}

/// @function menu_remap_binding(_row)
/// @desc Asks for a new button for the picked slot of a row.
/// @self Id.Instance
/// @param {Struct} _row Menu row struct, as made by menu_binding_row
function menu_remap_binding(_row) {
  sound_play(SND_TEXT);
  instance_create_layer(-100, -100, "Menu", obj_input_remap, {
    input_index: _row.input_index, verb_index: _row.verb_index, slot: menu_picked_column(_row)
  });
}

/// @function menu_clear_binding(_row)
/// @desc Empties the picked slot of a row.
/// @self Id.Instance
/// @param {Struct} _row Menu row struct, as made by menu_binding_row
function menu_clear_binding(_row) {
  var _is_cleared = binding_clear(_row.input_index, _row.verb_index, menu_picked_column(_row));
  sound_play(_is_cleared ? SND_THROW : SND_ERROR);
}

/// @function menu_draw_binding_prompt()
/// @desc Draws the box that asks for a new button, in the middle of the screen.
/// @self Id.Instance
function menu_draw_binding_prompt() {
  var _is_gamepad = obj_input_remap.input_index == INPUT_INDEX.GAMEPAD;
  var _center_x = camera_get_view_width(view_camera[0]) / 2;
  var _y = (camera_get_view_height(view_camera[0]) - MENU_BINDING_PROMPT_H) div 2;
  draw_sprite_stretched(spr_menu_win, 0, _center_x - (MENU_BINDING_PROMPT_W / 2), _y, MENU_BINDING_PROMPT_W, MENU_BINDING_PROMPT_H);

  draw_set_halign(fa_center);
  draw_set_color(c_white);
  draw_set_font(global.menu_font);
  var _verb = text_get("menu.controls." + get_input_verb_str(obj_input_remap.verb_index));
  draw_text(_center_x, _y + 12, text_get(_is_gamepad ? "menu.controls.press_button" : "menu.controls.press_key", [_verb]));

  draw_set_font(global.font_small);
  if (_is_gamepad) {
    draw_text(_center_x, _y + 35, string_upper(text_get("menu.controls.prompt_gamepad_clear")));
    draw_text(_center_x, _y + 45, string_upper(text_get("menu.controls.prompt_gamepad_cancel")));
  } else {
    draw_text(_center_x, _y + 40, string_upper(text_get("menu.controls.prompt_keyboard_cancel")));
  }
  draw_set_halign(fa_left);
}

/// @function menu_step_character(_step)
/// @desc Picks another character, wrapping around.
/// @self Id.Instance
/// @param {Real} _step Characters to move by. Negative values go back
function menu_step_character(_step) {
  global.link_character_index = (global.link_character_index + _step + LINK_CHARACTERS) mod LINK_CHARACTERS;
  sound_play(SND_TEXT);
}

/// @function menu_step_new_user(_input_menu_input, _input_menu_back)
/// @desc Moves the crosshair of the new user page, and types the name.
/// @self Id.Instance
/// @param {Bool} _input_menu_input True when the confirm button was pressed
/// @param {Bool} _input_menu_back True when the back button was pressed
/// @return {Bool} True if the button was used here, so the caller has to stop
function menu_step_new_user(_input_menu_input, _input_menu_back) {
  letter_grid_step_axis(letter_grid_axis_x, input_check("menu_right"), input_check("menu_left"));
  letter_grid_step_axis(letter_grid_axis_y, input_check("menu_down"), input_check("menu_up"));

  // The name is shown in the title while it is typed
  menu_title[menu_win_options_menu_index] = name_entry_name == "" ? text_get("menu.title.register_your_name") : name_entry_name;

  if (_input_menu_input) {
    letter_grid_press_key();
  } else if (_input_menu_back && name_entry_name != "") {
    name_entry_name = string_copy(name_entry_name, 1, string_length(name_entry_name) - 1);
  } else {
    return false;
  }

  input_clear_momentary(true);
  return true;
}

/// @function menu_back_to_users()
/// @desc Returns to the user page, on the current user.
/// @self Id.Instance
function menu_back_to_users() {
  win_main_activate(MENU_INDEX.NAME_SELECT,, SND_THROW);
  selector_index_main = global.user_index;
}

/// @function menu_back_to_user_home()
/// @desc Returns to the main page of the current user.
/// @self Id.Instance
function menu_back_to_user_home() {
  win_main_activate(menu_user_home(),, SND_THROW);
}

/// @function menu_create_user_pages()
/// @desc Creates the first pages of the title menu: the user slots, the name entry, and the main page of
/// a user with or without a saved game.
/// @self Id.Instance
function menu_create_user_pages() {
  var _user_rows = [];
  for (var i = 0; i < global.max_users; i++) {
    array_push(_user_rows, menu_item(string(i + 1) + ".", menu_select_user, { user: i, on_draw: menu_draw_user_name }));
  }
  array_push(_user_rows, menu_item("{s}" + text_get("menu.title.exit"), function() {
    game_end();
  }));
  menu_create(MENU_INDEX.NAME_SELECT, text_get("menu.title.select_user"), _user_rows);

  menu_create(MENU_INDEX.NEW_USER, text_get("menu.title.register_your_name"), [], { tile_w: 24, selector: false });

  // The titles of these two are set to the name of the user, in menu_select_user
  menu_create(MENU_INDEX.NEW_GAME, "", [
    menu_link_side(text_get("menu.new_game"), MENU_INDEX.NEW_GAME_START),
    menu_link_main("{s}" + text_get("menu.options"), MENU_INDEX.OPTIONS),
    menu_link_side("{s}" + text_get("menu.title.stats"), MENU_INDEX.STATS),
    menu_back_item("{s}" + text_get("menu.back"))
  ], { on_back: menu_back_to_users });
  menu_create(MENU_INDEX.CONTINUE_GAME, "", [
    menu_item(text_get("menu.title.continue"), menu_try_continue),
    menu_link_side("{s}" + text_get("menu.new_game"), MENU_INDEX.NEW_GAME_START),
    menu_link_main("{s}" + text_get("menu.options"), MENU_INDEX.OPTIONS),
    menu_link_side("{s}" + text_get("menu.title.stats"), MENU_INDEX.STATS),
    menu_back_item("{s}" + text_get("menu.back"))
  ], { on_back: menu_back_to_users });

  menu_create(MENU_INDEX.STATS, text_get("menu.title.stats"), [], { tile_w: 22, selector: false, on_back: menu_back_to_user_home });
}

/// @function menu_create_start_pages()
/// @desc Creates the pages that set up a new run: Start Game, and the character, bonus item and
/// challenges that replace it in the same window.
/// @self Id.Instance
function menu_create_start_pages() {
  menu_create(MENU_INDEX.NEW_GAME_START, text_get("menu.title.start_game"), [
    menu_item(text_get("menu.title.start"), menu_start_game),
    menu_link_swap("{s}" + text_get("menu.title.character"), MENU_INDEX.CHARACTER, { on_draw: menu_draw_character_preview }),
    menu_link_swap("{s}" + text_get("menu.title.bonus_item"), MENU_INDEX.GEAR, { on_draw: menu_draw_gear_preview }),
    menu_link_swap("{s}" + text_get("menu.title.challenges"), MENU_INDEX.CHALLENGES, { on_draw: menu_draw_challenge_skull }),
    menu_back_item("{s}" + text_get("menu.back"))
  ], { tile_w: 18, on_back: menu_back_to_user_home });

  menu_create(MENU_INDEX.CHARACTER, text_get("menu.title.select_a_character"), [], {
    tile_w: 18, selector: false,
    on_back: function() {
      win_options_swap(MENU_INDEX.NEW_GAME_START);
    }
  });

  var _gear_rows = [];
  for (var i = 0; i < array_length(global.gear_info); i++) {
    var _gear = global.gear_info[i];
    array_push(_gear_rows, menu_item(text_get(_gear.label, _gear[$ "label_values"]), menu_pick_gear, { gear: i, on_draw: menu_draw_gear_row }));
  }
  menu_create(MENU_INDEX.GEAR, text_get("menu.title.pick_a_bonus_item"), _gear_rows, {
    tile_w: 18,
    on_back: function() {
      menu_pick_gear(menu_selected_row()); // Backing out also keeps the highlighted item, like confirming it
    }
  });

  var _challenge_rows = [menu_back_item(text_get("menu.challenges.back"))];
  for (var i = 0; i < array_length(global.challenge_option_info); i++) {
    array_push(_challenge_rows, menu_item(text_get(global.challenge_option_info[i].label), menu_cycle_challenge_option, {
      option: i, title: menu_challenge_option_title, on_draw: menu_draw_challenge_option
    }));
  }
  for (var i = 0; i < array_length(global.challenge_info); i++) {
    array_push(_challenge_rows, menu_item(text_get(global.challenge_info[i].label), menu_toggle_challenge, {
      challenge: i, title: menu_challenge_title, on_draw: menu_draw_challenge_checkbox
    }));
  }
  menu_create(MENU_INDEX.CHALLENGES, text_get("menu.title.enable_challenges"), _challenge_rows, {
    tile_w: 18, y_space: 10, font: global.font_small, text_offset_y: 4,
    on_back: function() {
      win_options_swap(MENU_INDEX.NEW_GAME_START, SND_THROW);
    }
  });
}

/// @function menu_create_options_pages()
/// @desc Creates the Options page of the title menu and the pages it leads to, except for the cheats.
/// @self Id.Instance
function menu_create_options_pages() {
  menu_create(MENU_INDEX.OPTIONS, text_get("menu.options"), [
    menu_back_item(),
    menu_link_side("{s}" + text_get("menu.title.settings"), MENU_INDEX.SETTINGS),
    menu_link_side("{s}" + text_get("menu.qol"), MENU_INDEX.QOL),
    menu_link_main("{s}" + text_get("menu.title.controls"), MENU_INDEX.CONTROLS),
    menu_link_main("{s}" + text_get("menu.title.user"), MENU_INDEX.USER),
    menu_link_side("{s}" + text_get("menu.cheats"), MENU_INDEX.CHEATS)
  ], { y_space: 12, on_back: menu_back_to_user_home });

  // Settings apply live so they can be previewed; Save writes them to options.ini, Back puts them back
  var _sound_rows = menu_sound_rows(text_get("menu.settings.music_volume"), text_get("menu.settings.sound_volume"));
  menu_create(MENU_INDEX.SETTINGS, text_get("menu.title.settings"), array_concat([
    menu_back_item(),
    menu_save_item()
  ], _sound_rows, [
    menu_fullscreen_row(),
    menu_scaling_row(),
    menu_global_toggle(text_get("menu.settings.speedrunning_mode"), "speedrun"),
    menu_global_toggle(text_get("menu.settings.equip_on_hover"), "hover_equip"),
    menu_global_toggle(text_get("menu.settings.gore"), "gore"),
    menu_global_toggle(text_get("menu.settings.lighting"), "global_lighting"),
    menu_global_toggle(text_get("menu.settings.alt_tab_pause"), "alt_tab_pause"),
    menu_global_toggle(text_get("menu.settings.stair_pause"), "stair_pause"),
    menu_global_toggle(text_get("menu.settings.save_version_check"), "save_version_check"),
    menu_global_toggle(text_get("menu.settings.skip_intro"), "can_skip_title"),
    menu_global_slider(text_get("menu.settings.stick_deadzone"), "gamepad_analogue_threshold", 0.05, 0.9, controller_apply_thresholds)
  ]), { tile_w: 32, visible_rows: MENU_VISIBLE_ROWS, parent: MENU_INDEX.OPTIONS, on_save: settings_save_ini });

  menu_create(MENU_INDEX.CONTROLS, text_get("menu.title.controls"), [
    menu_back_item(),
    menu_link_side("{s}" + text_get("menu.controls.gamepad"), MENU_INDEX.CONTROLS_GAMEPAD),
    menu_link_side("{s}" + text_get("menu.controls.keyboard"), MENU_INDEX.CONTROLS_KEYBOARD)
  ], { tile_w: 30, parent: MENU_INDEX.OPTIONS });
  menu_create_controls_page(MENU_INDEX.CONTROLS_GAMEPAD, text_get("menu.controls.remap_gamepad"), INPUT_INDEX.GAMEPAD);
  menu_create_controls_page(MENU_INDEX.CONTROLS_KEYBOARD, text_get("menu.controls.remap_keyboard"), INPUT_INDEX.KEYBOARD);

  menu_create(MENU_INDEX.USER, text_get("menu.title.user"), [
    menu_back_item(),
    menu_item("{s}" + text_get("menu.user.rename"), function() {
      name_entry_rename = true;
      win_options_activate(MENU_INDEX.NEW_USER, SND_THROW);
      letter_grid_init();
    }),
    menu_link_side("{s}" + text_get("menu.user.delete"), MENU_INDEX.USER_DELETE, SND_THROW)
  ], { parent: MENU_INDEX.OPTIONS });

  menu_create(MENU_INDEX.USER_DELETE, text_get("menu.user.delete_question"), [
    menu_back_item(text_get("menu.user.no")),
    menu_item(text_get("menu.user.yes"), function() {
      user_delete();
      win_main_activate(MENU_INDEX.NAME_SELECT, true, SND_KINSTONE_CONNECT);
    })
  ], { tile_w: 10, parent: MENU_INDEX.USER });
}

/// @function menu_create_qol_pages(_main_page, _main_config, _group_config, _enemies_config, _link)
/// @desc Creates the QoL page from global.qol_options, a page for the enemies, and a page for each group of options.
/// The title and pause menus share this, and only differ in their layout and in how they open a page.
/// @self Id.Instance
/// @param {Real} _main_page Index of the QoL page
/// @param {Struct} _main_config Page settings of the QoL page (see menu_create)
/// @param {Struct} _group_config Page settings of every group page
/// @param {Struct} _enemies_config Page settings of the enemies page. The columns are added to them
/// @param {Function} _link Builds a link row, called as link(label, page, fields): menu_link_swap or
/// game_menu_link
function menu_create_qol_pages(_main_page, _main_config, _group_config, _enemies_config, _link) {
  var _main_rows = array_concat([menu_back_item(), menu_save_item()], menu_qol_rows());

  var _enemies_page = menu_new_page_index();
  var _enemies_title = text_get("menu.qol.enemies");
  _enemies_config.columns = [text_get("menu.qol.visuals"), text_get("menu.qol.logic")];
  var _enemy_rows = array_concat([menu_back_item(), menu_save_item()], menu_alttp_enemy_rows());
  menu_create(_enemies_page, _enemies_title, _enemy_rows, _enemies_config);

  // Only the first link has space above it, to set the links apart from the toggles
  array_push(_main_rows, _link("{s}" + _enemies_title, _enemies_page, {
    description: text_get("menu.qol.enemies.info")
  }));

  var _groups = menu_qol_groups();
  for (var i = 0; i < array_length(_groups); i++) {
    var _title = text_get(_groups[i]);
    var _group_rows = array_concat([menu_back_item(), menu_save_item()], menu_qol_rows(_groups[i]));
    var _group_page = menu_new_page_index();
    menu_create(_group_page, _title, _group_rows, _group_config);
    array_push(_main_rows, _link(_title, _group_page, { description: text_get_or(_groups[i] + ".info", undefined) }));
  }

  menu_create(_main_page, text_get("menu.qol.title"), _main_rows, _main_config);
}

/// @function menu_create_unsaved_warning_page()
/// @desc Creates the page that asks before unsaved changes are discarded.
/// @self Id.Instance
function menu_create_unsaved_warning_page() {
  menu_create(MENU_INDEX.UNSAVED_WARNING, text_get("menu.unsaved_warning.question"), [
    menu_back_item(text_get("menu.user.no")),
    menu_item(text_get("menu.user.yes"), function() {
      menu_close_unsaved_warning(true);
    })
  ], {
    top_y: 140, message_text: text_get("menu.unsaved_warning"),
    on_back: function() {
      menu_close_unsaved_warning(false);
    }
  });
}

/// @function menu_open_unsaved_warning()
/// @desc Opens the "Discard changes?" page in place of the active one, and remembers where the selector was.
/// @self Id.Instance
function menu_open_unsaved_warning() {
  unsaved_warning_return_page = menu_active_index;
  unsaved_warning_return_row = selector_index_options;
  win_options_swap(MENU_INDEX.UNSAVED_WARNING, SND_BOSS_HIT);
}

/// @function menu_close_unsaved_warning(_is_discarding)
/// @desc Returns to the page with the unsaved changes, or discards them and leaves that page too.
/// @self Id.Instance
/// @param {Bool} _is_discarding True to discard the changes
function menu_close_unsaved_warning(_is_discarding) {
  // Not win_options_swap, because that would scroll the page back to the top
  menu_active_index = unsaved_warning_return_page;
  menu_win_options_menu_index = unsaved_warning_return_page;
  selector_index_options = unsaved_warning_return_row;
  menu_hold_frames = 0;

  if (_is_discarding) {
    menu_restore_snapshot(menu_active_index);
    menu_leave();
  } else {
    sound_play(SND_THROW);
  }
}

/// @function menu_create_controls_page(_menu_index, _title, _input_index)
/// @desc Creates the page that remaps one device. Save keeps the changes, and Back puts the old buttons back
/// after a warning. These rows are below the ones with buttons, in another color, because they can't be remapped.
/// @self Id.Instance
/// @param {Enum.MENU_INDEX} _menu_index Index of the menu page
/// @param {String} _title Title of the page
/// @param {Enum.INPUT_INDEX} _input_index Device to remap
function menu_create_controls_page(_menu_index, _title, _input_index) {
  var _rows = [];
  var _verbs = global.binding_verbs[_input_index];
  for (var i = 0; i < array_length(_verbs); i++) {
    var _row = menu_binding_row(_input_index, _verbs[i]);
    if (_verbs[i] == INPUT_VERB.MENU_INPUT)
      menu_add_separator(_row); // The verbs of the menus start here
    array_push(_rows, _row);
  }

  var _commands = [
    menu_item(text_get("menu.controls.default"), menu_reset_controls, { input_index: _input_index }),
    menu_save_item(),
    menu_back_item()
  ];
  menu_add_separator(_commands[0]);
  for (var i = 0; i < array_length(_commands); i++) {
    _commands[i].color = MENU_COMMAND_COLOR;
    array_push(_rows, _commands[i]);
  }

  menu_create(_menu_index, _title, _rows, {
    tile_w: 32, y_space: 15, visible_rows: MENU_BINDING_VISIBLE_ROWS, shows_description: true, parent: MENU_INDEX.CONTROLS,
    columns: [text_get("menu.controls.slot", [1]), text_get("menu.controls.slot", [2])], column_w: MENU_BINDING_COLUMN_W,
    warns_unsaved: true, on_save: user_save_controls
  });
}

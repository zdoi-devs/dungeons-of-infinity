/// @function menu_item(_label, [_on_select], [_fields])
/// @desc Builds a menu row.
/// @self Id.Instance
/// @param {String} _label Text of the row. A "{s}" prefix adds 8 px of space above it
/// @param {Function} [_on_select] Called as on_select(row) when the row is confirmed
/// @param {Struct} [_fields] Extra fields for the row. on_draw(row, win_x, y) draws next to the row;
/// title(row) returns the window title while the row is selected
/// @return {Struct} The row
function menu_item(_label, _on_select = undefined, _fields = undefined) {
  var _gap = string_copy(_label, 1, 3) == "{s}";
  var _item = {
    label: _gap ? string_delete(_label, 1, 3) : _label,
    gap: _gap,
    has_separator: false, // Line above the row. Needs a gap, and only the options window of the title menu draws it
    color: c_white, // Color of the label, also only for the options window
    on_select: menu_bind(_on_select),
    on_draw: undefined,
    title: undefined,
    is_back: false,
    get: undefined,
    set: undefined,
    slider: false,
    min_value: 0,
    max_value: 1,
    blip: false,
    description: undefined, // Text, or an array with one for each column
    cell_count: 0, // Toggles next to each other, see menu_cells_row
    value_names: undefined, // Texts for the values 0, 1, 2... instead of Off and On. Changing the row goes through them
    has_tickboxes: false // Draw them as tickboxes instead of On and Off
  };
  if (_fields != undefined) {
    var _names = variable_struct_get_names(_fields);
    for (var i = 0; i < array_length(_names); i++) {
      _item[$ _names[i]] = _fields[$ _names[i]];
    }
    _item.on_draw = menu_bind(_item.on_draw);
    _item.title = menu_bind(_item.title);
    if (variable_struct_exists(_item, "on_set"))
      _item.on_set = menu_bind(_item.on_set);
  }
  return _item;
}

/// @function menu_toggle(_label, _get, _set, [_fields])
/// @desc Builds an On/Off row. Left, right or confirm flips it.
/// @self Id.Instance
/// @param {String} _label Text shown on the menu row
/// @param {Function} _get Called as get(row), returns the current value
/// @param {Function} _set Called as set(value, row), stores a new value
/// @param {Struct} [_fields] Extra fields copied onto the row
/// @return {Struct} The row
function menu_toggle(_label, _get, _set, _fields = undefined) {
  var _item = menu_item(_label, undefined, _fields);
  _item.get = menu_bind(_get);
  _item.set = menu_bind(_set);
  return _item;
}

/// @function menu_slider(_label, _get, _set, [_min], [_max], [_blip], [_fields])
/// @desc Builds a percentage slider. Holding left or right repeats.
/// @self Id.Instance
/// @param {String} _label Text shown on the menu row
/// @param {Function} _get Called as get(row), returns the current value
/// @param {Function} _set Called as set(value, row), stores a new value
/// @param {Real} [_min] Lowest value
/// @param {Real} [_max] Highest value
/// @param {Bool} [_blip] True to play a tick while sliding
/// @param {Struct} [_fields] Extra fields copied onto the row
/// @return {Struct} The row
function menu_slider(_label, _get, _set, _min = 0, _max = 1, _blip = false, _fields = undefined) {
  var _item = menu_toggle(_label, _get, _set, _fields);
  _item.slider = true;
  _item.min_value = _min;
  _item.max_value = _max;
  _item.blip = _blip;
  return _item;
}

/// @function menu_global_toggle(_label, _global, [_on_set])
/// @desc Builds an On/Off row bound to a global variable.
/// @self Id.Instance
/// @param {String} _label Text shown on the menu row
/// @param {String} _global Name of the global variable
/// @param {Function} [_on_set] Runs after each change
/// @return {Struct} The row
function menu_global_toggle(_label, _global, _on_set = undefined) {
  return menu_toggle(_label, menu_get_global, menu_set_global, { global_name: _global, on_set: _on_set });
}

/// @function menu_global_slider(_label, _global, [_min], [_max], [_on_set], [_blip])
/// @desc Builds a slider bound to a global variable.
/// @self Id.Instance
/// @param {String} _label Text shown on the menu row
/// @param {String} _global Name of the global variable
/// @param {Real} [_min] Lowest value
/// @param {Real} [_max] Highest value
/// @param {Function} [_on_set] Runs after each change
/// @param {Bool} [_blip] True to play a tick while sliding
/// @return {Struct} The row
function menu_global_slider(_label, _global, _min = 0, _max = 1, _on_set = undefined, _blip = false) {
  return menu_slider(_label, menu_get_global, menu_set_global, _min, _max, _blip, { global_name: _global, on_set: _on_set });
}

/// @function menu_sound_rows(_music_label, _sound_label)
/// @desc Builds the rows of the sound settings, which the title menu and the pause menu both have.
/// settings_save_ini() saves them.
/// @self Id.Instance
/// @param {String} _music_label Text shown on the row of the music volume
/// @param {String} _sound_label Text shown on the row of the sound effect volume
/// @return {Array<Struct>} The rows
function menu_sound_rows(_music_label, _sound_label) {
  return [
    menu_global_slider(_music_label, "music_vol", 0, 1, user_update_music_sfx),
    menu_global_slider(_sound_label, "sfx_vol", 0, 1, user_update_music_sfx, true)
  ];
}

/// @function menu_fullscreen_row()
/// @desc Builds the row that switches between a window and fullscreen, which the title menu and the pause menu both
/// have.
/// @self Id.Instance
/// @return {Struct} The row
function menu_fullscreen_row() {
  return menu_global_toggle(text_get("menu.settings.fullscreen"), "fullscreen", function() {
    window_set_fullscreen(global.fullscreen);
  });
}

/// @function menu_scaling_row()
/// @desc Builds the row that switches between integer and full scaling, which the title menu and the pause menu both
/// have.
/// @self Id.Instance
/// @return {Struct} The row
function menu_scaling_row() {
  return menu_toggle(text_get("menu.settings.scaling"), menu_get_global, menu_set_global, {
    global_name: "full_scaling",
    on_set: undefined,
    value_names: [text_get("menu.settings.scaling.integer"), text_get("menu.settings.scaling.full")]
  });
}

/// @function menu_add_separator(_row)
/// @desc Sets a row apart from the ones above it, with a line and some space.
/// @self Id.Instance
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @return {Struct} The row
function menu_add_separator(_row) {
  _row.gap = true;
  _row.has_separator = true;
  return _row;
}

/// @function menu_binding_row(_input_index, _verb_index)
/// @desc Builds a row that sets the buttons of a verb. Left and right pick a slot, and confirm asks for a new button.
/// @self Id.Instance
/// @param {Enum.INPUT_INDEX} _input_index Input device (keyboard or gamepad)
/// @param {Enum.INPUT_VERB} _verb_index Verb to set
/// @return {Struct} The row
function menu_binding_row(_input_index, _verb_index) {
  var _label = text_get("menu.controls." + get_input_verb_str(_verb_index));
  var _item = menu_toggle(_label, menu_get_bindings, menu_set_bindings, {
    input_index: _input_index,
    verb_index: _verb_index,
    cell_count: INPUT_MAX_ALTERNATE_BINDINGS,
    description: text_get(array_contains(global.binding_menu_verbs, _verb_index) ? "menu.controls.menu_info" : "menu.controls.info")
  });
  _item.on_select = menu_bind(menu_remap_binding);
  return _item;
}

/// @function menu_qol_rows([_group])
/// @desc Builds a row for every QoL option of a group that the calling menu may change.
/// @self Id.Instance
/// @param {String} [_group] Group of options, or undefined for the main QoL page
/// @return {Array<Struct>} The rows
function menu_qol_rows(_group = undefined) {
  var _rows = [];
  for (var i = 0; i < array_length(global.qol_options); i++) {
    var _option = global.qol_options[i];
    if (_option[$ "group"] != _group || (_option[$ "title_only"] == true && object_index == obj_menu_game))
      continue;

    var _row = menu_global_toggle(text_get(_option.label), _option.global_name);
    _row.description = text_get_or(_option.label + ".info", undefined);
    if (_option[$ "value_names"] != undefined)
      _row.value_names = array_map(_option.value_names, function(_key) { return text_get(_key); });
    array_push(_rows, _row);
  }
  return _rows;
}

/// @function menu_alttp_enemy_rows()
/// @desc Builds the rows of the enemies page: how each one looks and sounds, and how it behaves.
/// @self Id.Instance
/// @return {Array<Struct>} The rows
function menu_alttp_enemy_rows() {
  var _rows = [];
  for (var i = 0; i < array_length(global.alttp_enemies); i++) {
    var _enemy = global.alttp_enemies[i];
    var _description = [];
    for (var j = 0; j < array_length(global.alttp_enemy_fields); j++) {
      array_push(_description, text_get_or(_enemy.label + "." + global.alttp_enemy_fields[j] + ".info", undefined));
    }
    array_push(_rows, menu_fields_row(text_get(_enemy.label), _enemy, global.alttp_enemy_fields, _description));
  }
  return array_concat([menu_enable_all_row(_rows)], _rows);
}

/// @function menu_link_main(_label, _menu_index, [_fields])
/// @desc Builds a row that opens another page in the main (left) window and takes a snapshot of its
/// values.
/// @self Id.Instance
/// @param {String} _label Text shown on the menu row
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
/// @param {Struct} [_fields] Extra fields copied onto the row
/// @return {Struct} The row
function menu_link_main(_label, _menu_index, _fields = {}) {
  _fields.target = _menu_index;
  return menu_item(_label, function(_row) {
    win_main_activate(_row.target);
    menu_take_snapshot(_row.target);
  }, _fields);
}

/// @function menu_link_side(_label, _menu_index, [_sound], [_fields])
/// @desc Builds a row that opens another page beside the main window, in the options (right) window, and
/// takes a snapshot of its values.
/// @self Id.Instance
/// @param {String} _label Text shown on the menu row
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
/// @param {String} [_sound] Sound to play
/// @param {Struct} [_fields] Extra fields copied onto the row
/// @return {Struct} The row
function menu_link_side(_label, _menu_index, _sound = SND_TEXT_DONE, _fields = {}) {
  _fields.target = _menu_index;
  _fields.sound = _sound;
  return menu_item(_label, function(_row) {
    win_options_activate(_row.target, _row.sound);
    menu_take_snapshot(_row.target);
  }, _fields);
}

/// @function menu_link_swap(_label, _menu_index, [_fields])
/// @desc Builds a row that replaces the page in the options window and takes a snapshot of the new page's
/// values.
/// @self Id.Instance
/// @param {String} _label Text shown on the menu row
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
/// @param {Struct} [_fields] Extra fields copied onto the row
/// @return {Struct} The row
function menu_link_swap(_label, _menu_index, _fields = {}) {
  _fields.target = _menu_index;
  return menu_item(_label, function(_row) {
    win_options_swap(_row.target);
    menu_take_snapshot(_row.target);
  }, _fields);
}

/// @function menu_back_item([_label])
/// @desc Builds a row that leaves the page, after a warning if it has unsaved changes.
/// @self Id.Instance
/// @param {String} [_label] Text shown on the menu row
/// @return {Struct} The row
function menu_back_item(_label = text_get("menu.back")) {
  return menu_item(_label, menu_back, { is_back: true });
}

/// @function menu_save_item([_label])
/// @desc Builds a row that saves the page (running its on_save function) and leaves it.
/// @self Id.Instance
/// @param {String} [_label] Text shown on the menu row
/// @return {Struct} The row
function menu_save_item(_label = text_get("menu.save")) {
  return menu_item(_label, menu_save);
}

/// @function menu_row_y(_menu_index, _row)
/// @desc Returns the y position of a row, including scrolling.
/// @self Id.Instance
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
/// @param {Real} _row Index of the row
/// @return {Real} Y position
function menu_row_y(_menu_index, _row) {
  return menu_y[_menu_index][_row] - (menu_y[_menu_index][menu_scroll[_menu_index]] - menu_y[_menu_index][0]);
}

/// @function menu_is_row_visible(_menu_index, _row)
/// @desc Checks whether a row is scrolled into view.
/// @self Id.Instance
/// @param {Real} _menu_index Index of the menu page (a MENU_INDEX value or one from menu_new_page_index)
/// @param {Real} _row Index of the row
/// @return {Bool} True if it is visible
function menu_is_row_visible(_menu_index, _row) {
  var _scroll = menu_scroll[_menu_index];
  return _row >= _scroll && _row < _scroll + menu_visible_rows[_menu_index];
}

/// @function menu_selected_row()
/// @desc Returns the selected row of the active page.
/// @self Id.Instance
/// @return {Struct} The row, or undefined for pages without rows
function menu_selected_row() {
  if (menu_count[menu_active_index] == 0)
    return undefined;
  return menu[menu_active_index][menu_win_main_active ? selector_index_main : selector_index_options];
}

/// @function menu_row_select(_row)
/// @desc Confirms a row: runs its action, or changes its value if it has one.
/// @self Id.Instance
/// @param {Struct} _row Menu row struct, as made by menu_item
function menu_row_select(_row) {
  if (_row.on_select != undefined)
    _row.on_select(_row);
  else if (menu_row_has_value(_row) && !_row.slider)
    menu_row_change(_row, 1);
}

/// @function menu_row_change(_row, _dir)
/// @desc Changes the value of a row: toggles flip, named values go to the next or previous one and start over at
/// the end, and sliders take one step.
/// @self Id.Instance
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @param {Real} _dir Direction of the change (-1 or 1)
function menu_row_change(_row, _dir) {
  if (!_row.slider) {
    var _value = _row.get(_row);
    if (_row.value_names == undefined) {
      _value = !_value;
    } else {
      var _count = array_length(_row.value_names);
      _value = (_value + _dir + _count) mod _count;
    }
    _row.set(_value, _row);
    sound_play(SND_TEXT);
    return;
  }

  var _old = _row.get(_row);
  var _new = clamp(round((_old + (_dir * MENU_SLIDER_STEP)) * 100) / 100, _row.min_value, _row.max_value);
  if (_new == _old)
    return;

  _row.set(_new, _row);
  if (_row.blip && current_time - menu_last_blip > 150) {
    sound_play(SND_TEXT);
    menu_last_blip = current_time;
  }
}

/// @function menu_row_hold(_row)
/// @desc Handles left or right being held on a row. They change its value, or pick a column if it has several
/// toggles. Call it every frame the row is selected.
/// @self Id.Instance
/// @param {Struct} _row Menu row struct, as made by menu_item
function menu_row_hold(_row) {
  var _has_cells = menu_row_has_cells(_row);
  if (!_has_cells && !menu_row_has_value(_row))
    return;

  var _dir = (input_check("menu_right") ? 1 : 0) - (input_check("menu_left") ? 1 : 0);
  if (_dir == 0) {
    menu_hold_frames = 0;
    return;
  }

  var _repeat = _row.slider && menu_hold_frames > MENU_SLIDER_REPEAT_DELAY && (menu_hold_frames mod MENU_SLIDER_REPEAT_RATE == 0);
  if (menu_hold_frames == 0 || _repeat) {
    if (_has_cells)
      menu_move_column(_row, _dir);
    else
      menu_row_change(_row, _dir);
  }
  menu_hold_frames++;
}

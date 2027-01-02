/// @function menu_continue_game()
/// @desc Continues the saved game of the current user.
function menu_continue_game() {
  sound_stop_all();
  sound_play(SND_TEXT_DONE);
  global.save_level = true;
  global.is_continuing = true;
  user_load_personal_best();
  room_goto(rm_dungeon);
}

/// @function menu_user_home()
/// @desc Returns the main page for the current user: "Continue" if there is a save, "New Game" otherwise.
/// @return {Enum.MENU_INDEX} The page
function menu_user_home() {
  return global.users[global.user_index].SaveData == -1 ? MENU_INDEX.NEW_GAME : MENU_INDEX.CONTINUE_GAME;
}

/// @function menu_qol_groups()
/// @desc Lists the groups that QoL options are sorted into, for the pages of the QoL menu.
/// @return {Array<String>} Text keys of the group names
function menu_qol_groups() {
  var _groups = [];
  for (var i = 0; i < array_length(global.qol_options); i++) {
    var _group = global.qol_options[i][$ "group"];
    if (_group != undefined && !array_contains(_groups, _group))
      array_push(_groups, _group);
  }
  return _groups;
}

/// @function menu_draw_user_name(_row, _win_x, _y)
/// @desc Draws the name of a user slot.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @param {Real} _win_x X position of the menu window
/// @param {Real} _y Y position of the row
function menu_draw_user_name(_row, _win_x, _y) {
  draw_text(_win_x + 43, _y, global.users[_row.user].Name);
}

/// @function menu_draw_character_preview(_row, _win_x, _y)
/// @desc Draws the selected character next to the row.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @param {Real} _win_x X position of the menu window
/// @param {Real} _y Y position of the row
function menu_draw_character_preview(_row, _win_x, _y) {
  draw_sprite(global.character_sprites, global.link_character_index, _win_x + 94, _y - 6);
}

/// @function menu_reset_controls(_row)
/// @desc Restores the default controls of the device in the row. The Save row keeps them.
/// @param {Struct} _row Menu row struct, as made by menu_item
function menu_reset_controls(_row) {
  input_profile_reset_bindings(get_input_index_str(_row.input_index));
  if (_row.input_index == INPUT_INDEX.GAMEPAD)
    bindings_restore_letters();
  sound_play(SND_THROW);
}

/// @function menu_row_is_binding(_row)
/// @desc Checks whether a row sets the buttons of a verb.
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @return {Bool} True if it does
function menu_row_is_binding(_row) {
  return _row[$ "verb_index"] != undefined;
}

/// @function menu_get_bindings(_row)
/// @desc Returns all slots of a row as one text. The page needs this to notice changes and to put them back.
/// @param {Struct} _row Menu row struct, as made by menu_binding_row
/// @return {String} The text
function menu_get_bindings(_row) {
  var _texts = [];
  for (var i = 0; i < _row.cell_count; i++) {
    array_push(_texts, binding_to_text(binding_read(_row.input_index, _row.verb_index, i)));
  }
  return string_join_ext("|", _texts);
}

/// @function menu_set_bindings(_text, _row)
/// @desc Sets all slots of a row from a text made by menu_get_bindings().
/// @param {String} _text The text
/// @param {Struct} _row Menu row struct, as made by menu_binding_row
function menu_set_bindings(_text, _row) {
  var _texts = string_split(_text, "|");
  for (var i = 0; i < _row.cell_count; i++) {
    binding_write(_row.input_index, _row.verb_index, i, binding_from_text(_texts[i]));
  }
}

/// @function menu_draw_message(_msg, _x, _y, _w, [_centered])
/// @desc Draws the wrapped warning text of pages that set a message.
/// @param {String} _msg Text to draw
/// @param {Real} _x X position on screen
/// @param {Real} _y Y position on screen
/// @param {Real} _w Width to wrap at, in pixels
/// @param {Bool} [_centered] True to center the text
function menu_draw_message(_msg, _x, _y, _w, _centered = false) {
  draw_set_font(global.font_small);
  draw_set_halign(_centered ? fa_center : fa_left);
  draw_text_ext(_x, _y, string_upper(_msg), 9, _w);
  draw_set_halign(fa_left);
}

/// @function menu_create_character_sprites()
/// @desc Cuts the standing pose out of every character's sprite sheet, for the character page. Fills
/// global.character_sprites with one frame per character.
function menu_create_character_sprites() {
  var _spr_w = 16;
  var _spr_h = 24;
  var _spr_surface = surface_create(_spr_w, _spr_h);
  surface_set_target(_spr_surface);

  for (var _character_index = 0; _character_index < LINK_CHARACTERS; _character_index++) {
    var _sprite_sheet = global.link_character_spr[_character_index];

    // The body goes first, because the head overlaps it
    draw_clear_alpha(c_black, 0.0);
    draw_sprite_part(_sprite_sheet, 0, 48, 16, 16, 16, 0, 8); // Body
    draw_sprite_part(_sprite_sheet, 0, 16, 0, 16, 16, 0, 0); // Head

    if (_character_index == 0)
      global.character_sprites = sprite_create_from_surface(_spr_surface, 0, 0, _spr_w, _spr_h, false, false, 0, 0);
    else
      sprite_add_from_surface(global.character_sprites, _spr_surface, 0, 0, _spr_w, _spr_h, false, false);
  }

  surface_reset_target();
  surface_free(_spr_surface);
}

/// @function letter_grid_axis_get_cell(_axis, _pos)
/// @desc Returns the column or row of the letter grid at a position.
/// @param {Struct.letter_grid_axis} _axis Axis of the crosshair
/// @param {Real} _pos Position on screen
/// @return {Real} Index of the cell
function letter_grid_axis_get_cell(_axis, _pos) {
  return floor((_pos - _axis.origin) / _axis.spacing);
}

/// @function letter_grid_place_axis(_axis, _origin)
/// @desc Sets where the letter grid starts and moves the crosshair to the first cell.
/// @param {Struct.letter_grid_axis} _axis Axis of the crosshair
/// @param {Real} _origin Position of the first cell on screen
function letter_grid_place_axis(_axis, _origin) {
  _axis.origin = _origin;
  _axis.pos = _origin;
  _axis.target = _origin;
  _axis.cell = 0;
}

/// @function letter_grid_step_axis(_axis, _forward, _backward)
/// @desc Slides the crosshair along one axis. It glides from cell to cell while a direction is held.
/// @param {Struct.letter_grid_axis} _axis Axis of the crosshair
/// @param {Bool} _forward True while right or down is held
/// @param {Bool} _backward True while left or up is held
function letter_grid_step_axis(_axis, _forward, _backward) {
  if (_axis.pos == _axis.target) {
    // Resting on a cell: start moving to the next one
    if (_forward && _axis.cell < _axis.cell_count - 1) {
      _axis.dir = 1;
      _axis.target += _axis.spacing;
    }
    if (_backward && _axis.cell > 0) {
      _axis.dir = -1;
      _axis.target -= _axis.spacing;
    }
  } else {
    _axis.pos += LETTER_GRID_SPEED * _axis.dir;

    var _is_held = _axis.dir == 1 ? _forward : _backward;
    var _distance = (_axis.target - _axis.pos) * _axis.dir; // 0 or less once the target is reached

    if (_distance <= 0) {
      var _target_cell = letter_grid_axis_get_cell(_axis, _axis.target);
      var _has_next_cell = _axis.dir == 1 ? _target_cell < _axis.cell_count - 1 : _target_cell > 0;

      // Keep gliding without a stop while the key is held, otherwise snap to the cell
      if (_is_held && _has_next_cell) {
        _axis.target += _axis.spacing * _axis.dir;
      } else {
        _axis.pos = _axis.target;
        _axis.is_rebounding = false;
      }
    } else if (!_is_held && !_axis.is_rebounding && _distance >= _axis.rebound_distance) {
      // The key was let go early in the move: slide back to the cell it came from.
      // is_rebounding stops the way back from turning around again
      _axis.dir = -_axis.dir;
      _axis.target += _axis.spacing * _axis.dir;
      _axis.is_rebounding = true;
    }
  }

  _axis.cell = letter_grid_axis_get_cell(_axis, _axis.pos);
}

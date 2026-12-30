/// @function letter_grid_init()
/// @desc Places the letter grid and its crosshair for entering a name.
/// @self Id.Instance
function letter_grid_init() {
  letter_grid_place_axis(letter_grid_axis_x, menu_win_inst_options.x + 14);
  letter_grid_place_axis(letter_grid_axis_y, menu_win_inst_options.y + 20);
  name_entry_name = "";
}

/// @function letter_grid_get_letter()
/// @desc Returns the selected letter, or the code of the selected button (see global.new_user_chr_map).
/// @self Id.Instance
/// @return {String} The letter
function letter_grid_get_letter() {
  return global.new_user_chr_map[(letter_grid_axis_y.cell * global.letter_grid_columns) + letter_grid_axis_x.cell];
}

/// @function letter_grid_press_key()
/// @desc Types the selected letter, or runs the OK or Back button of the grid.
/// @self Id.Instance
function letter_grid_press_key() {
  var _letter = letter_grid_get_letter();

  switch (_letter) {
    default:
      if (string_length(name_entry_name) < NAME_MAX_LENGTH) {
        name_entry_name += _letter;
        audio_play_sound(snd_text, 1, false);
      }
      break;

    case "!":
    case "@": // OK
      if (name_entry_name == "")
        audio_play_sound(snd_error, 1, false);
      else
        name_entry_save();
      break;

    case "#":
    case "$": // Back
      win_main_activate(MENU_INDEX.NAME_SELECT,, snd_throw);
      break;
  }
}

/// @function name_entry_save()
/// @desc Saves the entered name and returns to the user page. Creates the user, unless it is a rename.
/// @self Id.Instance
function name_entry_save() {
  if (!name_entry_rename) {
    global.users[global.user_index] = new user_create();
    dungeon_seq_init(global.user_index);
  }
  global.users[global.user_index].Name = name_entry_name;

  user_save();
  win_main_activate(MENU_INDEX.NAME_SELECT,, snd_kinstone_connect);
  selector_index_main = global.user_index;
  name_entry_rename = false;
}

/// @function letter_grid_draw_letters()
/// @desc Draws the letters, and the OK and Back buttons in the last row.
/// @self Id.Instance
function letter_grid_draw_letters() {
  var _last_row = global.letter_grid_rows - 1;

  for (var _row = 0; _row <= _last_row; _row++) {
    // Letters are centered in their cell. The last row holds the buttons, which are
    // wider than a cell, so it is drawn from the top left corner instead
    var _is_last_row = _row == _last_row;
    draw_set_halign(_is_last_row ? fa_left : fa_center);
    draw_set_valign(_is_last_row ? fa_top : fa_middle);
    var _offset_x = _is_last_row ? 0 : 3;
    var _offset_y = _is_last_row ? 0 : 8;

    for (var _column = 0; _column < global.letter_grid_columns; _column++) {
      var _text = global.new_user_chr_map[(_row * global.letter_grid_columns) + _column];
      switch (_text) {
        case "!":
          _text = text_get("menu.name_entry.ok");
          break;
        case "#":
          _text = text_get("menu.name_entry.back");
          break;
        case "@":
        case "$":
          _text = ""; // Second cell of a button, already covered by its label
          break;
      }

      draw_text(
        letter_grid_axis_x.origin + (_column * global.letter_grid_spacing_w) + _offset_x,
        letter_grid_axis_y.origin + (_row * global.letter_grid_spacing_h) + _offset_y,
        _text
      );
    }
  }
}

/// @function letter_grid_draw_cross_hair_h()
/// @desc Draws the horizontal line of the crosshair.
/// @self Id.Instance
function letter_grid_draw_cross_hair_h() {
  draw_set_alpha(0.5);
  for (var _x = menu_win_inst_options.x + 6; _x < menu_win_inst_options.x + menu_win_inst_options.W - 6; _x++) {
    draw_sprite(spr_pixel, 0, _x, letter_grid_axis_y.pos + 8);
  }
  draw_set_alpha(1);
}

/// @function letter_grid_draw_cross_hair_v()
/// @desc Draws the vertical line of the crosshair.
/// @self Id.Instance
function letter_grid_draw_cross_hair_v() {
  draw_set_alpha(0.5);
  for (var _y = menu_win_inst_options.y + 6; _y < menu_win_inst_options.y + menu_win_inst_options.H - 6; _y++) {
    draw_sprite(spr_pixel, 0, letter_grid_axis_x.pos + 3, _y);
  }
  draw_set_alpha(1);
}

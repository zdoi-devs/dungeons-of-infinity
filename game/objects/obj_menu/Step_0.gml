/// @description obj_menu Step Event

// Feather disable GM2064
alt_tab_check();

if (instance_exists(error_msg_inst))
  exit;

if (menu_win_main_shift) {
  var _new_x = menu_win_inst_main.x + (menu_win_main_shift_dir * menu_win_main_shift_v);

  if ((menu_win_main_shift_dir == 1 && _new_x >= menu_win_main_x_end) || (menu_win_main_shift_dir == -1 && _new_x <= menu_win_main_x_end)) {
    _new_x = menu_win_main_x_end;
    menu_active = true;
    menu_win_main_shift = false;
  }

  win_main_set_x(_new_x);
  if (menu_win_main_shift)
    exit;

  if (menu_win_options_active) {
    menu_win_inst_options.visible = true;
    menu_win_inst_title2.visible = true;
  }
}

if (!menu_active)
  exit;

if (keyboard_check(vk_alt))
  exit;

var _input_menu_up = input_check_pressed("menu_up");
var _input_menu_down = input_check_pressed("menu_down");
var _input_menu_left = input_check_pressed("menu_left");
var _input_menu_right = input_check_pressed("menu_right");
var _input_menu_input = input_check_pressed("menu_input");
var _input_menu_back = input_check_pressed("menu_back");

switch (menu_active_index) {
  // Any page built from rows: up/down moves the selector (scrolling if needed), left/right changes toggles and sliders
  default:
    var _win_main = menu_win_main_active;
    if (!_win_main && !(menu_win_options_active && menu_selector[menu_win_options_menu_index]))
      break;

    var _dir = _input_menu_down ? 1 : (_input_menu_up ? -1 : 0);
    if (_dir != 0) {
      if (_win_main)
        selector_index_main = menu_move_selector(menu_win_main_menu_index, selector_index_main, _dir);
      else
        selector_index_options = menu_move_selector(menu_win_options_menu_index, selector_index_options, _dir);
      break;
    }

    var _row = menu_selected_row();
    if (_row != undefined && menu_row_has_value(_row))
      menu_row_hold(_row);
    break;

  case MENU_INDEX.CHARACTER:
    var _step = _input_menu_up ? -3 : (_input_menu_down ? 3 : (_input_menu_left ? -1 : (_input_menu_right ? 1 : 0)));
    if (_step != 0) {
      global.link_character_index = (global.link_character_index + _step + LINK_CHARACTERS) mod LINK_CHARACTERS;
      audio_play_sound(snd_text, 1, false);
    }
    break;

  case MENU_INDEX.NEW_USER:
    if (menu_step_new_user(_input_menu_input, _input_menu_back))
      exit;

    break;
}

// Confirm runs the selected row's action; pages without rows (Stats, Character...) just close
if (_input_menu_input) {
  var _selected = menu_selected_row();
  if (_selected == undefined)
    menu_back();
  else
    menu_row_select(_selected);
} else if (_input_menu_back) {
  menu_back();
}

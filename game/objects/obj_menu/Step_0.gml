/// @description obj_menu Step Event

// Feather disable GM2064
alt_tab_check();

if (instance_exists(error_msg_inst))
  exit;

// Slide the main window into place. The options window appears once there is room for it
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

// Alt is part of window shortcuts such as Alt + Tab, so ignore the menu keys while it is held
if (keyboard_check(vk_alt))
  exit;

var _input_menu_up = input_check_pressed("menu_up");
var _input_menu_down = input_check_pressed("menu_down");
var _input_menu_left = input_check_pressed("menu_left");
var _input_menu_right = input_check_pressed("menu_right");
var _input_menu_input = input_check_pressed("menu_input");
var _input_menu_back = input_check_pressed("menu_back");

switch (menu_active_index) {
  // Any page built from rows: up/down moves the selector (scrolling if needed), left/right changes
  // toggles and sliders, or picks a column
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
    if (_row != undefined) {
      menu_row_hold(_row);
      if (menu_row_is_binding(_row) && keyboard_check_pressed(vk_delete))
        menu_clear_binding(_row);
    }
    break;

  // Up and down move by a whole row of the character grid
  case MENU_INDEX.CHARACTER:
    if (_input_menu_up)
      menu_step_character(-MENU_CHARACTER_COLUMNS);
    else if (_input_menu_down)
      menu_step_character(MENU_CHARACTER_COLUMNS);
    else if (_input_menu_left)
      menu_step_character(-1);
    else if (_input_menu_right)
      menu_step_character(1);
    break;

  case MENU_INDEX.NEW_USER:
    if (menu_step_new_user(_input_menu_input, _input_menu_back))
      exit;

    break;
}

// On the controls pages, Select is a button to set and not a way out
if (_input_menu_back && (menu_active_index == MENU_INDEX.CONTROLS_GAMEPAD || menu_active_index == MENU_INDEX.CONTROLS_KEYBOARD) && input_gamepad_check_pressed(input_player_get_gamepad(), gp_select))
  _input_menu_back = false;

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

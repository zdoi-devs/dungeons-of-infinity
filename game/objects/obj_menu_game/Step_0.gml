/// @description obj_menu_game Step Event

link_pause_hit_flashing_timer();

if (quitting) {
  exit;
}

if (open) {
  alpha += alpha_speed;
  if (alpha >= 1) {
    alpha = 1;
    open = false;
  }
  exit;
}

if (close) {
  alpha -= alpha_speed;
  if (alpha <= 0) {
    instance_destroy(id);
  }
  exit;
}

if (keyboard_check(vk_alt))
  exit;

var _input_menu_up = input_check_pressed("menu_up");
var _input_menu_down = input_check_pressed("menu_down");
var _input_menu_input  = input_check_pressed("menu_input");
var _input_menu_access = input_check_pressed("menu_access");
var _input_menu_back   = input_check_pressed("menu_back");

// Rows behave as in the title menu: up/down moves (scrolling if needed), left/right changes toggles and sliders,
// Confirm runs the row, Back (or the pause button) leaves the page
var _page = menu_active_index;
var _row = menu[_page][selector_pos];
var _dir = _input_menu_down ? 1 : (_input_menu_up ? -1 : 0);

if (_dir != 0) {
  selector_pos = menu_move_selector(_page, selector_pos, _dir);
} else if (menu_row_has_value(_row)) {
  menu_row_hold(_row);
}

if (_input_menu_input) {
  menu_row_select(_row);
} else if (_input_menu_access || _input_menu_back) {
  menu_back();
}

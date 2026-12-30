/// @description obj_button Begin Step Event

clicked_l = false;
clicked_r = false;

if (global.msg_box_flag && !msg_box_button) {
  mouse_over = false;
  exit;
}

if (!visible)
  exit;

mouse_over = mouse_x >= x && mouse_y >= y && mouse_x < x + W && mouse_y < y + H;

if (mouse_over && mouse_check_button_pressed(mb_left))
  clicked_l = true;
if (mouse_over && mouse_check_button_pressed(mb_right))
  clicked_r = true;

if (clicked_l && checkbox)
  chk_status = !chk_status;

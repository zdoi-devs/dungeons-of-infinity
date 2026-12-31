/// @description obj_button Draw Event

if (!visible)
  exit;

draw_set_font(font);

var _highlight = 0;
if (mouse_over) {
  _highlight++;
  if (mouse_check_button(mb_left))
    _highlight++;
}

var _r = color_get_red(color);
var _g = color_get_green(color);
var _b = color_get_blue(color);
draw_set_color(make_color_rgb(_r + (_r * .25 * _highlight), _g + (_g * 0.25 * _highlight), _b + (_b * 0.25 * _highlight)));
draw_set_alpha(0.9);
draw_rectangle(x, y, x + W - 1, y + H - 1, false);

if (checkbox) {
  draw_set_color(color);
  var _x1 = x + W;
  var _x2 = _x1 + H - 2;
  draw_rectangle(_x1, y, _x2, y + H - 1, false);
  draw_set_color(c_white);
  if (chk_status)
    draw_rectangle(_x1 + 3, y + 4, _x2 - 4, y + H - 5, false);
}
draw_set_alpha(1);

if (text != "") {
  draw_set_color(active ? text_color_active : text_color_default);
  draw_text(x + 3, y + 2, text);
}

if (button_sprite != noone) {
  set_brightness(_highlight * 0.1);
  draw_sprite(button_sprite, button_sprite_index, x + 3, y + 2);
  shader_reset();
}

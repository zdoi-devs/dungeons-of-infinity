/// @description obj_save Draw Event

draw_set_alpha(alpha);
draw_set_color(#FFFFFF);

draw_sprite_stretched(sprite_index, 0, frame_x, frame_y, frame_w, frame_h);

draw_set_alpha(1);

draw_set_halign(fa_center);
draw_set_font(global.menu_font);
draw_text(frame_centre, frame_y + 16, text_get("menu.game_saved"));

for (var i = 0; i < menu_items; i++) {
  draw_set_font(global.menu_font_innactive);

  var _text = menu_text[i];

  var _text_w = string_width(_text);
  var _text_h = string_height(_text);

  draw_set_halign(fa_center);
  var _text_pos_x = frame_centre;
  var _text_pos_y = frame_y + 46 + (i * 20);
  var _selector_x = frame_centre - (_text_w / 2) - 2;

  if (i == selector_pos) {
    draw_set_color(#284028);
    draw_set_font(global.menu_font);
    var _selector_y = _text_pos_y - 2;
    var _selector_x2 = _selector_x + _text_w + 3;
    var _selector_y2 = _selector_y + _text_h + 2;
    draw_rectangle(_selector_x, _selector_y, _selector_x2, _selector_y2, false);
  }

  draw_set_color(#FFFFFF);

  draw_text(_text_pos_x, _text_pos_y, _text);

  draw_set_halign(fa_left);

  draw_set_color(#FFFFFF);
}

/// @description obj_item_bombs Draw Event

if (alpha < 1) {
  // Used just for the intro scene
  draw_set_alpha(alpha);

  if (show_shadow)
    draw_sprite(shadow_spr, 0, x + shadow_offset_x, y_base + shadow_offset_y);

  var _y = floor(y);
  draw_sprite(sprite_index, image_index, x, _y);

  if (show_amount && Amount > 1) {
    draw_set_font(global.font_item_values);
    draw_set_halign(fa_left);
    draw_text(x + amount_offset_x, _y - 6, string(Amount));
  }

  draw_set_alpha(1);
} else {
  event_inherited();
}

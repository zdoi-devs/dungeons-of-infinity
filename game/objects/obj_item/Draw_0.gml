/// @description obj_item Draw Event

if (alpha == 1)
  pixel_render_dim(Lighting, Lighting, palette, palette_spr, Index, false, []);

draw_set_alpha(alpha);

if (show_shadow)
  draw_sprite(shadow_spr, 0, x + shadow_offset_x, y_base + shadow_offset_y);

var _y = floor(y);

draw_sprite(sprite_index, image_index, x, _y);

obj_draw_in_water(false);

if ((show_amount && Amount > 1) || global.item_data[class].Type == ITEM_TYPE.INV_CHRG) {
  draw_set_font(global.font_item_values);
  draw_set_halign(fa_left);
  draw_text(x + amount_offset_x, _y - 6, string(Amount));
}

if (show_price && price > 1) {
  draw_set_font(global.font_numbers);
  draw_set_halign(fa_center);
  draw_set_color(price_color);

  draw_text(x, _y + 4, price_modified);

  draw_set_color(c_white);
  draw_set_halign(fa_left);
}

draw_set_alpha(1);

if (alpha == 1)
  shader_reset();


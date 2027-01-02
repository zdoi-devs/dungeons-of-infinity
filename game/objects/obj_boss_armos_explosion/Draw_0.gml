/// @description obj_boss_armos_explosion Draw Event

if (alttp_visuals) {
  armos_draw_explosion_alttp();
  exit;
}

pixel_render(true, true, false, noone, 0, true, colors[color_frame]);

draw_sprite_ext(sprite_index, image_index, x_tl, y_tl, 1, 1, 0, c_white, 1);

draw_sprite_ext(sprite_index, image_index, x_tr, y_tr, -1, 1, 0, c_white, 1);

draw_sprite_ext(sprite_index, image_index, x_bl, y_bl, 1, -1, 0, c_white, 1);

draw_sprite_ext(sprite_index, image_index, x_br, y_br, -1, -1, 0, c_white, 1);

shader_reset();

/// @description obj_switch_block Draw Event

pixel_render_dim(true, true, true, spr_palette_switch_block, color, false, []);

if (corner_tl)
  draw_sprite(sprite_index, img_index, X1, Y1);
if (corner_tr)
  draw_sprite(sprite_index, img_index, X2 - 15, Y1);
if (corner_bl)
  draw_sprite(sprite_index, img_index, X1, Y2 - 15);
if (corner_br)
  draw_sprite(sprite_index, img_index, X2 - 15, Y2 - 15);

if (segment_l)
  draw_sprite_stretched(sprite_index, img_index, X1, segment_l_y, 16, segment_l_h);
if (segment_r)
  draw_sprite_stretched(sprite_index, img_index, X2 - 15, segment_r_y, 16, segment_r_h);
if (segment_t)
  draw_sprite_stretched(sprite_index, img_index, segment_t_x, Y1, segment_t_w, 16);
if (segment_b)
  draw_sprite_stretched(sprite_index, img_index, segment_b_x, Y2 - 15, segment_b_w, 16);

shader_reset();

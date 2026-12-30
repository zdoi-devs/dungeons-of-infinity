/// @description obj_item_rupee Draw Event

pixel_render_dim(true, true, true, s_palette_rupee, palette_index, false, noone, false, 0);

if (from == container_type.pot)
  draw_sprite(spr_shadow_small, 0, x, y);

// Adding floor makes it less smooth and more like the real game, looks too smooth otherwise
z = floor(spawn_z);

draw_sprite(sprite_index, image_index, x, y - z);

if (show_value) {
  var _item_number_index = get_item_number_index(value_amount);
  draw_sprite(s_item_numbers, _item_number_index, x, y - z - 6);
}

shader_reset();

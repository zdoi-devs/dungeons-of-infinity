/// @description obj_hookshot Draw Event

pixel_render(true, true, false, noone, 0, false, []);

// Handle
if (obj_link.facing != DIR_UP)
  draw_sprite_ext(spr_hookshot_handle, 0, start_point_x, start_point_y, 1, 1, dir, c_white, 1);

for (var _chain_index = 0; _chain_index < chains; _chain_index++) {
  draw_sprite(spr_hookshot_chain, chain_ani_frame, chain_x_list[| _chain_index], chain_y_list[| _chain_index]);
}

if (obj_link.facing == DIR_UP && y_base > obj_link.y - 20) {
  // When facing up and close to Link, don't draw the hook, this is to prevent the hook from being drawn over link since it's a layer above
} else {
  draw_sprite_ext(sprite_index, 0, x, y_base, 1, 1, dir, c_white, 1);
}

shader_reset();

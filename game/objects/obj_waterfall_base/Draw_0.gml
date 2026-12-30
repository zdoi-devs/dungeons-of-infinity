/// @description obj_waterfall_base Draw Event - Foam at the base of a waterfall

pixel_render(true, true, true, spr_waterfall_pal, color, false, []);

draw_sprite_stretched(sprite_index, image_index, x, y, W, sprite_height);

shader_reset();

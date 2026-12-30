/// @description obj_item_fairy Draw Event

pixel_render_dim(Lighting, Lighting, palette, palette_spr, Index, false, []);

draw_sprite(shadow_spr, 0, x, y_base);

draw_sprite_ext(sprite_index, image_index, x, floor(y), dir, 1, 0, c_white, 1);

shader_reset();

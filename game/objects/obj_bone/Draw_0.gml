/// @description obj_bone Draw Event

pixel_render_dim(true, true, true, spr_palette_skeleton, color_index, false, []);

draw_sprite(spr_shadow_medium, 0, x, y_base);

draw_self();

shader_reset();

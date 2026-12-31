/// @description obj_leaf_inside Draw Event

pixel_render(true, false, false, noone, 0, false, []);
draw_sprite_ext(spr_leaf_shadow, 0, x, y_base, flip_x, flip_y, rot, c_white, 1);
shader_reset();

pixel_render(true, true, false, noone, 0, false, []);

draw_sprite_ext(sprite_index, 0, x, y, flip_x, flip_y, rot, c_white, 1);

shader_reset();

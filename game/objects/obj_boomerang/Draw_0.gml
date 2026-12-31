/// @description obj_boomerang Draw Event

pixel_render(true, true, false, noone, 0, false, []);

draw_sprite_ext(sprite_index, image_index, x, y_base, flip ? -1 : 1, 1, rot, c_white, 1.0);

shader_reset();

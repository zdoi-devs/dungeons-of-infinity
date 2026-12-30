/// @description obj_enemy_poe Draw Event

enemy_draw_shadow();

enemy_pixel_render(,,, !is_poe);

draw_sprite_ext(sprite_index, image_index, x, y, dir, 1, 0, c_white, 1);

shader_reset();

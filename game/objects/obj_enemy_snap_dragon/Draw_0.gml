/// @description obj_enemy_snap_dragon Draw Event

enemy_draw_shadow();

enemy_pixel_render(true, spr_enemy_snap_dragon_pal, Type);

draw_sprite_ext(sprite_index, image_index, x, y, dir == DIR_LEFT || dir == DIR_RIGHT ? -1 : 1, 1, 0, c_white, 1);

shader_reset();

obj_draw_in_water();

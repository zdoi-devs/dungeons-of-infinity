/// @description obj_enemy_skeleton Draw Event

enemy_draw_shadow();

enemy_pixel_render(true, spr_palette_skeleton, Type);
draw_self();
draw_sprite(spr_enemy_skeleton_head, head_dir - 1, x, y - 10);
shader_reset();


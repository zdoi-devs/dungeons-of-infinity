/// @description obj_enemy_soldier_simple Draw Event

enemy_draw_shadow();

enemy_pixel_render(true, spr_enemy_soldier_palette, color_index);

draw_self();

draw_sprite(head_spr, head_index, x, y - 10);

shader_reset();


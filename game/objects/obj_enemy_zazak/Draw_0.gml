/// @description obj_enemy_zazak Draw Event

enemy_draw_shadow();

enemy_pixel_render();

draw_self();

draw_sprite(head_spr, 6, x, y - 7);

shader_reset();

obj_draw_in_water();

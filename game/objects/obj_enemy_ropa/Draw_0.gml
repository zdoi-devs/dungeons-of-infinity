/// @description obj_enemy_ropa Draw Event

enemy_draw_shadow();

enemy_pixel_render(true, spr_enemy_ropa_pal, Type);

draw_self();

shader_reset();

obj_draw_in_water();

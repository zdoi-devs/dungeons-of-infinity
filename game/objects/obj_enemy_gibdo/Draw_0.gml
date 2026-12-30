/// @description obj_enemy_gibdo Draw Event

enemy_draw_shadow();

enemy_pixel_render(true, spr_enemy_gibdo_pal, Type);

draw_self();

shader_reset();

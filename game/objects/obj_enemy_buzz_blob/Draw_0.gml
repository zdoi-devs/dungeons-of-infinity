/// @description obj_enemy_buzz_blob Draw Event

enemy_draw_shadow();

enemy_pixel_render(state == ENEMY_STATE.SHOCK, spr_enemy_buzz_blob_palette, shock_pal);

draw_self();

shader_reset();

obj_draw_in_water();

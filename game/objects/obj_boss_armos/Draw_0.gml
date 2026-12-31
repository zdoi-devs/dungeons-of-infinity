/// @description obj_boss_armos Draw Event

pixel_render(true, true, false, noone, 0, false, 0);
var _shadow_frame = (z <= 7 ? 0 : (z <= 14 ? 1 : (z <= 21 ? 2 : 3)));
draw_sprite(spr_shadow_armos, _shadow_frame, x + obj_boss_armos_c.shake_offset, y_base);
shader_reset();

enemy_pixel_render();
draw_sprite(spr_boss_armos, image_index, x + obj_boss_armos_c.shake_offset, y);
shader_reset();


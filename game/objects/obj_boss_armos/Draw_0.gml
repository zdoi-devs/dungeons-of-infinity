/// @description obj_boss_armos Draw Event

var _draw_x = x + armos_get_shake_offset();

pixel_render(true, true, false, noone, 0, false, 0);
var _shadow_frame = (z <= 7 ? 0 : (z <= 14 ? 1 : (z <= 21 ? 2 : 3)));
if (obj_boss_armos_c.alttp_visuals)
  armos_draw_shadow_alttp(_draw_x);
else
  draw_sprite(spr_shadow_armos, _shadow_frame, _draw_x, y_base);
shader_reset();

enemy_pixel_render();
draw_sprite(spr_boss_armos, image_index, _draw_x, y);
shader_reset();


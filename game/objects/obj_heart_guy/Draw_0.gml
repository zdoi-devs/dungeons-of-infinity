/// @description obj_heart_guy Draw Event

if (disappeared)
  exit;

pixel_render_dim(true, true, false, noone, 0, false, []);

draw_sprite(spr_shadow_large, 0, x, y);
draw_sprite(sprite_index, image_index, x, y - z);

shader_reset();

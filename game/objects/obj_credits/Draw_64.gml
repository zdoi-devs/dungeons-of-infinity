/// @description obj_credits Draw GUI Event

if (!surface_exists(text_surface))
  text_surface = surface_create(text_surface_w, floor(text_surface_h));

draw_set_halign(fa_center);

draw_set_font(global.font_blue);

surface_set_target(text_surface);
draw_clear_alpha(c_black, 0.0);

draw_set_alpha(alpha);

for (var i = 0; i < text_array_len; i++) {
  var _y = text_y + (i * 64);
  draw_text_transformed(text_x, _y, text_array[i], 4, 4, 0);
}

surface_reset_target();

gpu_set_texfilter(frac(global.window_scale) != 0);
draw_surface(text_surface, text_surface_x, text_surface_y);
gpu_set_texfilter(false);

draw_set_alpha(1);
draw_set_halign(fa_left);

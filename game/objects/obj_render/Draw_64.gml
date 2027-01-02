/// @description obj_render Draw GUI Event

render_draw_mosaic();

render_draw_heat();

render_draw_fade();

render_draw_level_fade();

render_draw_shake();

render_draw_bonk_shake();

window_begin_picture();

if (global.users[global.user_index].Prefs[PREF.CRT]) {
  crt_draw(application_surface, 0, 0, crt_sizes, false, 0.04, false, 0.03, 80.0, true, false, true, 0.04);
} else {
  draw_surface(application_surface, 0, 0);
}

// Render arcade screen
if (global.arcade_vp_show) {
  // Dim the Room
  draw_set_color(c_black);
  draw_set_alpha(0.5);
  draw_rectangle(view1_x, 0, view1_x2, view1_y2, false);
  draw_set_color(c_white);
  draw_set_alpha(1.0);
  crt_draw_stretched(global.arcade_vp_surface, global.arcade_vp_render_x, global.arcade_vp_render_y, global.arcade_vp_render_w, global.arcade_vp_render_h, global.arcade_vp_sizes, true, 0.2, true, 0.025, 80.0, true, true, true, 0.04);
}

render_draw_debug_stats();

if (global.cheats_enabled) {
  draw_set_alpha(0.07);
  draw_set_colour(c_black);
  draw_rectangle(floor(cheat_watermark_x), floor(cheat_watermark_y), floor(cheat_watermark_x + cheat_watermark_size), floor(cheat_watermark_y + cheat_watermark_size), false);

  // Restore the draw state
  draw_set_alpha(1);
  draw_set_colour(c_white);
}

window_end_picture();

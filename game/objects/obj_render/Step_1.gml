/// @description obj_render Begin Step Event

if (global.arcade_vp_show) {
  if (!surface_exists(global.arcade_vp_surface))
    arcade_set_vp();
}

/// Cheat Watermark Movement
// Handle X
if (cheat_watermark_x + cheat_watermark_hsp >= screen_boundary_right) {
  cheat_watermark_x = screen_boundary_right;
  cheat_watermark_hsp *= -1;
} else if (cheat_watermark_x + cheat_watermark_hsp <= screen_boundary_left) {
  cheat_watermark_x = screen_boundary_left;
  cheat_watermark_hsp *= -1;
}

// Handle Y
if (cheat_watermark_y + cheat_watermark_vsp >= screen_boundary_bottom) {
  cheat_watermark_y = screen_boundary_bottom;
  cheat_watermark_vsp *= -1;
} else if (cheat_watermark_y + cheat_watermark_vsp <= screen_boundary_top) {
  cheat_watermark_y = screen_boundary_top;
  cheat_watermark_vsp *= -1;
}

cheat_watermark_x += cheat_watermark_hsp;
cheat_watermark_y += cheat_watermark_vsp;

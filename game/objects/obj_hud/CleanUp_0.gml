/// @description obj_hud Clean Up Event

if (global.speedrun) {
  buffer_delete(pix_buf);
  if (surface_exists(pix_surf)) {
    surface_free(pix_surf);
  }
}

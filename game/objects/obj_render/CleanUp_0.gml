/// @description obj_render Clean Up Event

if (surface_exists(mosaic_screen_buffer))
  surface_free(mosaic_screen_buffer);
if (surface_exists(global.room_fade_surface))
  surface_free(global.room_fade_surface);
if (surface_exists(global.lighting_mask))
  surface_free(global.lighting_mask);

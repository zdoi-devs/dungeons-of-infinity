/// @description obj_zerberk_mini_arcade_game Destroy Event

surface_free(game_surface);
with (obj_zerberk_mini_arcade_alien)
  instance_destroy(id);
with (obj_zerberk_mini_arcade_ship)
  instance_destroy(id);
with (obj_zerberk_mini_arcade_laser)
  instance_destroy(id);
with (obj_zerberk_mini_arcade_explosion)
  instance_destroy(id);
sound_stop(SND_ZERBERK_MINI_ARCADE_DEATH);

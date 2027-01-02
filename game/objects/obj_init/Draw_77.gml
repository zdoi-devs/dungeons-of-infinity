/// @description obj_init Post-Draw Event

if (init) {
  init = false;
  init_game();
  if (global.fullscreen != window_get_fullscreen())
    window_set_fullscreen(global.fullscreen);
  instance_destroy(id);
  room_goto_next();
}

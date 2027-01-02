/// @description obj_arcade_shredder_tv Draw Begin Event

if (state != ARCADE_STATE.UN_USED) {
  surface_set_target(game_surface);

  draw_sprite(spr_shredder_tv_bg, 0, 0, 0);

  surface_reset_target();
}

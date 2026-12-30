/// @description obj_arcades End Step Event

switch (state) {
  case ARCADE_STATE.UN_USED:
    break;

  case ARCADE_STATE.RESET:
    break;

  case ARCADE_STATE.ATTRACT_SCREEN:
    break;

  case ARCADE_STATE.GAME_START_INIT:
    music_fade(0.25, 12);
    with (obj_link)
      link_update_state(LINK_STATE.VIDEO_GAME);
    state = ARCADE_STATE.GAME_STARTED;
    break;

  case ARCADE_STATE.GAME_STARTED:
    break;

  case ARCADE_STATE.GAME_OVER:
    with (obj_link)
      link_update_state(LINK_STATE.STANDING);
    break;

  case ARCADE_STATE.UNLOAD:
    if (surface_exists(sprite_bg))
      surface_free(sprite_bg);
    if (surface_exists(game_surface))
      surface_free(game_surface);
    global.arcade_active_inst = noone;
    music_fade(1, 12);
    with (obj_link)
      link_update_state(LINK_STATE.STANDING);
    global.arcade_vp_show = false;
    game_allowed = false;
    state = ARCADE_STATE.UN_USED;
    break;
}

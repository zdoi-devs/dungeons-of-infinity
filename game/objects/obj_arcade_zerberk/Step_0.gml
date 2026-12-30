/// @description obj_arcade_zerberk Step Event

event_inherited();

switch (state) {
  case ARCADE_STATE.UN_USED:

    break;

  case ARCADE_STATE.RESET:

    global.arcade_active_inst = self;

    arcade_set_cam(cam_w, cam_h);

    game_surface = surface_create(room_w, room_h);

    Level = 0;
    lives_left = 2;
    score_points = 0;
    spawned_arcade = false;

    state = ARCADE_STATE.ATTRACT_SCREEN;

    zerberk_level_reset();

    break;

  case ARCADE_STATE.ATTRACT_SCREEN:
    break;

  case ARCADE_STATE.GAME_START_INIT:

    zerberk_level_reset();

    break;

  case ARCADE_STATE.GAME_STARTED:

    if (!zerberk_in_level(hero.x, hero.y)) {
      zerberk_level_reset();
    }

    break;

  case ARCADE_STATE.GAME_OVER:
    if (input_check_pressed("inventory") || input_check_pressed("sword")) {
      state = ARCADE_STATE.RESET;
    }
    break;

  case ARCADE_STATE.UNLOAD:
    zerberk_level_destroy();
    break;
}

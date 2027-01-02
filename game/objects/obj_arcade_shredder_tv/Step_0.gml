/// @description obj_arcade_shredder_tv Step Event

event_inherited();

switch (state) {
  case ARCADE_STATE.UN_USED:

    break;

  case ARCADE_STATE.RESET:

    global.arcade_active_inst = self;

    arcade_set_cam(cam_w, cam_h);

    game_surface = surface_create(room_w, room_h);

    state = ARCADE_STATE.ATTRACT_SCREEN;

    break;

  case ARCADE_STATE.GAME_START_INIT:

    break;

  case ARCADE_STATE.GAME_STARTED:

    break;

  case ARCADE_STATE.GAME_OVER:

    break;

  case ARCADE_STATE.UNLOAD:

    break;
}

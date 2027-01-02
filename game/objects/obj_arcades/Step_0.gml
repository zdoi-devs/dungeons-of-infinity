/// @description obj_arcades Step Event

link_in_front = (obj_link.x >= x - 7 && obj_link.x <= x + 7 && obj_link.y - 6 >= y - 1 && obj_link.y - 6 <= y + 1 && obj_link.facing == DIR_UP);

if (!game_allowed && !link_in_front)
  game_allowed = true; // To make sure Link steps away from machine first after exiting before showing screen again when coming back

switch (state) {
  case ARCADE_STATE.UN_USED:
    if (link_in_front && game_allowed) {
      global.arcade_vp_show = true;
      state = ARCADE_STATE.RESET;
    }
    break;

  case ARCADE_STATE.ATTRACT_SCREEN:
  case ARCADE_STATE.GAME_OVER:
    if (!link_in_front) {
      state = ARCADE_STATE.UNLOAD;
      break;
    }
}

switch (state) {
  case ARCADE_STATE.RESET:
    break;

  case ARCADE_STATE.GAME_START_INIT:
    break;

  case ARCADE_STATE.UNLOAD:
    break;
}

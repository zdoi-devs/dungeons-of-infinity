/// @description obj_zerberk_mini_arcade_game Step Event

switch (state) {
  case MINI_ARCADE_STATE.TITLE:
    if (input_check_pressed("inventory")) {
      state = MINI_ARCADE_STATE.START;
      show_level = true;
      score_shown = true;
      score_points = 0;
      Level = 0;
      level_change = false;
      alarm[2] = 100;
      instance_create_depth(0, 0, depth, obj_zerberk_mini_arcade_ship);
    }

    break;

  case MINI_ARCADE_STATE.START:
    if (level_change && instance_number(obj_zerberk_mini_arcade_alien) == 0) {
      level_change = false;
      alarm[3] = 60;
    }
    break;

  case MINI_ARCADE_STATE.GAME_OVER:
    if (input_check_pressed("inventory") || input_check_pressed("sword")) {
      state = MINI_ARCADE_STATE.TITLE;
    }
    break;
}

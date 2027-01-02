/// @description obj_arcade Begin Step Event

event_inherited();

switch (state) {
  case ARCADE_STATE.UN_USED:
    break;

  case ARCADE_STATE.ATTRACT_SCREEN:
    if (input_check_pressed("item") || input_check_pressed("sword")) {
      var _rupees = global.inventory.ItemData[ITEM_CLASS.RUPEE];
      if (_rupees.Amount > 0) {
        credits++;
        _rupees.Amount--;
        sound_play(SND_ARCADE_INSERT_COIN);
      } else {
        sound_restart(SND_ERROR);
      }
    }

    if (credits > 0 && input_check_pressed("inventory")) {
      credits--;
      state = ARCADE_STATE.GAME_START_INIT;
    }

    break;

  case ARCADE_STATE.GAME_STARTED:
    if (input_check_pressed("menu_access")) {
      input_clear_momentary(true);
      state = ARCADE_STATE.UNLOAD;
    }
    break;

  case ARCADE_STATE.GAME_OVER:
    if (input_check_pressed("menu_access")) {
      input_clear_momentary(true);
      state = ARCADE_STATE.UNLOAD;
    }
    break;
}

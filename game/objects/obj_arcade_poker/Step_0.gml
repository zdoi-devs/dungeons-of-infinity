/// @description obj_arcade_poker Step Event

event_inherited();

if (game_ready && (state == ARCADE_STATE.ATTRACT_SCREEN || state == ARCADE_STATE.GAME_OVER))
  arcade_slot_key_check_start();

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
    audio_stop_sound(win_sound);
    rupees_add(-(bet + 1), false);
    poker_init_deck();

    for (var i = 0; i < 5; i++) {
      hand[i] = -1;
      held_cards[i] = false;
      hold_pos = 0;
      current_hand = POKER_HAND.NOTHING;
      current_hand_str = "";
      win_amount = 0;
    }
    game_state = POKER_STATE.DEAL1;
    alarm[11] = deal_delay;

    break;

  case ARCADE_STATE.GAME_STARTED:
    switch (game_state) {
      case POKER_STATE.IDLE:
        break;
      case POKER_STATE.DEAL1:
        break;

      case POKER_STATE.HOLD:
        if (input_check_pressed("right")) {
          game_ready = true;
          alarm[1] = -1;
          hold_pos = (hold_pos + 1) mod 5;
        }
        if (input_check_pressed("left")) {
          game_ready = true;
          alarm[1] = -1;
          hold_pos--;
          if (hold_pos < 0)
            hold_pos = 4;
        }
        if (input_check_pressed("action"))
          held_cards[hold_pos] = !held_cards[hold_pos];
        if (game_ready && input_check_pressed("sword")) {
          for (var i = 0; i < 5; i++) {
            hand[i] = held_cards[i] ? hand[i] : -1;
          }
          current_hand = POKER_HAND.NOTHING;
          current_hand_str = "";
          game_state = POKER_STATE.DEAL2;
          alarm[11] = deal_delay;
        }
        break;

      case POKER_STATE.DEAL2:
        break;
    }

    break;

  case ARCADE_STATE.GAME_OVER:
    break;

  case ARCADE_STATE.UNLOAD:
    current_hand = POKER_HAND.NOTHING;
    current_hand_str = "";
    break;
}

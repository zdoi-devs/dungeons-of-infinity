/// @description obj_arcade_poker Alarm 11 Event - Deal Delay

// Find next empty spot in hand to add card to

for (var i = 0; i < 5; i++) {
  if (hand[i] == -1) {
    poker_pick_card(i);
    sound_play(SND_POKER_CARD_DEAL);
    break;
  }
}

// See if there's a still an empty spot
for (var i = 0; i < 5; i++) {
  if (hand[i] == -1) {
    alarm[11] = deal_delay;
    exit;
  }
}

current_hand = poker_hand_value();
current_hand_str = poker_hand_string(current_hand);
deal_card_index = 0;
game_state++;

switch (game_state) {
  case POKER_STATE.HOLD:
    if (current_hand > POKER_HAND.NOTHING)
      sound_play(SND_POKER_BLIP);
    game_ready = false;
    alarm[1] = game_ready_delay;
    break;

  case POKER_STATE.WIN:

    if (current_hand > POKER_HAND.NOTHING) {
      if (current_hand > 0 && current_hand <= 2)
        win_sound = SND_POKER_WIN1;
      if (current_hand > 2 && current_hand <= 3)
        win_sound = SND_POKER_WIN2;
      if (current_hand > 3 && current_hand <= 4)
        win_sound = SND_POKER_WIN3;
      if (current_hand > 4 && current_hand <= 8)
        win_sound = SND_POKER_WIN4;
      if (current_hand > 8)
        win_sound = SND_POKER_WIN5;
      sound_play(win_sound);

      win_amount = poker_get_win_amount();
      rupees_add(win_amount, false);
    }

    state = ARCADE_STATE.GAME_OVER;

    game_ready = false;
    alarm[1] = game_ready_delay;

    break;
}

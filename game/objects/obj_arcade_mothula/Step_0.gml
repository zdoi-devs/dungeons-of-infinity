/// @description obj_arcade_mothula Step Event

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

    win_amount = 0;

    var _win_prob = irandom(10000);
    if (_win_prob <= 15) { // 15
      reel_spin_result = MOTHULA_SLOT_SYMBOL.JACKPOT;
    } else if (_win_prob > 15 && _win_prob <= 100) { // 85
      reel_spin_result = MOTHULA_SLOT_SYMBOL.SEVEN;
    } else if (_win_prob > 100 && _win_prob <= 275) { // 175
      reel_spin_result = MOTHULA_SLOT_SYMBOL.BELL;
    } else if (_win_prob > 275 && _win_prob <= 625) { // 350
      reel_spin_result = MOTHULA_SLOT_SYMBOL.ORANGE;
    } else if (_win_prob > 625 && _win_prob <= 1125) { // 500
      reel_spin_result = MOTHULA_SLOT_SYMBOL.PLUM;
    } else if (_win_prob > 1125 && _win_prob <= 2725) { // 1600
      reel_spin_result = MOTHULA_SLOT_SYMBOL.CHERRY;
    } else {
      reel_spin_result = MOTHULA_SLOT_SYMBOL.NONE;
    }

    if (reel_spin_result == MOTHULA_SLOT_SYMBOL.NONE) {
      reel_spin_result_symbols[0] = choose(0, 0, 0, 0, 1, 2, 3, 4, 5, 5, 6, 6);
      reel_spin_result_symbols[1] = choose(0, 0, 0, 0, 1, 2, 3, 4, 5, 5, 6, 6);
      reel_spin_result_symbols[2] = choose(0, 0, 0, 0, 1, 2, 3, 4, 5, 5, 6, 6);

      if (reel_spin_result_symbols[0] != 0 && reel_spin_result_symbols[0] == reel_spin_result_symbols[1] && reel_spin_result_symbols[1] == reel_spin_result_symbols[2] && reel_spin_result_symbols[2] == reel_spin_result_symbols[0]) {
        reel_spin_result_symbols[choose(0, 1, 2, 2)] = 0;
      }
    } else {
      reel_spin_result_symbols[0] = reel_spin_result;
      reel_spin_result_symbols[1] = reel_spin_result;
      reel_spin_result_symbols[2] = reel_spin_result;
    }

    for (var i = 0; i < 3; i++) {
      reel_spin[i] = true;
      reel_spin_result_seek[i] = false;
      reel_spin_index_seek[i] = -1;
      reel_spin_speed[i] = random_range(reel_spin_max_speed - 0.75, reel_spin_max_speed + 0.75);
    }

    alarm[1] = reel_spin_stop_delay + irandom(4);

    game_state = SLOT_STATE.SPIN;

    audio_play_sound(snd_slot_spin, 1, true);

    break;

  case ARCADE_STATE.GAME_STARTED:
    switch (game_state) {
      case SLOT_STATE.IDLE:
        break;

      case SLOT_STATE.SPIN:
        for (var i = 0; i < 3; i++) {
          if (!reel_spin[i])
            continue;

          reel_pos[i] -= reel_spin_speed[i];
          if (reel_pos[i] < 0)
            reel_pos[i] += global.mothula_slot_reel_h;

          var _reel_index = floor(reel_pos[i] / 16);

          if (reel_spin_result_seek[i]) {
            if (global.mothula_slot_reel_symbols[_reel_index] == reel_spin_result_symbols[i]) {
              reel_spin_result_seek[i] = false;
              reel_spin_index_seek[i] = _reel_index;
            }
          }

          if (reel_spin_index_seek[i] >= 0) {
            var _line_pos = reel_spin_index_seek[i] * 16;

            if (reel_pos[i] <= _line_pos || reel_pos[i] - reel_spin_speed[i] < 0) {
              audio_play_sound(stop_sounds[i], 1, false);

              reel_pos[i] = _line_pos;
              reel_spin[i] = false;
              reel_spin_index_seek[i] = -1;

              if (i <= 1) {
                alarm[i + 2] = reel_spin_stop_delay + irandom(4);
              }
            }
          }
        }

        if (!reel_spin[0] && !reel_spin[1] && !reel_spin[2]) {
          game_state = SLOT_STATE.WIN;
          state = ARCADE_STATE.GAME_OVER;

          audio_stop_sound(snd_slot_spin);

          win_sound = win_sounds[reel_spin_result];
          if (reel_spin_result != MOTHULA_SLOT_SYMBOL.NONE)
            audio_play_sound(win_sound, 1, false);

          win_amount = win_mul[reel_spin_result] * (bet + 1);
          rupees_add(win_amount, false);

          game_ready = false;
          alarm[4] = game_ready_delay;
        }

        break;
    }

    break;

  case ARCADE_STATE.GAME_OVER:
    break;

  case ARCADE_STATE.UNLOAD:
    audio_stop_sound(win_sound);
    break;
}

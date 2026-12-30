/// @description obj_chess_board Step Event

// Feather disable GM2064
var _msg_inst;
if (!db_started && input_check_pressed("item")) {
  switch (Status) {
    case CHESS_STATUS.PLAYING:
      _msg_inst = instance_create_layer(0, 0, "System", obj_dialogue_box_chess, { msg: text_get("chess.resign_question") });
      break;
    case CHESS_STATUS.GAME_OVER:
      _msg_inst = instance_create_layer(0, 0, "System", obj_dialogue_box_chess, { msg: text_get("chess.new_game_question") });
      break;
  }

  db_started = true;
}

if (db_started) {
  if (!instance_exists(global.db_inst)) {
    switch (global.db_exit_code) {
      case 0:
        with (obj_link)
          link_update_state(LINK_STATE.VIDEO_GAME);
        break;

      case 1:
        instance_destroy(self);
        break;

      case 2:
        with (obj_link)
          link_update_state(LINK_STATE.VIDEO_GAME);
        chess_board_reset();
        break;
    }

    db_started = false;
  } else {
    exit;
  }
}

if (Status == CHESS_STATUS.PLAYING) {
  move_type = MOVE_TYPES.NONE;

  switch (global.chess_player) {
    case PLAYER.HUMAN:
      chess_step_human();
      break;

    case PLAYER.AI:
      chess_step_ai();
      break;
  }

  chess_verify_checks();

  if (move_type != MOVE_TYPES.NONE) {
    if (Status == CHESS_STATUS.GAME_OVER) {
      audio_play_sound(snd_chess_checkmate, 1, false);
    } else if (move_type == MOVE_TYPES.CAPTURE) {
      audio_play_sound(snd_chess_capture, 1, false);
    } else {
      if (check_king[0] || check_king[1]) {
        audio_play_sound(snd_chess_check, 1, false);
      } else {
        audio_play_sound(snd_chess_move, 1, false);
      }
    }
  }
}

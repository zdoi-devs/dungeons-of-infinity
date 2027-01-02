/// @description obj_chess_board Create Event - Chess game against the chess player

with (obj_link) {
  link_update_state(LINK_STATE.VIDEO_GAME);
}

stockfish_process = 0;
stockfish_str_win = text_get("chess.win");
stockfish_str_lose = text_get("chess.lose");
stockfish_str_draw = text_get("chess.draw");
stockfish_str_start = text_get("chess.start");

allow_ai_move = true;

db_started = false;

chess_board_reset("");

ai_window_w = sprite_width + 26;
ai_window_x = x + ((sprite_width - ai_window_w) / 2);
ai_window_y = y - 36;

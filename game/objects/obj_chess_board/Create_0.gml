/// @description obj_chess_board Create Event - Chess game against the chess player

with (obj_link) {
  link_update_state(LINK_STATE.VIDEO_GAME);
}

stockfish_process = 0;
stockfish_str_win = "Checkmate! Good game!";
stockfish_str_lose = "You are a chess master!";
stockfish_str_draw = "It's a draw! Good Game!";
stockfish_str_start = "Your move. Good luck!";

allow_ai_move = true;

db_started = false;

chess_board_reset("");

ai_window_w = sprite_width + 26;
ai_window_x = x + ((sprite_width - ai_window_w) / 2);
ai_window_y = y - 36;

/// @description obj_chess_board Alarm 1 Event - Finish the turn

if (instance_exists(obj_promote_piece)) {
  // Wait player choose promote piece
  alarm[1] = 1;
  exit;
}

check_king = [false, false]; // Reset check king after every move

if (ai[global.current_player == 1]) {
  stockfish_process = process_execute_async("Stockfish.exe");
  do {} until (proc_id_exists(stockfish_process));
  alarm[0] = 30; // Call AI code when AI turn
}

global.current_player *= -1; // Change player after played

is_checkmate(); // check is checkmate(win white,win black,DRAW)

check(); // check

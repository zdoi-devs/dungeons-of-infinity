/// @description obj_chess_board Async Dialog Event

if (async_load[? "id"] == msg_fen) {
  if (ds_map_find_value(async_load, "status")) {
    if (ds_map_find_value(async_load, "result") != "") {
      var __r = ds_map_find_value(async_load, "result");
      if (__r != fen_arr[fen_index]) { // Check if user enter new FEN Code and not equal global.board Now
        chess_fen_to_board(__r); // Change pieces based a new FEN code entered by user
        fen_index++; // Increase FEN_index
        array_push(fen_arr, chess_board_to_fen()); // Add element to FEN array
        array_push(moved_arr, [0, [], []]); // Add element to Moved array
        array_push(pgn_arr, ""); // Add element to PGN array
        pgn_chk = false; // False because FEN changed by user and can't generate PGN Code
        check_king = [false, false]; // Reset check king anr recheck again
        checkmate = ""; // Reset variable that used to know end game or not
        is_checkmate(); // Make sure if checkmate or not
        check(); // Make sure if check or not
      }
    }
  }
}

if (async_load[? "id"] == msg_pgn) {
  if (ds_map_find_value(async_load, "status")) {
    if (ds_map_find_value(async_load, "result") != "") {
      var __r = ds_map_find_value(async_load, "result");
      var __pgn_move = pgn_to_move(__r);
      if (array_length(__pgn_move) == 2) {
        var __t = chess_get_legal_moves(__pgn_move[0], false);
        if (chess_array_find(__t[0], __pgn_move[1]) || chess_array_find(__t[1], __pgn_move[1])) {
          chess_move_piece(__pgn_move[0], __pgn_move[1]);
        } else {
          show_message_async(text_get("chess.wrong_move"));
        }
      } else {
        show_message_async(text_get("chess.wrong_text"));
      }
    }
  }
}

/// @function chess_board_reset([_fen])
/// @desc Starts a new chess game, optionally from a saved position.
/// @self Id.Instance
/// @param {String} [_fen] Position in Forsyth-Edwards Notation, or "" for the normal setup
function chess_board_reset(_fen = "") {
  Status = CHESS_STATUS.PLAYING;
  stockfish_str = stockfish_str_start;
  selection_x = 4;
  selection_y = 6;
  from_square = [-1, -1];
  to_square = [-1, -1];
  half_move = 0;
  promote_piece = "";
  check_castle_king = [true, true, true, true, true, true]; // Used to know if you can castle king or not
  king_pos = [[4, 7], [4, 0]]; // Used to know King position
  check_king = [false, false]; // Used to know check for King or not
  moved_arr = []; // History all moved
  enpassent = []; // Used to know if have en passent or not
  array_can_move = []; // Used to know that moved can't captured
  array_can_capture = []; // Used to know that moved can captured
  piece_selected = []; // Used to save selected piece
  move_type = MOVE_TYPES.NONE;

  global.chess_player = PLAYER.HUMAN;

  for (var i = 0; i < 8; i++) {
    global.board[i] = [0, 0, 0, 0, 0, 0, 0, 0];
  }

  if (_fen != "") {
    chess_fen_to_board(_fen);
  } else {
    // Pawns
    for (var i = 0; i < 8; i++) {
      global.board[i][1] = CHESS_PAWN;
      global.board[i][6] = -CHESS_PAWN;
    }

    global.board[0][7] = -CHESS_ROOK;
    global.board[1][7] = -CHESS_KNIGHT;
    global.board[2][7] = -CHESS_BISHOP;
    global.board[3][7] = -CHESS_QUEEN;
    global.board[4][7] = -CHESS_KING;
    global.board[5][7] = -CHESS_BISHOP;
    global.board[6][7] = -CHESS_KNIGHT;
    global.board[7][7] = -CHESS_ROOK;

    global.board[0][0] = CHESS_ROOK;
    global.board[1][0] = CHESS_KNIGHT;
    global.board[2][0] = CHESS_BISHOP;
    global.board[3][0] = CHESS_QUEEN;
    global.board[4][0] = CHESS_KING;
    global.board[5][0] = CHESS_BISHOP;
    global.board[6][0] = CHESS_KNIGHT;
    global.board[7][0] = CHESS_ROOK;
  }
}

/// @function chess_move_piece([___piece_p], [___position])
/// @desc Plays a move, including castling, en passant and promotion, then passes the turn.
/// @self Id.Instance
/// @param {Array} [___piece_p] Board square of the piece, as [x, y]
/// @param {Array} [___position] Square to move to, as [x, y]
function chess_move_piece(___piece_p = [0, 0], ___position = [0, 0]) {
  from_square = ___piece_p;
  to_square = ___position;

  var __piece = global.board[___piece_p[0]][___piece_p[1]];
  var __type_piece = abs(__piece); // Used to know type piece

  half_move++;

  if (global.board[___position[0]][___position[1]] != 0) {
    half_move = 0; // Reset halfmove when captured
    if (abs(global.board[___position[0]][___position[1]]) == CHESS_KING) { // Kill king
      Status = CHESS_STATUS.GAME_OVER;
      stockfish_str = (global.chess_player == PLAYER.AI ? stockfish_str_win : stockfish_str_lose);
      exit;
    }
  }

  var __rookxold, __rookxnew;
  if (__type_piece == CHESS_KING) {
    // Change rook too if move is castle king
    if (check_castle_king[(__piece > 0)] && abs(___piece_p[0] - ___position[0]) == 2) {
      if (___position[0] == 2) {
        __rookxold = 0;
        __rookxnew = 3;
      } else {
        __rookxold = 7;
        __rookxnew = 5;
      }
      var __rook = global.board[__rookxold][___piece_p[1]];
      global.board[__rookxold][___piece_p[1]] = 0;
      global.board[__rookxnew][___piece_p[1]] = __rook;
    }
    king_pos[(__piece > 0)] = ___position; // Change King_pos to new position King
  } else {
    if (__type_piece == CHESS_PAWN) { // Remove en passent pawn
      if (chess_arrays_match([___position[0], ___piece_p[1]], enpassent)) {
        global.board[___position[0]][___piece_p[1]] = 0;
      }
    }
  }

  // Do move

  if (global.board[___position[0]][___position[1]] == 0) {
    move_type = MOVE_TYPES.NORMAL;
  } else {
    move_type = MOVE_TYPES.CAPTURE;
  }

  global.board[___piece_p[0]][___piece_p[1]] = 0;
  global.board[___position[0]][___position[1]] = __piece;

  array_push(moved_arr, [__piece, ___piece_p, ___position]); // add [piece,old position,new poisition] to moved_arr(history)

  enpassent = []; // Reset enpassent
  if (__type_piece == CHESS_PAWN) {
    half_move = 0;
    if (___position[1] == 0 || ___position[1] == 7) { // If promote pawn
      if (promote_piece != "") {
        global.board[___position[0]][___position[1]] = chess_promote_string_to_piece(promote_piece) * sign(__piece);
      } else { // Show board to user choose promote
        global.board[___position[0]][___position[1]] = CHESS_QUEEN * sign(__piece);
      }
    } else { // Enpassent when pawn move 2 steps
      if (abs(___position[1] - ___piece_p[1]) == 2) {
        enpassent = ___position;
      }
    }
  }
  promote_piece = "";

  for (var i = 0; i < 6; i++) { // Check from array "check_castle_king" if king and rook in the first position or not
    if (check_castle_king[i]) {
      if (global.board[(i < 2 ? 4 : (i < 4 ? 0 : 7))][7 - 7 * (i % 2)] != (i < 2 ? 6 : 2) * ((i % 2) == 1 ? 1 : -1)) {
        check_castle_king[i] = false;
      }
    }
  }

  if (global.chess_player == PLAYER.HUMAN) {
    allow_ai_move = false;
    alarm[0] = 45; // Add pause to AI before move
  }

  global.chess_player *= -1;
}

/// @function chess_get_legal_moves([___piece_p])
/// @desc Lists the moves of a piece that do not leave its own king in check.
/// @self Id.Instance
/// @param {Array} [___piece_p] Board square of the piece, as [x, y]
/// @return {Array} [moves to empty squares, captures]
function chess_get_legal_moves(___piece_p = [0, 0]) {
  var __t = chess_get_possible_moves(___piece_p); // Return all possible moves (__t[1]=moves captured,__t[0]=moves not captured)
  // Delete if not legal moves
  for (var i = array_length(__t[1]) - 1; i >= 0; i--) {
    if (!chess_validate_move(___piece_p, __t[1][i])) {
      array_delete(__t[1], i, 1);
    }
  }

  for (var i = array_length(__t[0]) - 1; i >= 0; i--) {
    if (!chess_validate_move(___piece_p, __t[0][i])) {
      array_delete(__t[0], i, 1);
    }
  }

  return [__t[0], __t[1]];
}

/// @function chess_validate_move(___piece_p, ___new_position)
/// @desc Tries a move on the board, then undoes it, to see whether the opponent could capture the king.
/// @self Id.Instance
/// @param {Array} ___piece_p Board square of the piece, as [x, y]
/// @param {Array} ___new_position Square to move to, as [x, y]
/// @return {Bool} True if the move is legal
function chess_validate_move(___piece_p, ___new_position) {
  // Returns false if enemy can respond by capturing your king
  var __piece = global.board[___piece_p[0]][___piece_p[1]];
  var __type_piece = abs(__piece);
  var __captured_en_passant = 0;
  // Make fake move to check
  // Copy whatever was at this position
  var __captured_piece = global.board[___new_position[0]][___new_position[1]];
  global.board[___piece_p[0]][___piece_p[1]] = 0;
  global.board[___new_position[0]][___new_position[1]] = __piece;
  // If the move is en passant, copy the captured piece
  if (__type_piece == CHESS_PAWN) {
    if (array_length(enpassent) > 0) {
      if (chess_arrays_match([___new_position[0], ___piece_p[1]], enpassent)) {
        __captured_en_passant = global.board[___new_position[0]][___piece_p[1]];
        global.board[___new_position[0]][___piece_p[1]] = 0;
      }
    }
  }

  global.board[___piece_p[0]][___piece_p[1]] = 0;
  global.board[___new_position[0]][___new_position[1]] = __piece;

  var __king_p = king_pos[(__piece > 0)];
  // If king is trying to castle through attacked position or through check
  if (__type_piece == CHESS_KING) {
    if (abs(___new_position[0] - ___piece_p[0]) == 2) {
      if (check_king[__piece > 0] || (chess_validate_move(___new_position, [(___new_position[0] + ___piece_p[1]) / 2, ___new_position[1]]) == false)) {
        // Undo fake move and return false
        global.board[___piece_p[0]][___piece_p[1]] = __piece;
        global.board[___new_position[0]][___new_position[1]] = __captured_piece;
        return false; // Not legal move
      }
    }
    __king_p = ___new_position; // change check position king to new position when type piece==king
  }
  if (global.board[__king_p[0]][__king_p[1]] == !CHESS_KING * sign(__piece)) {
    king_pos[(__piece > 0)] = chess_get_king_position(CHESS_KING * sign(__piece));
    __king_p = king_pos[(__piece > 0)];
  }
  // Check if king under attack after move piece
  var __chkpiece = sign(__piece) * -1;
  for (var j = 0; j < 8; j++) {
    for (var i = 0; i < 8; i++) {
      if (sign(global.board[i][j]) == __chkpiece) {
        if (chess_can_capture_king([i, j], __king_p)) {
          // Undo fake move and return false
          global.board[___piece_p[0]][___piece_p[1]] = __piece;
          global.board[___new_position[0]][___new_position[1]] = __captured_piece;
          if (__captured_en_passant != 0) {
            global.board[___new_position[0]][___piece_p[1]] = __captured_en_passant;
          }
          return false; // Not legal move
        }
      }
    }
  }

  // Undo fake move and return true
  global.board[___piece_p[0]][___piece_p[1]] = __piece;
  global.board[___new_position[0]][___new_position[1]] = __captured_piece;
  if (__captured_en_passant != 0) {
    global.board[___new_position[0]][___piece_p[1]] = __captured_en_passant;
  }
  return true; // Legal move
}

/// @function chess_verify_checks()
/// @desc Updates the check state of the player to move, and whether the game ended in checkmate or
/// stalemate.
/// @self Id.Instance
function chess_verify_checks() {
  check_king = [false, false]; // Reset check king after every move

  // Check from pieces opponent's if can be captured king
  var __king_p = king_pos[(global.chess_player == PLAYER.HUMAN)];

  if (global.board[__king_p[0]][__king_p[1]] == !CHESS_KING * global.chess_player) {
    king_pos[(global.chess_player == PLAYER.HUMAN)] = chess_get_king_position(CHESS_KING * global.chess_player);
    __king_p = king_pos[(global.chess_player == PLAYER.HUMAN)];
  }

  var _victory = false;
  var __chkpiece = global.chess_player * -1;
  for (var j = 0; j < 8; j++) {
    for (var i = 0; i < 8; i++) {
      if (sign(global.board[i][j]) == __chkpiece) {
        if (chess_can_capture_king([i, j], __king_p)) {
          check_king[global.chess_player == PLAYER.HUMAN] = true; // check_king=true when pieces opponent's can captured king
          _victory = true;
          break;
        }
      }
    }
    if (_victory)
      break;
  }

  // Check if can player have legal moves or not
  var _valid_moves = false;
  for (var j = 0; j < 8; j++) {
    for (var i = 0; i < 8; i++) {
      if (sign(global.board[i][j]) == global.chess_player) {
        var __t = chess_get_legal_moves([i, j]);
        if (array_length(__t[0]) > 0 || array_length(__t[1]) > 0) {
          _valid_moves = true;
          break;
        }
      }
    }
    if (_valid_moves)
      break;
  }

  // Count pieces. If there's 3 or less pieces, if one is a bishop or knight, it's so draw.
  if (_valid_moves) {
    var _piece_count = 0;
    for (var j = 0; j < 8; j++) {
      for (var i = 0; i < 8; i++) {
        if (global.board[i][j] != 0) {
          _piece_count++;
          if (_piece_count > 2)
            break;
        }
      }
      if (_piece_count > 2)
        break;
    }
    if (_piece_count == 2)
      _valid_moves = false;
  }

  if (_valid_moves) {
    if (check_king[1])
      stockfish_str = text_get("chess.check");
  } else {
    Status = CHESS_STATUS.GAME_OVER;
    if (check_king[1]) {
      stockfish_str = stockfish_str_win;
    } else if (check_king[0]) {
      stockfish_str = stockfish_str_lose;
    } else {
      stockfish_str = stockfish_str_draw;
    }
  }
}

/// @function chess_board_to_fen()
/// @desc Writes the current position in Forsyth-Edwards Notation, the format the chess engine reads.
/// @self Id.Instance
/// @return {String} The position
function chess_board_to_fen() {
  var __arr_ps = ["k", "q", "b", "n", "r", "p", "", "P", "R", "N", "B", "Q", "K"];
  var __fen = "";
  var __c = 0;
  for (var j = 7; j >= 0; j--) {
    for (var i = 0; i <= 7; i++) {
      if (global.board[i][j] == 0) {
        __c++;
      } else {
        if (__c > 0) {
          __fen += string(__c);
        }
        __fen += __arr_ps[6 + global.board[i][j]];
        __c = 0;
      }
      if (i == 7) {
        if (__c > 0) {
          __fen += string(__c);
          __c = 0;
        }
        if (j > 0) {
          __fen += "/";
        }
      }
    }
  }

  if (global.chess_player == PLAYER.HUMAN) {
    __fen += " w";
  } else {
    __fen += " b";
  }

  var __rights = "";
  if (check_castle_king[1]) {
    if (check_castle_king[5]) {
      __rights += "K";
    }
    if (check_castle_king[3]) {
      __rights += "Q";
    }
  }

  if (check_castle_king[0]) {
    if (check_castle_king[4]) {
      __rights += "k";
    }
    if (check_castle_king[2]) {
      __rights += "q";
    }
  }

  if (__rights == "") {
    __fen += " -";
  } else {
    __fen += " " + __rights;
  }

  if (array_length(enpassent) == 0) {
    __fen += " -";
  } else {
    __fen += " " + chr(97 + enpassent[0]) + string(enpassent[1] + 1);
  }

  __fen += " " + string(half_move) + " " + string(1 + floor(half_move / 2));

  return __fen;
}

/// @function chess_fen_to_board(___fen)
/// @desc Sets up the board from a position in Forsyth-Edwards Notation.
/// @self Id.Instance
/// @param {String} ___fen Position to load
function chess_fen_to_board(___fen) {
  var __castling = "-";
  var __enpassant = "-";
  var __fen_parts = chess_explode_string(" ", ___fen);
  var __size_arr = array_length(__fen_parts);
  if (__size_arr < 2) {
    return;
  }
  var __pieces = __fen_parts[0];
  var __turn = __fen_parts[1];
  if (__size_arr > 2) {
    __castling = __fen_parts[2];
  }
  if (__size_arr > 3) {
    __enpassant = __fen_parts[3];
  }
  if (__size_arr > 4) {
    half_move = real(__fen_parts[4]);
  }
  var __piece_rank = 7;
  var __piece_file = 0;
  var __chr = "";
  for (var i = 7; i >= 0; i--) {
    global.board[i] = [0, 0, 0, 0, 0, 0, 0, 0];
  }
  for (var i = 0; i < string_length(__pieces); i++) {
    __chr = string_char_at(__pieces, i + 1);
    switch (__chr) {
      case "8":
      case "7":
      case "6":
      case "5":
      case "4":
      case "3":
      case "2":
      case "1":
        __piece_file += real(__chr);
        break;
      case "/":
        __piece_file = 0;
        __piece_rank--;
        break;
      default:
        global.board[__piece_file][__piece_rank] = string_pos(__chr, "kqbnrp PRNBQK") - 7;
        __piece_file++;
        break;
    }
  }

  global.chess_player = (__turn == "w" ? PLAYER.HUMAN : PLAYER.AI);

  check_castle_king = array_create(6, false);
  if (string_pos("K", __castling)) {
    check_castle_king[5] = true;
    check_castle_king[1] = true;
  }
  if (string_pos("Q", __castling)) {
    check_castle_king[3] = true;
    check_castle_king[1] = true;
  }
  if (string_pos("k", __castling)) {
    check_castle_king[4] = true;
    check_castle_king[0] = true;
  }
  if (string_pos("q", __castling)) {
    check_castle_king[2] = true;
    check_castle_king[0] = true;
  }

  // Compute the en passant component of the hash
  if (__enpassant == "-") {
    enpassent = [];
  } else {
    enpassent = [string_ord_at(__enpassant, 1) - ord("a"), real(string_char_at(__enpassant, 2))];
  }
}

/// @function chess_get_possible_moves([___piece_p])
/// @desc Lists the moves of a piece without checking whether they expose the king.
/// @self Id.Instance
/// @param {Array} [___piece_p] Board square of the piece, as [x, y]
/// @return {Array} [moves to empty squares, captures]
function chess_get_possible_moves(___piece_p = [0, 0]) {
  var __move_arr, __capture_arr, __new_x, __new_y;
  var __piece = 0;
  __piece = global.board[___piece_p[0]][___piece_p[1]];
  switch (abs(__piece)) {
    case CHESS_KING:
      __move_arr = [];
      __capture_arr = [];
      //
      __new_x = 0;
      __new_y = 0;
      for (var i = -1; i <= 1; i++) {
        for (var j = -1; j <= 1; j++) {
          __new_x = ___piece_p[0] + i;
          __new_y = ___piece_p[1] + j;
          if ((i != 0 || j != 0) && chess_is_on_board(__new_x, __new_y)) {
            if (global.board[__new_x][__new_y] == 0) {
              array_push(__move_arr, [__new_x, __new_y]);
            } else {
              if (sign(global.board[__new_x][__new_y]) == sign(__piece) * -1) {
                array_push(__capture_arr, [__new_x, __new_y]);
              }
            }
          }
        }
      }
      if (check_castle_king[(__piece > 0)]) {
        for (var i = 0; i < 8; i += 7) {
          var __chk = true;
          if (check_castle_king[2 + real(__piece > 0) + 2 * real(i == 7)] && ___piece_p[0] == 4 && ___piece_p[1] == 7 - 7 * real(__piece > 0)) {
            for (var j = i + sign(___piece_p[0] - i); j != ___piece_p[0]; j += sign(___piece_p[0] - i)) {
              if (global.board[j][___piece_p[1]] != 0) {
                __chk = false;
                break;
              }
            }
            if (__chk) {
              array_push(__move_arr, [___piece_p[0] - 2 * sign(___piece_p[0] - i), ___piece_p[1]]);
            }
          }
        }
      }
      return [__move_arr, __capture_arr];
    case CHESS_ROOK:
      return chess_generate_moves(___piece_p, [[-1, 0], [1, 0], [0, -1], [0, 1]]);
    case CHESS_KNIGHT:
      __move_arr = [];
      __capture_arr = [];
      __new_x = 0;
      __new_y = 0;
      var __arr = [-2, -1, 1, 2];
      for (var i = 0; i < 4; i++) {
        for (var j = 0; j < 4; j++) {
          if (abs(__arr[i]) != abs(__arr[j])) {
            __new_x = ___piece_p[0] + __arr[i];
            __new_y = ___piece_p[1] + __arr[j];
            if (chess_is_on_board(__new_x, __new_y)) {
              if (global.board[__new_x][__new_y] == 0) {
                array_push(__move_arr, [__new_x, __new_y]);
              } else {
                if (sign(global.board[__new_x][__new_y]) == sign(__piece) * -1) {
                  array_push(__capture_arr, [__new_x, __new_y]);
                }
              }
            }
          }
        }
      }
      return [__move_arr, __capture_arr];
    case CHESS_QUEEN:
      return chess_generate_moves(___piece_p, [[-1, 0], [1, 0], [0, -1], [0, 1], [-1, -1], [1, 1], [1, -1], [-1, 1]]);
    case CHESS_BISHOP:
      return chess_generate_moves(___piece_p, [[-1, -1], [1, 1], [1, -1], [-1, 1]]);
    default:
      __move_arr = [];
      __capture_arr = [];
      __new_y = ___piece_p[1] + __piece;
      if (chess_is_on_board(___piece_p[0], __new_y) && global.board[___piece_p[0]][__new_y] == 0) {
        array_push(__move_arr, [___piece_p[0], __new_y]);
        if (___piece_p[1] == ((__piece < 0) ? 6 : 1)) {
          __new_y += __piece;
          if (global.board[___piece_p[0]][__new_y] == 0) {
            array_push(__move_arr, [___piece_p[0], __new_y]);
          }
        }
      }
      __new_y = ___piece_p[1] + __piece;
      for (var i = -1; i <= 1; i += 2) {
        if (chess_is_on_board(___piece_p[0] + i, __new_y)) {
          if (sign(global.board[___piece_p[0] + i][__new_y]) == sign(__piece) * -1) {
            array_push(__capture_arr, [___piece_p[0] + i, __new_y]);
          } else {
            if (array_length(enpassent) > 0) {
              if (chess_arrays_match(enpassent, [___piece_p[0] + i, ___piece_p[1]])) {
                array_push(__capture_arr, [___piece_p[0] + i, __new_y]);
              }
            }
          }
        }
      }
      return [__move_arr, __capture_arr];
  }
}

/// @function chess_step_human()
/// @desc Moves the cursor and the pieces of the player.
/// @self Id.Instance
function chess_step_human() {
  if (input_check_pressed("left")) {
    selection_x--;
    if (selection_x < 0)
      selection_x += 8;
  }
  if (input_check_pressed("right")) {
    selection_x = (selection_x + 1) mod 8;
  }
  if (input_check_pressed("up")) {
    selection_y--;
    if (selection_y < 0)
      selection_y += 8;
  }
  if (input_check_pressed("down")) {
    selection_y = (selection_y + 1) mod 8;
  }

  if (input_check_pressed("action") || input_check_pressed("sword")) {
    var _board_grid_y = 7 - selection_y;

    if (sign(global.board[selection_x][_board_grid_y]) == global.chess_player && !chess_arrays_match(piece_selected, [selection_x, _board_grid_y])) {
      var __t = chess_get_legal_moves([selection_x, _board_grid_y]);
      array_can_move = __t[0];
      array_can_capture = __t[1];
      piece_selected = [selection_x, _board_grid_y];
      exit;
    }
    if (chess_array_find(array_can_move, [selection_x, _board_grid_y]) || chess_array_find(array_can_capture, [selection_x, _board_grid_y])) {
      chess_move_piece(piece_selected, [selection_x, _board_grid_y]);
      stockfish_str = "";
    } else {
      audio_play_sound(snd_chess_notify, 1, false);
    }

    array_can_move = [];
    array_can_capture = [];
    piece_selected = [];
  }
}

/// @function chess_step_ai()
/// @desc Makes the computer pick and play its move.
/// @self Id.Instance
function chess_step_ai() {
  if (!allow_ai_move)
    exit;

  var _best_move_str_pos;
  do {
    stockfish_process = process_execute_async(GAME_DIR_DATA + "sf.exe");

    do {} until (proc_id_exists(stockfish_process));

    fen_before_ai_move = chess_board_to_fen();

    if (half_move <= 9)
      var _depth_str = string(irandom_range(5, 8)); // Stronger for first few opening moves
    else
      _depth_str = string(irandom_range(2, 5));

    executed_process_write_to_standard_input(stockfish_process, "position fen " + fen_before_ai_move + "\ngo depth " + _depth_str + "\n");

    do {
      ai_output = executed_process_read_from_standard_output(stockfish_process);
      _best_move_str_pos = string_pos("bestmove", ai_output);
    } until (_best_move_str_pos != 0);

    ai_output = string_copy(ai_output, _best_move_str_pos, 100);

    free_executed_process_standard_input(stockfish_process);
    free_executed_process_standard_output(stockfish_process);

    proc_id_kill(stockfish_process);
    do {} until (!proc_id_exists(stockfish_process));
  } until (string_pos("sf", ai_output) == 0 && _best_move_str_pos != 0); // Sometimes SF doesn't understand the command and spits out the greeting message, if so restart process and try again

  var _str_start_x = 10;

  var _move_str1 = string_copy(ai_output, _str_start_x, 1);
  var _move_str2 = string_copy(ai_output, _str_start_x + 1, 1);
  var _move_str3 = string_copy(ai_output, _str_start_x + 2, 1);
  var _move_str4 = string_copy(ai_output, _str_start_x + 3, 1);

  promote_piece = string_copy(ai_output, _str_start_x + 4, 1);
  if (promote_piece == "b" || promote_piece == "r")
    promote_piece = "q"; // Sometimes it picks a rook, might as well pick a queen

  chess_move_start = [ord(_move_str1) - 97, ord(_move_str2) - 49];
  chess_move_end = [ord(_move_str3) - 97, ord(_move_str4) - 49];

  chess_move_piece(chess_move_start, chess_move_end);
}

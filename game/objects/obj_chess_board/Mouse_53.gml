/// @description obj_chess_board Global Left Pressed Event

// Play when not end game

if (checkmate == "") {
  var _yst = room_height / 2 + 240 - isblackdown * 560;
  var _xst = room_width / 2 - 320 + isblackdown * 560;
  var _x = 0;
  var _y = 0;
  for (var j = 0; j < 8; j++) {
    for (var i = 0; i < 8; i++) {
      _x = _xst + i * (isblackdown ? -80 : 80);
      _y = _yst - j * (isblackdown ? -80 : 80);
      if (point_in_rectangle(mouse_x, mouse_y, _x, _y, _x + 80, _y + 80)) {
        if (sign(global.board[i][j]) == global.current_player && !chess_arrays_match(piece_selected, [i, j])) {
          var __t = chess_get_legal_moves([i, j], false);
          array_can_move = __t[0];
          array_can_capture = __t[1];
          piece_selected = [i, j];
          exit;
        }
        if (chess_array_find(array_can_move, [i, j]) || chess_array_find(array_can_capture, [i, j])) {
          chess_move_piece(piece_selected, [i, j]);
        }
        array_can_move = [];
        array_can_capture = [];
        piece_selected = [];
      }
    }
  }
}
// Show PGN Code
_x = room_width / 2;
_y = room_height / 2 + 440;
if (point_in_rectangle(mouse_x, mouse_y, _x - 50, _y - 50, _x + 50, _y + 50)) { // Show PGN
  array_can_move = []; // Reset when selected piece
  array_can_capture = []; // Reset when selected piece
  piece_selected = []; // Reset when selected piece
  if (pgn_chk) { // Check from variable if user enter FEN code or not
    var __str = "";
    for (var i = 0; i < fen_index; i++) {
      if (i % 2 == 0) {
        __str += string(1 + i / 2) + ". ";
      }
      __str += pgn_arr[i] + " ";
    }
    clipboard_set_text(__str); // Copy PGN Code
    show_message_async(__str); // Show PGN Code
  } else {
    show_message_async(text_get("chess.pgn_unavailable"));
  }
}

_x = room_width / 2 - 120;
if (point_in_rectangle(mouse_x, mouse_y, _x - 50, _y - 50, _x + 50, _y + 50)) { // Show FEN Code
  array_can_move = []; // Reset when selected piece
  array_can_capture = []; // Reset when selected piece
  piece_selected = []; // Reset when selected piece
  clipboard_set_text(fen_arr[fen_index]); // Copy FEN Code
  show_message_async(fen_arr[fen_index]); // Show FEN Code
}

_x = room_width / 2 - 240;
if (point_in_rectangle(mouse_x, mouse_y, _x - 50, _y - 50, _x + 50, _y + 50)) { // Enter FEN
  array_can_move = []; // Reset when selected piece
  array_can_capture = []; // Reset when selected piece
  piece_selected = []; // Reset when selected piece
  msg_fen = get_string_async(text_get("chess.enter_fen"), fen_arr[fen_index]); // Show dialog to enter FEN Code
}

// Back Move
if (fen_index > 0) {
  _x = room_width / 2 + 120;
  if (point_in_rectangle(mouse_x, mouse_y, _x - 50, _y - 50, _x + 50, _y + 50)) {
    array_can_move = []; // Reset when selected piece
    array_can_capture = []; // Reset when selected piece
    piece_selected = []; // Reset when selected piece
    fen_index--;
    chess_fen_to_board(fen_arr[fen_index]); // Decrease FEN_index and generate board based FEN Code
    check_king = [false, false]; // Reset check king
    checkmate = ""; // Reset checkmate
    is_checkmate(); // Make sure from sheckmate
    check(); // Make sure if check king or not
  }
}
// Forward Move
if (fen_index < array_length(fen_arr) - 1) {
  _x = room_width / 2 + 240;
  if (point_in_rectangle(mouse_x, mouse_y, _x - 50, _y - 50, _x + 50, _y + 50)) { // Show PGN
    array_can_move = []; // Reset when selected piece
    array_can_capture = []; // Reset when selected piece
    piece_selected = []; // Reset when selected piece
    fen_index++;
    chess_fen_to_board(fen_arr[fen_index]); // Increase FEN_index and generate board based FEN Code
    check_king = [false, false]; // Reset check king
    checkmate = ""; // Reset checkmate
    is_checkmate(); // Make sure from sheckmate
    check(); // Make sure if check king or not
  }
}
_y = room_height / 2 + 560;
// Enter PGN
_x = room_width / 2;
if (point_in_rectangle(mouse_x, mouse_y, _x - 50, _y - 50, _x + 50, _y + 50)) { // Show PGN
  array_can_move = []; // Reset when selected piece
  array_can_capture = []; // Reset when selected piece
  piece_selected = []; // Reset when selected piece
  msg_pgn = get_string_async(text_get("chess.enter_pgn"), ""); // Show dialog to enter PGN Code
}
// Play AI
_x = room_width / 2 - 120;
if (point_in_rectangle(mouse_x, mouse_y, _x - 50, _y - 50, _x + 50, _y + 50)) { // Show PGN
  array_can_move = []; // Reset when selected piece
  array_can_capture = []; // Reset when selected piece
  piece_selected = []; // Reset when selected piece
  alarm[0] = 1;
}
// Restart game
_x = room_width / 2 - 240;
if (point_in_rectangle(mouse_x, mouse_y, _x - 50, _y - 50, _x + 50, _y + 50)) { // Show PGN
  game_restart();
}

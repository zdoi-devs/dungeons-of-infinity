/// @function chess_is_on_board(_x, _y)
/// @desc Checks whether a square is on the board.
/// @param {Real} _x Column, from 0 to 7
/// @param {Real} _y Row, from 0 to 7
/// @return {Bool} True if the square exists
function chess_is_on_board(_x, _y) {
  return _x >= 0 && _x <= 7 && _y >= 0 && _y <= 7;
}

/// @function chess_get_king_position(_piece)
/// @desc Finds a king on the board.
/// @param {Real} _piece Chess piece value; negative for the other color
/// @return {Array} Its square as [x, y]
function chess_get_king_position(_piece) {
  ///used to return king position

  for (var j = 0; j < 8; j++) {
    for (var i = 0; i < 8; i++) {
      if (global.board[i][j] == _piece) {
        return [i, j];
      }
    }
  }
}

/// @function chess_promote_string_to_piece(_piece)
/// @desc Converts the promotion letter of a move into a piece.
/// @param {String} _piece Letter of the piece ("n", "b", "r" or "q")
/// @return {Real} Piece value; a queen when the letter is unknown
function chess_promote_string_to_piece(_piece) {
  switch (string_lower(_piece)) {
    case "n":
      return CHESS_KNIGHT;
    case "b":
      return CHESS_BISHOP;
    case "r":
      return CHESS_ROOK;
    default:
      return CHESS_QUEEN;
  }
}

/// @function chess_generate_moves([___piece_p], [___offsets])
/// @desc Lists the moves of a piece that slides in straight lines.
/// @param {Array} [___piece_p] Board square of the piece, as [x, y]
/// @param {Array} [___offsets] Directions the piece can slide in, as a list of [x, y] steps
/// @return {Array} [moves to empty squares, captures]
function chess_generate_moves(___piece_p = [0, 0], ___offsets = [[0, 0]]) {
  var __move_arr = [];
  var __capture_arr = [];
  var __new_x = 0;
  var __new_y = 0;
  for (var i = 0; i < array_length(___offsets); i++) {
    __new_x = ___piece_p[0] + ___offsets[i][0];
    __new_y = ___piece_p[1] + ___offsets[i][1];
    while (chess_is_on_board(__new_x, __new_y) && global.board[__new_x][__new_y] == 0) {
      array_push(__move_arr, [__new_x, __new_y]);
      __new_x += ___offsets[i][0];
      __new_y += ___offsets[i][1];
    }
    if (chess_is_on_board(__new_x, __new_y)) {
      if (sign(global.board[__new_x][__new_y]) != sign(global.board[___piece_p[0]][___piece_p[1]])) {
        array_push(__capture_arr, [__new_x, __new_y]);
      }
    }
  }
  return [__move_arr, __capture_arr];
}

/// @function chess_generate_capture_moves([___piece_p], [___offsets], [___king_p])
/// @desc Checks whether a sliding piece can reach the king.
/// @param {Array} [___piece_p] Board square of the piece, as [x, y]
/// @param {Array} [___offsets] Directions the piece can slide in, as a list of [x, y] steps
/// @param {Array} [___king_p] Board square of the king, as [x, y]
/// @return {Bool} True if the king can be captured
function chess_generate_capture_moves(___piece_p = [0, 0], ___offsets = [[0, 0]], ___king_p = [0, 0]) {
  var __new_x = 0;
  var __new_y = 0;
  for (var i = 0; i < array_length(___offsets); i++) {
    __new_x = ___piece_p[0] + ___offsets[i][0];
    __new_y = ___piece_p[1] + ___offsets[i][1];
    while (chess_is_on_board(__new_x, __new_y) && global.board[__new_x][__new_y] == 0) {
      __new_x += ___offsets[i][0];
      __new_y += ___offsets[i][1];
    }
    if (chess_is_on_board(__new_x, __new_y)) {
      if (__new_x == ___king_p[0] && __new_y == ___king_p[1]) {
        return true;
      }
    }
  }
  return false;
}

/// @function chess_can_capture_king([___piece_p], [___king_p])
/// @desc Checks whether a piece attacks the king.
/// @param {Array} [___piece_p] Board square of the piece, as [x, y]
/// @param {Array} [___king_p] Board square of the king, as [x, y]
/// @return {Bool} True if the king can be captured
function chess_can_capture_king(___piece_p = [0, 0], ___king_p = [0, 0]) {
  var __piece = global.board[___piece_p[0]][___piece_p[1]];
  switch (abs(__piece)) {
    case CHESS_KING:
      if (chess_arrays_match(___piece_p, ___king_p)) {
        return false;
      }
      for (var i = -1; i <= 1; i++) {
        for (var j = -1; j <= 1; j++) {
          if (___piece_p[0] + i == ___king_p[0] && ___piece_p[1] + j == ___king_p[1]) {
            return true;
          }
        }
      }
      return false;
    case CHESS_ROOK:
      return chess_generate_capture_moves(___piece_p, [[-1, 0], [1, 0], [0, -1], [0, 1]], ___king_p);
    case CHESS_KNIGHT:
      var __arr = [-2, -1, 1, 2];
      for (var i = 0; i < 4; i++) {
        for (var j = 0; j < 4; j++) {
          if (abs(__arr[i]) != abs(__arr[j])) {
            if (___piece_p[0] + __arr[i] == ___king_p[0] && ___piece_p[1] + __arr[j] == ___king_p[1]) {
              return true;
            }
          }
        }
      }
      return false;
    case CHESS_QUEEN:
      return chess_generate_capture_moves(___piece_p, [[-1, 0], [1, 0], [0, -1], [0, 1], [-1, -1], [1, 1], [1, -1], [-1, 1]], ___king_p);
    case CHESS_BISHOP:
      return chess_generate_capture_moves(___piece_p, [[-1, -1], [1, 1], [1, -1], [-1, 1]], ___king_p);
    default:
      if (___piece_p[1] + __piece == ___king_p[1]) {
        for (var i = -1; i <= 1; i += 2) {
          if (___piece_p[0] + i == ___king_p[0]) {
            return true;
          }
        }
      }
      return false;
  }
}

/// @function chess_array_find([___arr], [___value])
/// @desc Checks whether a list contains a square.
/// @param {Array} [___arr] List of [x, y] squares
/// @param {Array} [___value] Square to look for
/// @return {Bool} True if the square is in the list
function chess_array_find(___arr = [[-1, -1]], ___value = [-1, -1]) {
  var __ss = array_length(___arr);
  for (var i = 0; i < __ss; i++) {
    if (chess_arrays_match(___arr[i], ___value)) {
      return true;
    }
  }
  return false;
}

/// @function chess_arrays_match([___arr0], [___arr1])
/// @desc Checks whether two arrays hold the same values.
/// @param {Array} [___arr0] First array
/// @param {Array} [___arr1] Second array
/// @return {Bool} True if they match
function chess_arrays_match(___arr0 = [-1, -1], ___arr1 = [-1, -1]) { // array_equals not working fine in html5 version IDE v2022.6.1.26
  if (array_length(___arr0) == 2 && array_length(___arr1) == 2) {
    return ___arr0[0] == ___arr1[0] && ___arr0[1] == ___arr1[1];
  } else {
    if (array_length(___arr0) != array_length(___arr1)) {
      return false;
    } else {
      return array_equals(___arr0, ___arr1);
    }
  }
}

/// @function chess_explode_string(_del, _str)
/// @desc Splits a string at every separator.
/// @param {String} _del Separator
/// @param {String} _str Text to work on
/// @return {Array} The parts
function chess_explode_string(_del, _str) { // From gmlscripts.com
  var _arr = [];
  var _remaining = _str + _del;
  var _len = string_length(_del);
  var _ind = 0;
  if (string_count(_del, _str) > 0) {
    repeat (string_count(_del, _remaining)) {
      var _pos = string_pos(_del, _remaining) - 1;
      if (string_copy(_remaining, 1, _pos) != "") {
        _arr[_ind] = string_copy(_remaining, 1, _pos);
        _remaining = string_delete(_remaining, 1, _pos + _len);
        _ind++;
      }
    }
  } else {
    if (_str != "") {
      _arr[0] = _str;
    }
  }
  return _arr;
}

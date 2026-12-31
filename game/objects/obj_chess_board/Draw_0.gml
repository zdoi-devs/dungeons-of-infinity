/// @description obj_chess_board Draw Event

draw_set_alpha(0.5);
draw_set_color(c_black);
draw_rectangle(obj_camera.X, obj_camera.Y, obj_camera.X + CAM_W - 1, obj_camera.Y + CAM_H - 1, false);
draw_set_alpha(1);
draw_set_color(c_white);

draw_self();

var _piece_start_x = x + 5;
var _piece_start_y = y + 117;

// Draw board
for (var j = 0; j < 8; j++) {
  for (var i = 0; i < 8; i++) {
    var _piece_x = _piece_start_x + (i * 16);
    var _piece_y = _piece_start_y + (j * -16);

    if (from_square[0] == i && from_square[1] == j) {
      draw_sprite(spr_chess_move_square, 0, _piece_x - 1, _piece_y - 1);
    }
    if (to_square[0] == i && to_square[1] == j) {
      draw_sprite(spr_chess_move_square, 0, _piece_x - 1, _piece_y - 1);
    }

    if (global.board[i][j] != 0) {
      draw_sprite(spr_chess_piece, 6 + global.board[i][j], _piece_x, _piece_y);
    }
  }
}

if (Status == CHESS_STATUS.PLAYING && global.chess_player == PLAYER.HUMAN) {
  draw_set_color(c_white);
  draw_sprite_stretched(spr_chess_selection, 0, x + 4 + (selection_x * 16), y + 4 + (selection_y * 16), 16, 16);

  if (array_length(piece_selected) > 0) {
    draw_sprite_stretched(spr_chess_selected, 0, x + 4 + (piece_selected[0] * 16), y + 4 + ((7 - piece_selected[1]) * 16), 16, 16);
  }
}

draw_sprite_stretched(spr_hud_window_dialogue_box, 0, ai_window_x, ai_window_y, ai_window_w, 32);
draw_sprite(spr_chess_ai_icon, 0, ai_window_x + 8, ai_window_y + 8);
draw_set_font(global.font_blue);
draw_set_halign(fa_left);
draw_text(ai_window_x + 28, ai_window_y + 10, stockfish_str);

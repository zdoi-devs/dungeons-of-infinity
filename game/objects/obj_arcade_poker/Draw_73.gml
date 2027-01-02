/// @description obj_arcade_poker Draw End Event

if (state == ARCADE_STATE.UN_USED)
  exit;

// First copy the game surface on the arcade VP, then switch surface to arcade VP to draw anything that's an over-lay.

surface_copy_part(global.arcade_vp_surface, 0, 0, game_surface, 0, 0, cam_w, cam_h);

surface_set_target(global.arcade_vp_surface);

draw_set_font(global.arcade_font);
draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_center);

draw_set_color(#B00000);
var _rec_x1 = 69 + (bet * 26);
draw_rectangle(_rec_x1, 2, _rec_x1 + 22, 57, false);

if (current_hand > POKER_HAND.NOTHING) {
  // Current hand odds highlight
  draw_set_halign(fa_left);
  var _y_pos = 51 - ((current_hand - 1) * 6);
  draw_rectangle(5, _y_pos, 68, _y_pos + 6, false);
}

draw_set_color(c_white);

draw_set_halign(fa_right);
draw_set_font(global.font_small);
for (var _mul = 0; _mul < 5; _mul++) {
  for (var i = 0; i < 9; i++) {
    draw_text(91 + (_mul * 26), 4 + (i * 6), string(win_mul[9 - i] * (_mul + 1)));
  }
}
draw_set_halign(fa_left);
for (var i = 0; i < 9; i++) {
  draw_text(6, 4 + (i * 6), string_upper(poker_hand_string(9 - i)));
}

draw_set_font(global.arcade_font);
draw_set_halign(fa_left);
draw_text(5, cam_h - 13, text_get("arcade.balance", [global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount]));

var _button1_x = 88;
var _buttons_y = 135;
draw_sprite(spr_poker_button_bet, 0, _button1_x, _buttons_y);
draw_set_font(global.font_small);
draw_set_color(c_black);
draw_text(_button1_x + 19, _buttons_y + 3, string(bet + 1));
draw_set_color(c_white);

var _button2_x = 125;
draw_sprite(spr_poker_button_deal, 0, _button2_x, _buttons_y);

var _button3_x = 162;
draw_sprite(spr_poker_button_hold, 0, _button3_x, _buttons_y);

var _card_x = 10;
var _card_y = 80;

for (var i = 0; i < 5; i++) {
  if (hand[i] > -1)
    draw_sprite(spr_poker_cards, hand[i], _card_x + (i * 37), _card_y);
}

switch (state) {
  case ARCADE_STATE.UN_USED:
    break;

  case ARCADE_STATE.RESET:
    break;

  case ARCADE_STATE.ATTRACT_SCREEN:

    draw_set_font(global.arcade_font2);
    draw_set_halign(fa_center);
    draw_text(cam_w_2, cam_h_2 - 13, text_get("arcade.poker.title"));

    break;

  case ARCADE_STATE.GAME_START_INIT:

    break;

  case ARCADE_STATE.GAME_STARTED:

    switch (game_state) {
      case POKER_STATE.IDLE:

        break;
      case POKER_STATE.DEAL1:

        break;

      case POKER_STATE.HOLD:

        if (current_hand > POKER_HAND.NOTHING) {
          // Current hand string
          draw_set_font(global.arcade_font);
          draw_set_halign(fa_center);
          draw_text(cam_w_2, 63, string_upper(current_hand_str));
        }
        draw_set_font(global.font_small);
        draw_set_halign(fa_left);
        for (var i = 0; i < 5; i++) {
          if (held_cards[i])
            draw_text(19 + (i * 37), 72, text_get("arcade.poker.held"));
        }

        var _arrow_x = 22 + (hold_pos * 37);
        var _arrow_y = 126;
        draw_sprite(spr_poker_arrow, 0, _arrow_x, _arrow_y);
        break;

      case POKER_STATE.DEAL2:

        break;

      case POKER_STATE.WIN:

        break;
    }

    break;

  case ARCADE_STATE.GAME_OVER:
    if (game_state == POKER_STATE.WIN) {
      draw_set_font(global.arcade_font);
      draw_set_halign(fa_center);
      draw_text(cam_w_2, 63, win_amount > 0 ? text_get("arcade.poker.win", [string_upper(current_hand_str), win_amount]) : text_get("arcade.game_over"));
    }
    break;
}

surface_reset_target();

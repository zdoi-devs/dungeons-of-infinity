/// @description obj_arcade_mothula Draw End Event

if (state == ARCADE_STATE.UN_USED)
  exit;

// First copy the game surface on the arcade VP, then switch surface to arcade VP to draw anything that's an over-lay.

surface_copy_part(global.arcade_vp_surface, 0, 0, game_surface, 0, 0, cam_w, cam_h);

surface_set_target(global.arcade_vp_surface);

draw_set_font(global.arcade_font);
draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_center);

draw_set_font(global.arcade_font);
draw_set_halign(fa_left);
draw_text(5, cam_h - 13, text_get("arcade.balance", [global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount]));

var _button1_x = 132;
var _buttons_y = 135;
draw_sprite(spr_poker_button_bet, 0, _button1_x, _buttons_y);
draw_set_font(global.font_small);
draw_set_color(c_black);
draw_text(_button1_x + 19, _buttons_y + 3, string(bet + 1));
draw_set_color(c_white);

var _button2_x = 162;
draw_sprite(spr_poker_button_spin, 0, _button2_x, _buttons_y);

switch (state) {
  case ARCADE_STATE.UN_USED:
    break;

  case ARCADE_STATE.RESET:
    break;

  case ARCADE_STATE.ATTRACT_SCREEN:
    draw_set_font(global.arcade_font2);
    draw_set_halign(fa_center);
    draw_set_color(c_white);
    draw_text(cam_w_2, 36, text_get("arcade.mothula.title"));

    break;

  case ARCADE_STATE.GAME_START_INIT:
    break;

  case ARCADE_STATE.GAME_STARTED:
    switch (game_state) {
      case SLOT_STATE.SPIN:
        draw_set_font(global.arcade_font);
        draw_set_halign(fa_center);
        draw_text(cam_w_2, 40, text_get("arcade.mothula.good_luck"));
        break;
    }

    break;

  case ARCADE_STATE.GAME_OVER:
    if (game_state == SLOT_STATE.WIN) {
      draw_set_font(global.arcade_font);
      draw_set_halign(fa_center);
      draw_text(cam_w_2, 40, win_amount > 0 ? text_get("arcade.mothula.win", [win_amount]) : text_get("arcade.game_over"));
    }
    break;
}

// Reels
for (var i = 0; i < 3; i++) {
  draw_sprite_part(global.mothula_slot_reel_sprite, 0, 0, reel_pos[i], 48, 64, reel_pos_x_symbols[i], reel_pos_y_symbols);

  var _2nd_reel_offset = reel_pos[i] - global.mothula_slot_reel_h + 64;

  if (_2nd_reel_offset > 0) {
    draw_sprite_part(global.mothula_slot_reel_sprite, 0, 0, 0, 48, _2nd_reel_offset, reel_pos_x_symbols[i], reel_pos_y_symbols + 64 - _2nd_reel_offset);
  }
}

// Reel shading
draw_sprite_stretched(spr_arcade_mothula_reel_shading, 0, reel_pos_x_symbols[0], reel_pos_y_symbols, 48, 12);
draw_sprite_stretched(spr_arcade_mothula_reel_shading, 0, reel_pos_x_symbols[1], reel_pos_y_symbols, 48, 12);
draw_sprite_stretched(spr_arcade_mothula_reel_shading, 0, reel_pos_x_symbols[2], reel_pos_y_symbols, 48, 12);

draw_sprite_stretched(spr_arcade_mothula_reel_shading_flipped, 0, reel_pos_x_symbols[0], 112, 48, 12);
draw_sprite_stretched(spr_arcade_mothula_reel_shading_flipped, 0, reel_pos_x_symbols[1], 112, 48, 12);
draw_sprite_stretched(spr_arcade_mothula_reel_shading_flipped, 0, reel_pos_x_symbols[2], 112, 48, 12);

surface_reset_target();

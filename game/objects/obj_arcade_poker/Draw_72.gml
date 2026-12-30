/// @description obj_arcade_poker Draw Begin Event

if (state == ARCADE_STATE.UN_USED)
  exit;

surface_set_target(game_surface);
draw_set_color(#1C31CC);
draw_rectangle(0, 0, cam_w, cam_h, false);
for (var _card_index = 0; _card_index < 5; _card_index++) {
  draw_sprite(spr_poker_card_back, 0, 10 + (_card_index * 37), 80);
}

draw_set_color(#FFFFFF);
surface_reset_target();

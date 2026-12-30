/// @description obj_arcade_mothula Draw Begin Event

if (state == ARCADE_STATE.UN_USED)
  exit;

// BG
surface_set_target(game_surface);
draw_set_color(#066ab5);
draw_rectangle(0, 0, cam_w, cam_h, false);

// Icons
draw_set_font(global.arcade_font);
draw_set_color(c_white);
draw_set_halign(fa_left);

// Cherry
draw_sprite_stretched(spr_arcade_mothula_icon_cherry, 0, 16, 7, 33, 9);
draw_text(50, 8, string(win_mul[1]) + "x");

// Plum
draw_sprite_stretched(spr_arcade_mothula_icon_plum, 0, 16, 20, 33, 9);
draw_text(50, 21, string(win_mul[2]) + "x");

// Orange
draw_sprite_stretched(spr_arcade_mothula_icon_orange, 0, 75, 7, 30, 9);
draw_text(107, 8, string(win_mul[3]) + "x");

// Bell
draw_sprite_stretched(spr_arcade_mothula_icon_bell, 0, 74, 20, 33, 9);
draw_text(107, 21, string(win_mul[4]) + "x");

// 7
draw_sprite_stretched(spr_arcade_mothula_icon_7, 0, 134, 7, 33, 9);
draw_text(170, 8, string(win_mul[5]) + "x");

// Jackpot
draw_sprite_stretched(spr_arcade_mothula_icon_jackpot, 0, 131, 19, 39, 11);
draw_text(170, 21, string(win_mul[6]) + "x");

// Reels
for (var _slot_index = 0; _slot_index < 3; _slot_index++) {
  draw_sprite_stretched(spr_arcade_mothula_reel, 0, reel_pos_x[_slot_index], 56, 56, 72);
}
draw_sprite(spr_arcade_mothula_reel_line, 0, 68, 88);
draw_sprite(spr_arcade_mothula_reel_line, 0, 128, 88);

surface_reset_target();

/// @description obj_zerberk_mini_arcade_game Draw End Event

surface_set_target(game_surface);

draw_set_halign(fa_center);
draw_set_color(c_white);

switch (state) {
  case MINI_ARCADE_STATE.TITLE:
    draw_set_color(#1010FF);
    draw_set_font(global.arcade_font2);
    draw_text_ext(game_centre, 22, "SPORK INVADERS", 20, string_width("INVADERS"));

    draw_set_font(global.arcade_font);
    draw_set_color(c_white);
    draw_text(game_centre, 66, "HI-SCORE: " + string(hiscore));
    draw_text(game_centre, 84, "PRESS START");

    break;

  case MINI_ARCADE_STATE.START:
    if (show_level) {
      draw_set_font(global.arcade_font2);
      draw_text(game_centre, 45, "LEVEL " + string(Level + 1));
    }
    break;

  case MINI_ARCADE_STATE.GAME_OVER:
    draw_set_font(global.arcade_font2);
    draw_text(game_centre, 45, "GAME OVER");
    draw_set_font(global.arcade_font);
    draw_text(game_centre, 66, "HI-SCORE: " + string(hiscore));
    break;
}

draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_font(global.arcade_font);
draw_text(4, 4, string(score_points));

surface_reset_target();

surface_copy(global.arcade_vp_surface, screen_x + border_w, screen_y + border_w, game_surface);

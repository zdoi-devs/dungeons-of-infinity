/// @description obj_zerberk_mini_arcade_game Draw End Event

surface_set_target(game_surface);

draw_set_halign(fa_center);
draw_set_color(c_white);

switch (state) {
  case MINI_ARCADE_STATE.TITLE:
    draw_set_color(#1010FF);
    draw_set_font(global.arcade_font2);
    draw_text_ext(game_centre, 22, text_get("arcade.spork_invaders.title"), 20, string_width(text_get("arcade.spork_invaders.title_width")));

    draw_set_font(global.arcade_font);
    draw_set_color(c_white);
    draw_text(game_centre, 66, text_get("arcade.spork_invaders.hi_score", [hiscore]));
    draw_text(game_centre, 84, text_get("arcade.press_start"));

    break;

  case MINI_ARCADE_STATE.START:
    if (show_level) {
      draw_set_font(global.arcade_font2);
      draw_text(game_centre, 45, text_get("arcade.spork_invaders.level", [Level + 1]));
    }
    break;

  case MINI_ARCADE_STATE.GAME_OVER:
    draw_set_font(global.arcade_font2);
    draw_text(game_centre, 45, text_get("arcade.game_over"));
    draw_set_font(global.arcade_font);
    draw_text(game_centre, 66, text_get("arcade.spork_invaders.hi_score", [hiscore]));
    break;
}

draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_font(global.arcade_font);
draw_text(4, 4, string(score_points));

surface_reset_target();

surface_copy(global.arcade_vp_surface, screen_x + border_w, screen_y + border_w, game_surface);

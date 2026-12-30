/// @description obj_arcade_pitfall Draw End Event

if (state == ARCADE_STATE.UN_USED)
  exit;

// First copy the game surface on the arcade VP, then switch surface to arcade VP to draw anything that's an over-lay.

surface_copy_part(global.arcade_vp_surface, 0, 0, game_surface, cam_x, 0, cam_w, cam_h);

surface_set_target(global.arcade_vp_surface);

draw_set_font(global.arcade_font);
draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_center);

switch (state) {
  case ARCADE_STATE.UN_USED:
    break;

  case ARCADE_STATE.RESET:
    break;

  case ARCADE_STATE.ATTRACT_SCREEN:

    draw_set_font(global.arcade_font2);
    draw_text(cam_w_2, cam_w_3, "PITFALL");

    draw_set_font(global.arcade_font);
    draw_text(cam_w_2, cam_h_2 + 5, "HI-SCORE");
    draw_text(cam_w_2, cam_h_2 + 15, string(hiscore));

    draw_set_halign(fa_left);
    draw_text(3, cam_h - 10, "CREDITS " + string(credits));

    draw_set_halign(fa_right);
    if (credits_flash) {
      if (credits == 0)
        draw_text(cam_w - 3, cam_h - 10, "INSERT RUPEE");
      else
        draw_text(cam_w - 3, cam_h - 10, "PRESS START");
    }

    break;

  case ARCADE_STATE.GAME_START_INIT:

    break;

  case ARCADE_STATE.GAME_STARTED:

    for (var _life_index = 0; _life_index < harry.lives_left - 1; _life_index++) {
      draw_sprite(spr_pitfall_life, 0, 8 + (_life_index * 8), 4);
    }

    var _new_high_score = (score_points > hiscore ? "!" : "");
    draw_text(cam_w_2, 4, _new_high_score + score_text(score_points, 6) + _new_high_score);

    break;

  case ARCADE_STATE.GAME_OVER:

    draw_text(cam_w_2, cam_h_3 + 13, "GAME OVER");

    if (show_new_hiscore) {
      draw_text(cam_w_2, cam_h_2 + 5, "NEW HI-SCORE");
      draw_text(cam_w_2, cam_h_2 + 15, string(hiscore));
    }

    break;
}

surface_reset_target();

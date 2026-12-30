/// @description obj_arcade_zerberk Draw End Event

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
    draw_text(cam_w_2, 56, text_get("arcade.zerberk.title"));

    draw_set_font(global.arcade_font);
    draw_text(cam_w_2, 76, text_get("arcade.hi_score"));
    draw_text(cam_w_2, 86, string(hiscore));

    draw_set_halign(fa_left);
    draw_text(3, cam_h - 10, text_get("arcade.credits", [credits]));

    draw_set_halign(fa_right);
    if (credits_flash) {
      if (credits == 0)
        draw_text(cam_w - 3, cam_h - 10, text_get("arcade.insert_rupee"));
      else
        draw_text(cam_w - 3, cam_h - 10, text_get("arcade.press_start"));
    }

    break;

  case ARCADE_STATE.GAME_START_INIT:

    break;

  case ARCADE_STATE.GAME_STARTED:
  case ARCADE_STATE.SPECIAL:

    draw_set_font(global.arcade_font);
    draw_set_halign(fa_left);
    draw_text(3, cam_h - 11, string(score_points));

    if (lives_left > 0) {
      var _lives_w = lives_left * 7;
      draw_sprite_stretched(spr_zerberk_lives, 0, cam_w - 6 - _lives_w, cam_h - 11, _lives_w, 8);
    }

    break;

  case ARCADE_STATE.GAME_OVER:

    draw_set_font(global.arcade_font2);
    draw_text(cam_w_2, 56, text_get("arcade.game_over"));

    draw_set_font(global.arcade_font);
    draw_text(cam_w_2, 76, text_get("arcade.hi_score"));
    draw_text(cam_w_2, 86, string(hiscore));

    draw_set_halign(fa_left);
    draw_text(3, cam_h - 11, string(score_points));

    break;
}

surface_reset_target();

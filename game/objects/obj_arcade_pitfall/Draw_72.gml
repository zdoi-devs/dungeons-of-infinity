/// @description obj_arcade_pitfall Draw Begin Event

if (state == ARCADE_STATE.UN_USED)
  exit;

surface_set_target(game_surface);

draw_sprite(spr_pitfall_bg, 0, 0, 0);

surface_reset_target();

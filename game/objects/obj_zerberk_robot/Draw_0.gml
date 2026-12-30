/// @description obj_zerberk_robot Draw Event

if (global.arcade_active_inst.state != ARCADE_STATE.GAME_STARTED)
  exit;

surface_set_target(global.arcade_active_inst.game_surface);

draw_sprite_ext(sprite_index, image_index, floor(x), floor(y), 1, 1, 0, c_white, 1);

surface_reset_target();

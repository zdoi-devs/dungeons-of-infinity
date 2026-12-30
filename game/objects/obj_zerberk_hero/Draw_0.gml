/// @description obj_zerberk_hero Draw Event

if (global.arcade_active_inst.state != ARCADE_STATE.GAME_STARTED && global.arcade_active_inst.state != ARCADE_STATE.SPECIAL)
  exit;

surface_set_target(global.arcade_active_inst.game_surface);

var _x = floor(x);
var _y = floor(y);

draw_sprite_ext(sprite_index, image_index, _x, _y, dir, 1, 0, c_white, 1);

surface_reset_target();

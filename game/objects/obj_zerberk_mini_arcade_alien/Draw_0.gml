/// @description obj_zerberk_mini_arcade_alien Draw Event

surface_set_target(obj_zerberk_mini_arcade_game.game_surface);

if (obj_zerberk_mini_arcade_game.state == MINI_ARCADE_STATE.GAME_OVER)
  draw_sprite_ext(sprite_index, image_index, floor(x), floor(y), 1, 1, 0, #606060, 1);
else
  draw_self();

surface_reset_target();

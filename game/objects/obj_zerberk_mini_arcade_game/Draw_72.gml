/// @description obj_zerberk_mini_arcade_game Draw Begin Event

surface_set_target(global.arcade_active_inst.game_surface);

draw_sprite_stretched(sprite_index, 0, screen_x, screen_y, screen_w, screen_h);

surface_reset_target();

surface_set_target(game_surface);

draw_clear_alpha(#000000, 1.0);

draw_set_color(#003318);
draw_rectangle(0, game_h - 6, game_w, game_h, false);

surface_reset_target();

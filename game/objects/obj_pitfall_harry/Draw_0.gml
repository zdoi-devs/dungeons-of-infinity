/// @description obj_pitfall_harry Draw Event

surface_set_target(global.arcade_active_inst.game_surface);

draw_sprite_ext(sprite_index, image_index, x, y, dir, 1, 0, c_white, 1);

surface_reset_target();

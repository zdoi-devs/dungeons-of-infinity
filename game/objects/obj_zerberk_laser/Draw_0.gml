/// @description obj_zerberk_laser Draw Event

surface_set_target(global.arcade_active_inst.game_surface);

draw_sprite(sprite_index, image_index, floor(x), floor(y));

surface_reset_target();

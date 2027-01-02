/// @description obj_zerberk_mini_arcade Draw Event - Arcade machine inside the Zerberk arcade

surface_set_target(global.arcade_active_inst.game_surface);

draw_self();

surface_reset_target();

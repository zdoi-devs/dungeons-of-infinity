/// @description obj_effects Draw Event

event_inherited();

obj_init_main_sprite_surface();

draw_surface(sprite_surface_main, x - sprite_surface_x, y - z - sprite_surface_y);

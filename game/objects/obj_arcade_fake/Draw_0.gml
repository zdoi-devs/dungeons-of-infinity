/// @description obj_arcade_fake Draw Event

pixel_render(true, true, false, noone, 0, false, []);

draw_self();

draw_sprite(spr_arcade_front, front, x, y);

draw_sprite(mini_screen_sprite, mini_screen_sprite_index, x - 6, y - 27);

draw_sprite(spr_shadow_large, 0, x, player_y);
draw_sprite(player_sprite, player_image_index, x, player_y);

shader_reset();

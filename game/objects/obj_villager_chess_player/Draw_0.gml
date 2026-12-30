/// @description obj_villager_chess_player Draw Event

pixel_render(true, true, false, noone, 0, false, []);

draw_self();

draw_sprite(spr_chess_board_small, 0, x - 8, y + 5);

shader_reset();

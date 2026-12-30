/// @description obj_npc Draw Event

pixel_render(true, true, false, noone, 0, false, []);

draw_sprite(spr_shadow_large, 0, x, y - 1);

draw_self();

shader_reset();


/// @description obj_npc_old_lady Draw Event

pixel_render(true, true, false, noone, 0, false, []);

if (state == NPC_STATE_OLD_LADY.FAREWELL && delivered_letter)
  draw_sprite(spr_item_letter, 0, x + 8, y + 26);

draw_self();

shader_reset();

if (turning_grey) {
  pixel_render(true, true, false, noone, 0, false, [],, turning_grey_alpha);
  draw_sprite(sprite_index, 3, x, y);
  shader_reset();
}


/// @description obj_enemy_soldier_slasher Draw Event

enemy_pixel_render(true, spr_enemy_soldier_palette, color_index);

draw_sprite(spr_shadow_large, 0, x, y);

draw_self();

if (dir == DIR_UP) {
  with (weapon_inst)
    event_perform(ev_draw, 0); // Draw sword here so that it allows the same depth draw as soldier
}

draw_sprite(head_spr, head_index, x, y - 8);

if (dir == DIR_LEFT)
  draw_sprite(spr_soldier_arm, 0, x, y - 6);
if (dir == DIR_RIGHT)
  draw_sprite(spr_soldier_arm_mirrored, 0, x, y - 6);

if (dir != DIR_UP) {
  with (weapon_inst)
    event_perform(ev_draw, 0); // Draw sword here so that it allows the same depth draw as soldier
}

shader_reset();

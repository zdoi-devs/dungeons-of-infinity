/// @description obj_rod_charger Draw Event

draw_sprite(sprite_index, 0, x, y);

if (rod_inserted) {
  pixel_render(false, false, false, noone, 0, alarm[0] > 0, charge_colors[charge_color]);
  draw_sprite(spr_item_rod, rod_index, x, y);
  shader_reset();
}

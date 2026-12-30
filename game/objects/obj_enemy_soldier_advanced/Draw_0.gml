/// @description obj_enemy_soldier_advanced Draw Event

enemy_draw_shadow();

enemy_pixel_render(true, spr_enemy_soldier_palette, color_index);

if (dir == DIR_UP) {
  with (weapon_inst)
    event_perform(ev_draw, 0); // Draw sword here so that it allows the same depth draw as soldier
}

draw_self();

draw_sprite(head_spr, head_index, x, y - 6 - (floor(image_index) mod 2) - (dir == DIR_LEFT || dir == DIR_RIGHT ? 2 : 0));

shader_reset();

obj_draw_in_water();

enemy_pixel_render(true, spr_enemy_soldier_palette, color_index);

if (dir != DIR_UP) {
  with (weapon_inst)
    event_perform(ev_draw, 0); // Draw sword here so that it allows the same depth draw as soldier
}

shader_reset();


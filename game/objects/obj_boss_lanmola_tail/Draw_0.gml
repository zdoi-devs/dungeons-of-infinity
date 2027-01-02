/// @description obj_boss_lanmola_tail Draw Event

if (!draw)
  exit;

if (obj_boss_lanmola_c.alttp_visuals) {
  lanmola_draw_turned(spr_boss_lanmola_tail_turned);
  exit;
}

enemy_draw_shadow();

pixel_render(true, true, false, noone, 0, false, 0);

image_index = (obj_boss_lanmola_c.hit[section_index] ? obj_boss_lanmola_c.flash_frame : 0);

draw_sprite_ext(sprite_index, image_index, x, y, 1, 1, angle, c_white, 1);

shader_reset();

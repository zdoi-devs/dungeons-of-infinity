/// @description obj_villager_treeman Draw Event

if (transform_flash) {
  pixel_render(true, true, false, 0, 0, true, transform_flash_colors[transform_flash_color]);
} else {
  pixel_render(true, true, false, noone, 0, false, []);
}
draw_self();

shader_reset();


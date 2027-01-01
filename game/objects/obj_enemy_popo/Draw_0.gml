/// @description obj_enemy_popo Draw Event

enemy_draw_shadow();

if (!alttp_visuals) {
  event_inherited();
  exit;
}

enemy_pixel_render();
draw_sprite_ext(sprite_index, global.popo_images[image_step], x, y + global.popo_image_offsets_y[image_step],
  image_xscale * global.popo_image_scales[image_step], image_yscale, image_angle, image_blend, image_alpha);
shader_reset();

obj_draw_in_water();

/// @description obj_enemy_hoarder Draw Event

enemy_pixel_render();

// The second and fourth images are 1 pixel lower in A Link to the Past, so it bobs as it runs
var _offset_y = (alttp_visuals && sprite_index == spr_enemy_hoarder && floor(image_index) mod 2 == 1 ? 1 : 0);
draw_sprite_ext(sprite_index, image_index, x, y + _offset_y, image_xscale, image_yscale, image_angle, image_blend,
  image_alpha);

shader_reset();

obj_draw_in_water();

/// @description obj_enemy_wallmaster Draw Event

if (spawn_wait || invisible)
  exit;

enemy_draw_shadow(, alpha);

enemy_pixel_render(,,,, alpha);

draw_sprite_ext(sprite_index, image_index, x, y, dir, 1, 0, c_white, 1);

shader_reset();


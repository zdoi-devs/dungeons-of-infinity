/// @description obj_enemy_zol Draw Event

if (state == ENEMY_STATE.IDLE)
  exit;

enemy_draw_shadow();

enemy_pixel_render();

draw_sprite_ext(sprite_index, image_index, x, y, look_dir, 1, 0, c_white, 1);

shader_reset();

obj_draw_in_water();

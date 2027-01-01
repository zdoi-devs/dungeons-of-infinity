/// @description obj_enemy_beamos Draw Event

if (eye_a < 180) {
  if (shooting)
    beamos_laser_draw();
  enemy_pixel_render(true, spr_enemy_beamos_palette, Index);
  draw_sprite_ext(spr_enemy_beamos_eye, eye_img_index, eye_x, eye_y, eye_scale_x, 1, 0, c_white, 1);
  shader_reset();
}

if (stop_watch || stoned) {
  enemy_pixel_render();
} else {
  if (state == ENEMY_STATE.KNOCK_BACK)
    pixel_render_dim(true, true, true, spr_enemy_beamos_palette, Index, true, global.knock_back_colors[knock_back_color_frame]);
  else
    pixel_render_dim(!flashing, !flashing, true, spr_enemy_beamos_palette, Index, flashing, flash_colors[flash_color_index]);
}
draw_self();
shader_reset();

if (eye_a >= 180) {
  enemy_pixel_render(true, spr_enemy_beamos_palette, Index);
  draw_sprite_ext(spr_enemy_beamos_eye, eye_img_index, eye_x, eye_y, eye_scale_x, 1, 0, c_white, 1);
  shader_reset();
  if (shooting && !stop_watch)
    beamos_laser_draw();
}


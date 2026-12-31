/// @description obj_enemy_armos Draw Event

enemy_draw_shadow();

switch (state) {
  default:
    enemy_pixel_render();
    break;
  case ENEMY_STATE.WAKE:
    pixel_render_dim(true, true, false, noone, 0, true, wake_colors[wake_color_frame]);
    break;
}

draw_sprite(sprite_index, image_index, x, y);

shader_reset();

obj_draw_in_water();


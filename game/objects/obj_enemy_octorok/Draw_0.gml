/// @description obj_enemy_octorok Draw Event

enemy_draw_shadow();

enemy_pixel_render();

draw_self();

switch (dir) {
  case DIR_LEFT:
    draw_sprite(sprite_mouth_left, mouth_frame, x - 9, y - 7);
    break;
  case DIR_RIGHT:
    draw_sprite(sprite_mouth_right, mouth_frame, x, y - 7);
    break;
  case DIR_DOWN:
    draw_sprite(sprite_mouth_down, mouth_frame, x - 4, y - 4);
    break;
}

shader_reset();


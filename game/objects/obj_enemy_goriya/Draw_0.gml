/// @description obj_enemy_goriya Draw Event

enemy_draw_shadow();

enemy_pixel_render(true, spr_enemy_goriya_pal, Type);

draw_self();

if (Type == 1 && open_mouth) {
  switch (dir) {
    case DIR_LEFT:
      draw_sprite(spr_enemy_goriya_mouth, 0, x - 6, y - 14);
      break;
    case DIR_RIGHT:
      draw_sprite(spr_enemy_goriya_mouth, 1, x + 6, y - 14);
      break;
    case DIR_DOWN:
      draw_sprite(spr_enemy_goriya_mouth, 2, x, y - 15);
      break;
  }
}

shader_reset();


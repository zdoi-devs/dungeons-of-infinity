/// @description obj_prisoner Draw Event

pixel_render_dim(true, true, false, noone, 0, false, []);

switch (Index) {
  case PRISONER.WET_BANDITS:
    draw_sprite(spr_shadow_large, 0, x - 8, y - 1);
    draw_sprite(spr_shadow_large, 0, x + 7, y - 1);
    dir = 1;
    break;

  default:
    draw_sprite(spr_shadow_large, 0, x, y - 1);
    break;
}

draw_sprite_ext(sprite_index, image_index, x, y, dir, 1, 0, c_white, 1);

shader_reset();

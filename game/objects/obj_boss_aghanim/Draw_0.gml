/// @description obj_boss_aghanim Draw Event

if (boss_destroyed) {
  pixel_render(true, true, false, noone, 0, false, []);
  draw_sprite(spr_boss_aghanim_dead, 0, x, y);
  shader_reset();
  exit;
}

pixel_render(true, true, false, noone, 0, false, []);
draw_sprite(spr_shadow_large, 0, x, y);
shader_reset();

if (gravity_ball) {
  pixel_render(true, true, true, spr_palette_aghanim_energy_ball, energy_ball_pal_index, false, 0);
  draw_sprite(spr_energy_ball, 2, x - 12, y - 28);
  draw_sprite(spr_energy_ball, 2, x + 12, y - 28);
  shader_reset();
}

switch (state) {
  default:
    enemy_pixel_render();

    draw_self();

    shader_reset();

    break;

  case ENEMY_STATE.SLEEP:
  case ENEMY_STATE.WAKE:
    pixel_render(true, true, false, noone, 0, false, []);

    draw_sprite_ext(sprite_index, image_index, x, y, 1, 1, 0, make_color_rgb(blackball_morph, blackball_morph, blackball_morph), 1);

    shader_reset();
    break;

  case ENEMY_STATE.IDLE:
    break;

  case ENEMY_STATE.KILLED:
    pixel_render(false, false, false, noone, 0, true, global.knock_back_colors[knock_back_color_frame]);
    draw_self();
    shader_reset();
    break;
}

if (take_items_show_bag) {
  pixel_render(true, true, false, noone, 0, false, []);
  draw_sprite(spr_boss_aghanim_link_items, 0, take_items_bag_pos_x, take_items_bag_pos_y);
  shader_reset();

  if (take_items_show_shield) {
    var _index = (alarm[8] >= 96 ? 0 : (alarm[8] >= 92 ? 1 : 2 + energy_ball_pal_index));
    draw_sprite_ext(spr_aghanim_gravity_ball, _index, x, y + 4, 1, -1, 0, c_white, 1);

    pixel_render(false, false, true, spr_palette_aghanim_energy_ball, energy_ball_pal_index, false, 0);
    draw_sprite(spr_energy_ball, 2, x - 12, y - 24);
    draw_sprite(spr_energy_ball, 2, x + 12, y - 24);
    shader_reset();
  }
}

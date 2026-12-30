/// @description obj_aghanim_gravity_ball Draw Event

if (init && obj_boss_aghanim.alarm[6] > 7) {
  pixel_render(false, false, true, spr_palette_aghanim_energy_ball, obj_boss_aghanim.energy_ball_pal_index, false, 0);
  draw_sprite(spr_energy_ball, 0, x, y);
  shader_reset();
}

draw_self();

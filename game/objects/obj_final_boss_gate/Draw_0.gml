/// @description obj_final_boss_gate Draw Event

if (show_beam) {
  f = floor(frame);

  if (f == 1) {
    draw_sprite(spr_final_boss_gate_beam, 0, beam_x, beam_y);
    draw_sprite(spr_final_boss_gate_beam, 0, beam_x + 16, beam_y);

    draw_sprite_ext(spr_final_boss_gate_beam, 0, beam2_x, beam_y, -1, 1, 0, c_white, 1);
    draw_sprite_ext(spr_final_boss_gate_beam, 0, beam2_x + 16, beam_y, -1, 1, 0, c_white, 1);
  } else if (f == 3) {
    draw_sprite(spr_final_boss_gate_beam, 1, beam_x, beam_y);
    draw_sprite(spr_final_boss_gate_beam, 1, beam_x + 16, beam_y);

    draw_sprite_ext(spr_final_boss_gate_beam, 1, beam2_x, beam_y, -1, 1, 0, c_white, 1);
    draw_sprite_ext(spr_final_boss_gate_beam, 1, beam2_x + 16, beam_y, -1, 1, 0, c_white, 1);
  }

  pixel_render(true, true, false, noone, 0, false, []);

  draw_sprite(spr_final_boss_gate_pole, f div 2, x, y);
  draw_sprite(spr_final_boss_gate_pole, f div 2, x + pole_dist, y);

  shader_reset();

  draw_sprite(spr_final_boss_gate_bat, f div 2, bat_x, y - 2);
} else {
  pixel_render(true, true, false, noone, 0, false, []);

  draw_sprite(spr_final_boss_gate_pole, 0, x, y);
  draw_sprite(spr_final_boss_gate_pole, 0, x + pole_dist, y);

  shader_reset();
}

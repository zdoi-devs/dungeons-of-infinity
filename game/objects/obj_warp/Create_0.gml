/// @description obj_warp Create Event - Warp tile to another room

light_phase[0] = 0;
light_phase[1] = 1 / 3;
light_phase[2] = 2 / 3;
light_phase_speed = 0.01;
color_r = 1.6;
color_g = 1.0;
color_b = 0.8;
for (var i = 0; i < 3; i++) {
  light_index[i] = lighting_create_light(room_index, x + 8, y + 8, (light_phase[i] * 1.75), [lerp(color_r, 0, light_phase[i]), lerp(color_g, 0, light_phase[i]), lerp(color_b, 0, light_phase[i])], true, 0.9);
}

is_switch_warp = false;

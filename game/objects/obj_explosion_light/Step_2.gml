/// @description obj_explosion_light End Step Event

if (light_update) {
  lighting_update_light_radius(room_index, light_index, s[light_frame] + random_range(-0.1, 0.1));
  lighting_update_light_rgb(room_index, light_index, [color_r[light_frame], color_g[light_frame], color_b[light_frame]]);
  alarm[0] = light_delay;
  light_update = false;
}

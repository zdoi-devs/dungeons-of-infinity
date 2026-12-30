/// @description obj_coal_light Step Event

light_flicker_dist += (light_flicker_dir * 0.01);

if (light_flicker_dir == 1 && light_flicker_dist >= light_flicker_len_target) {
  light_flicker_dist = light_flicker_len_target;
  light_flicker_dir *= -1;
  light_flicker_len_target = random_range(0.01, light_flicker_len_max);
} else if (light_flicker_dir == -1 && light_flicker_dist <= 0) {
  light_flicker_dist = 0;
  light_flicker_dir *= -1;
}

lighting_update_light_radius(room_index, light_index, light_strength + light_flicker_dist);

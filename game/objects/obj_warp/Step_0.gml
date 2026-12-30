/// @description obj_warp Step Event

if (!visible)
  exit;

for (var i = 0; i < 3; i++) {
  light_phase[i] += light_phase_speed;

  if (light_phase[i] >= 1)
    light_phase[i] -= 1;

  var _new_r = lerp(color_r, 0, light_phase[i]);
  var _new_g = lerp(color_g, 0, light_phase[i]);
  var _new_b = lerp(color_b, 0, light_phase[i]);

  lighting_update_light_rgb(room_index, light_index[i], [_new_r, _new_g, _new_b]);
  lighting_update_light_radius(room_index, light_index[i], light_phase[i] * 1.75);
}

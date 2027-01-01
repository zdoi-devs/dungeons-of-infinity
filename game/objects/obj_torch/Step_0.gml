/// @description obj_torch Step Event

// The player can change the option at any time
if (uses_alttp_lighting != global.alttp_lighting) {
  uses_alttp_lighting = global.alttp_lighting;
  if (is_usually_lit)
    lighting_set_torch(!uses_alttp_lighting);
}

// Link was too far away, see lighting_clear_far_torches(). Torches of a puzzle never go out
if (lit && !is_switch && uses_alttp_lighting && lighting_get_burning_index() == -1)
  lighting_set_torch(false);

if (lit) {
  light_flicker_dist += (light_flicker_dir * 0.005);

  if (light_flicker_dir == 1 && light_flicker_dist >= light_flicker_len_target) {
    light_flicker_dist = light_flicker_len_target;
    light_flicker_dir *= -1;
    light_flicker_len_target = random_range(0.01, light_flicker_len_max);
  } else if (light_flicker_dir == -1 && light_flicker_dist <= 0) {
    light_flicker_dist = 0;
    light_flicker_dir *= -1;
  }

  lighting_update_light_radius(room_index, light_index, light_strength + light_flicker_dist);

  exit;
}

if (Lighting) {
  if (light_strength == 0) {
    instance_create_layer(x + 8, y + 6, "ObjsHigher_Upper", obj_lamp_flame);
    lighting_update_light_visible(room_index, light_index, true);
    light_strength = 0.6;
    sprite_index = spr_torch_lit;
  }

  light_r += 0.075;
  light_g += 0.075;
  light_b += 0.075;
  if (light_r >= light_max_r) {
    light_r = light_max_r;
    light_g = light_max_g;
    light_b = light_max_b;
  }
  lighting_update_light_rgb(room_index, light_index, [light_r, light_g, light_b]);

  light_strength += 0.125;
  if (light_strength >= light_strength_max) {
    lit = true;
    Lighting = false;
    if (uses_alttp_lighting && !is_switch)
      lighting_start_burning();

    if (is_switch) {
      var _other_torches_lit = true;
      with (obj_torch) {
        if (group_index == other.group_index) {
          if (!lit && !is_usually_lit) {
            _other_torches_lit = false;
            break;
          }
        }
      }

      if (_other_torches_lit)
        switch_activate(action, hidden_obj_inst);
    }
  }
  lighting_update_light_radius(room_index, light_index, light_strength);
}

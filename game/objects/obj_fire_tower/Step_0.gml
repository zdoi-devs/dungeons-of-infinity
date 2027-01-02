/// @description obj_fire_tower Step Event

var i = floor(image_index);
lighting_update_light_pos(room_index, light_index, x, y);
lighting_update_light_radius(room_index, light_index, s[i] + (i <= 8 ? random_range(-0.1, 0.1) : 0));
lighting_update_light_rgb(room_index, light_index, [color_r[i], color_g[i], color_b[i]]);

if (image_index < 10) {
  ds_list_clear(collision_list);
  var _enemies;
  if (global.alttp_hitbox) {
    obj_collision_list(collision_list, x, y, obj_enemy, floor_level);
    _enemies = ds_list_size(collision_list);
  } else {
    _enemies = instance_place_list(x, y, obj_enemy, collision_list, false);
  }
  if (_enemies > 0) {
    for (var _enemy_index = 0; _enemy_index < _enemies; _enemy_index++) {
      var _enemy_inst = collision_list[| _enemy_index];

      switch (_enemy_inst.object_index) {
        case obj_enemy_wallmaster:
          continue;
        default:
          // Skip bosses
          if (enemy_is_boss(_enemy_inst.object_index))
            continue;
          break;
      }

      enemy_link_weapon_hit(LINK_WEAPON_CLASS.FIRE, 0, _enemy_inst, x, y, 0);
    }
  }

  var _inst = obj_collision(x, y, obj_torch, floor_level);
  if (_inst != noone)
    _inst.Lighting = true;

  pickup_obj_check_explosions(x, y, floor_level, 16, collision_list);
}

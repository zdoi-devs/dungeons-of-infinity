/// @description obj_boss_aghanim Alarm 3 Event - Next final explosion

// Feather disable GM2064
if (final_explosions > 0) {
  instance_create_layer(x + irandom_range(-12, 12), y - 11 + irandom_range(-12, 12), "ObjsHighest", obj_explosion_large, { floor_level: floor_level });

  final_explosions--;
  if (final_explosions == 0) {
    with (obj_link) {
      facing = DIR_DOWN;
      link_update_sprites();
    }
    instance_create_layer(x, y, "System", obj_aghanim_end);
    lighting_update_light_visible(room_index, light_index_body, true);
    lighting_update_light_radius(room_index, light_index_body, 0.65);
    lighting_update_light_pos(room_index, light_index_body, x, y - 7);
    exit;
  } else {
    if (final_explosions <= 2) {
      boss_destroyed = true;
    }
  }

  alarm[3] = 8;
}

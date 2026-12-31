/// @description obj_enemy_destroy Step Event - Puff of smoke of a defeated enemy

if (image_index >= 4) {
  if (variable_instance_exists(id, "spawn_item")) {
    if (spawn_item != -1 && spawn_item != noone) {
      enemy_destroy_spawn_item(spawn_item, size);

      spawn_item = noone;
    }
  }
}

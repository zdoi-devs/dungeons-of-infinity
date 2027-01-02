/// @description obj_multi_explosion_large Alarm 0 Event - Next explosion

instance_create_layer(obj_camera.X + 32 + irandom(192), obj_camera.Y + 16 + irandom(192), "ObjsHighest", obj_explosion_large);
explosions--;
if (explosions == 0) {
  with (obj_enemy) {
    // Skip bosses
    if (enemy_is_boss(object_index))
      continue;
    enemy_link_weapon_hit(LINK_WEAPON_CLASS.FIRE, 0, self, x, y, -0);
  }
  if (instance_exists(obj_medallion))
    instance_destroy(obj_medallion);
  instance_destroy(id);
} else {
  alarm[0] = 8;
}

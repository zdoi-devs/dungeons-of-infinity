/// @description obj_enemy_zirro_bomb Step Event

if (global.paused)
  exit;

x += vx;
obj_set_y(y_base + vy);
vz += az;
z += vz;

if (z <= 1) {
  if (tilemap_get_at_pixel(global.tmid_floor_lower, x, y_base) == 0) {
    instance_create_layer(obj_center_x(), obj_center_y(), "ObjsHigher_Upper", obj_sparkle);
    instance_destroy(id);
    exit;
  }
}

if (z <= 0) {
  instance_create_layer(x, y, "ObjsHighest", obj_enemy_zirro_bomb_explosion);
  instance_destroy(id);
}

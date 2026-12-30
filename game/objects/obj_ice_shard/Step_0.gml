/// @description obj_ice_shard Step Event

x += vx;
obj_set_y(y_base + vy);
vz += g;
z += vz;
if (z <= 0) {
  instance_destroy(id);
  instance_create_layer(x, y_base, "ObjsDoors_" + floor_level_str, obj_sparkle);
}

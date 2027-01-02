/// @description obj_rock Step Event

PAUSE_IMAGE_EXIT;

x += vx;
obj_set_y(y_base + vy);

event_inherited();

if (wall_collided) {
  instance_create_layer(x, y_base, "Objs_" + get_floor_level_string(floor_level), obj_rock_explosion);
  instance_destroy(id);
}

/// @description obj_cane_beam Step Event

PAUSE_OBJ;

x += vx;
obj_set_y(y_base + vy);

lighting_update_light_pos(room_index, light_index, x, y_base);
lighting_update_light_radius(room_index, light_index, random_range(0.55, 0.63));

var _inst = check_projectile_collision(floor_level);
if (_inst != noone) {
  // Feather disable once GM2064
  instance_create_layer(_inst.x, _inst.y, "Objs_" + get_floor_level_string(floor_level), obj_cane_beam_hit, { Index: Index, floor_level: floor_level });
  if (_inst.object_index != obj_bush && _inst.object_index != obj_pot)
    instance_destroy(id);
}

event_inherited();

if (wall_collided) {
  // Feather disable once GM2064
  _inst = instance_create_layer(x, y_base, "Objs_" + get_floor_level_string(floor_level), obj_cane_beam_hit, { Index: Index, floor_level: floor_level });
  instance_destroy(id);
}

/// @description obj_beam Step Event

if (global.paused)
  exit;

x += vx;
obj_set_y(y_base + vy);

lighting_update_light_pos(room_index, light_index, x, y_base);
lighting_update_light_radius(room_index, light_index, random_range(0.5, 0.7));

switch (Type) {
  case 0:
    lighting_update_light_rgb(room_index, light_index, [0.7, random_range(0.3, 0.6), 0.2]);
    break;
  case 1:
    lighting_update_light_rgb(room_index, light_index, [0.2, random_range(0.3, 0.7), 0.7]);
    break;
}

event_inherited();

if (wall_collided) {
  instance_destroy(id);
}

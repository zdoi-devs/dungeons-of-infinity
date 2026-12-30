/// @description obj_enemy_fireball2 Step Event

PAUSE_IMAGE_EXIT;

x += vx;
obj_set_y(y_base + vy);

lighting_update_light_pos(room_index, light_index, x, y_base);
lighting_update_light_radius(room_index, light_index, choose(0.5, 0.51, 0.52, 0.53, 0.54, 0.55, 0.56, 0.57, 0.58));

event_inherited();

if (wall_collided) {
  // Feather disable once GM2064
  instance_create_layer(x, y, "ObjsHigher_" + get_floor_level_string(floor_level), obj_wall_hit, { play_sound: false });
  instance_destroy(id);
}

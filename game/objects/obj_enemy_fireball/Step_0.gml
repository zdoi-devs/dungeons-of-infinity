/// @description obj_enemy_fireball Step Event

PAUSE_IMAGE_EXIT;

x += vx;
obj_set_y(y_base + vy);

lighting_update_light_pos(room_index, light_index, x, y_base);
lighting_update_light_radius(room_index, light_index, choose(0.5, 0.51, 0.52, 0.53, 0.54, 0.55, 0.56, 0.57, 0.58));

event_inherited();

if (wall_collided) {
  if (obj_camera.in_view(x, y_base))
    sound_play(SND_LAMP);

  // Feather disable once GM2064
  instance_create_layer(x, y_base, "ObjsHigher_" + get_floor_level_string(floor_level), obj_fire_effect, { floor_level: floor_level });
  instance_destroy(id);
}

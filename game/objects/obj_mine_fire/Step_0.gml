/// @description obj_mine_fire Step Event

if (setup) {
  light_index = lighting_create_light(room_index, x + (sprite_width / 2), y + (sprite_height / 2), 1.0, [0.7, 0.3, 0.3], true, 2.0);
  setup = false;
}

lighting_update_light_radius(room_index, light_index, 2.0 + (image_index / 8) - (image_index >= 2 ? (image_index - 2) / 4 : 0));

/// @description obj_zora Step Event

if (done)
  exit;

if (emerged && !talking) {
  if (image_index >= 1) {
    image_index = 1;
    image_speed = 0;
  }

  lighting_update_light_visible(room_index, light_index, true);
}

if (talking && !instance_exists(global.db_inst)) {
  done = true;
  image_index = 1;
  alarm[4] = 30;
}

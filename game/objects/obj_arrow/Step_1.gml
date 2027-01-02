/// @description obj_arrow Begin Step Event

if (setup) {
  switch (obj_link.facing) {
    case DIR_LEFT:
      x -= 4;
      obj_set_y(y_base - 6);
      vx = -travel_speed;
      image_angle = 90;
      break;
    case DIR_RIGHT:
      x += 6;
      obj_set_y(y_base - 6);
      vx = travel_speed;
      image_angle = -90;
      break;
    case DIR_UP:
      obj_set_y(y_base - 14);
      vy = -travel_speed;
      image_angle = 0;
      layer = layer_get_id("ObjsFloor_" + floor_level_str);
      alarm[11] = 3;
      break;
    case DIR_DOWN:
      vy = travel_speed;
      image_angle = 180;
      break;
  }

  visible = true;

  setup = false;
}

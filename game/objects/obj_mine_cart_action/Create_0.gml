/// @description obj_mine_cart_action Create Event - Marks where mine carts appear, change direction or disappear

if (action == "Spawn") {
  spawn_delay = value1;
  spawn_dir = value2;
  floor_level = get_floor_level_id(x, y);
  floor_level_str = get_floor_level_string(floor_level);
  alarm[0] = 1;
}

/// @description obj_effects Create Event - Parent of all effects

if (!variable_instance_exists(id, "floor_level"))
  floor_level = get_floor_level_id(x, y);
floor_level_str = get_floor_level_string(floor_level);
room_index = dungeon_get_room_index(x, y);
light_index = -1;
last_image_speed = image_speed;
animation_end_destroy = true;

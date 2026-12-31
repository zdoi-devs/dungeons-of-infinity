/// @description obj_dwarf_worker Create Event - Dwarf mining the walls

floor_level = get_floor_level_id(x, y);
floor_level_str = get_floor_level_string(floor_level);
spark = false;
pause = false;

if (flip)
  x += 24;

image_index = random(image_number - 1);

last_image_speed = image_speed;

/// @description obj_save_tent_fire Create Event - Camp fire of a save tent

floor_level = get_floor_level_id(x, y);
floor_level_str = get_floor_level_string(floor_level);
wall_obj_create("Objs_" + floor_level_str, x, y, 2, 2);
fire_lit = false;

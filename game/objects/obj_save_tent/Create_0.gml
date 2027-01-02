/// @description obj_save_tent Create Event - Tent where Link can save

floor_level = get_floor_level_id(x, y);

tent_fire_inst = instance_create_layer(x + 8, y + 40, layer, obj_save_tent_fire);

db_started = false;

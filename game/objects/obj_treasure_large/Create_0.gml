/// @description obj_treasure_large Create Event - Large treasure chest

floor_level = get_floor_level_id(x, y);

contents_obj = RANDOM_ITEM;

visible = true;

wall_inst = wall_obj_create(layer, x, y, 4, 3);
wall_inst.floor_level = floor_level;

/// @description obj_depth_draw_objs Create Event - Draws the objects of its layer sorted by their y position

obj_grid = ds_grid_create(2, 1);

obj_type_list = ds_list_create();
ds_list_add(obj_type_list, obj_link, obj_enemy, obj_item, obj_bomb, obj_shop_keeper, obj_heart_guy, obj_arcades, obj_npc, obj_effects, obj_zora);
obj_types = ds_list_size(obj_type_list);

object_count = 0;

draw = true;

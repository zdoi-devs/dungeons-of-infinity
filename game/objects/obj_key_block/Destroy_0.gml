/// @description obj_key_block Destroy Event

// Remove inst from large map items
var i = ds_list_find_index(global.large_map_items, id);
if (i != -1)
  ds_list_delete(global.large_map_items, i);

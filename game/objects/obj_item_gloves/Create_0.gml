/// @description obj_item_gloves Create Event - Gloves

event_inherited();

item_set_index(min(global.inventory.ItemData[class].Index + 1, image_number - 1));

shadow_offset_y = -1;

/// @description obj_item_bow Create Event - Bow

event_inherited();

item_set_index(min(global.inventory.ItemData[class].Index + 1, image_number - 1));

shadow_offset_x = 1;

in_water_spr_w = 16;
in_water_spr_x_offset = 1;

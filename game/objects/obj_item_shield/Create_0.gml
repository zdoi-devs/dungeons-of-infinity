/// @description obj_item_shield Create Event - Shield

event_inherited();

item_set_index(min(global.inventory.ItemData[class].Index + 1, image_number - 1));

shadow_spr = (Index == 0 ? spr_shadow_medium : spr_shadow_large);
shadow_offset_y = -1;
if (Index == 3)
  in_water_spr_x_offset = 0.5;

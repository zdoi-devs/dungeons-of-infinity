/// @description obj_item_sword Create Event - Sword

event_inherited();

item_set_index(min(global.inventory.ItemData[class].Index + 1, image_number - 1));

shadow_spr = spr_shadow_medium;
shadow_offset_x = -0.5;
x += 0.5;
get_sound = snd_kinstone_connect;
in_water_spr_w = 14;
in_water_spr_x_offset = -0.5;

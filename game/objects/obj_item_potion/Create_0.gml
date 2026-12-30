/// @description obj_item_potion Create Event - Potion

event_inherited();

var _index = (global.challenges[CHALLENGES.NO_FOOD] ? irandom(3) : irandom(4));

item_set_index(_index);

shadow_offset_y = -1;

in_water_spr_y_offset = -5;

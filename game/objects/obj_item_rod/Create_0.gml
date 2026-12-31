/// @description obj_item_rod Create Event - Magic rod

event_inherited();

Index = -1;
var _available_rod = item_pick_available_index(ITEM_CLASS.ROD);
if (_available_rod != -1) {
  item_set_index(_available_rod);
  Amount = global.max_rod_charge[Index];
}

shadow_spr = spr_shadow_medium;

in_water_spr_w = 14;

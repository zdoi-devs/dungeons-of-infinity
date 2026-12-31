/// @description obj_item_cane Create Event - Magic cane

event_inherited();

Index = -1;
var _available_rod = item_pick_available_index(ITEM_CLASS.CANE);
if (_available_rod != -1)
  item_set_index(_available_rod);

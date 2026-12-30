/// @description obj_item_pendant Create Event - Pendant

event_inherited();

// For pendants, medallions, skills, etc, we have to first set the Index to -1 since PickAvailableItem
// uses Item_Exists(), and since this item is already created, it'll find this item if Index is set to default Index 0.
Index = -1;
var _available_pendant = item_pick_available_index(ITEM_CLASS.PENDANT, from);
if (_available_pendant != -1)
  item_set_index(_available_pendant);

shadow_offset_y = -1;

in_water_spr_w = 14;

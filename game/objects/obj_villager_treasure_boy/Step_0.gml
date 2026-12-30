/// @description obj_villager_treasure_boy Step Event

event_inherited();

if (door_inst == noone) {
  door_inst = collision_rectangle(x - 64, y - 48, x, y, obj_door, false, true);
  exit;
}
if (door_inst.Status == DOOR_STATUS.LOCKED && inventory_item_exists(ITEM_CLASS.SPECIAL_KEY))
  response_index = 0;
if (door_inst.Status == DOOR_STATUS.OPEN)
  response_index = 1;

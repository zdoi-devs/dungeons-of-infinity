/// @description obj_inventory Destroy Event

ds_grid_destroy(db_script_info);
ds_grid_destroy(menu_item_grid);
global.inventory_inst = noone;
global.paused = false;

// In case bags were in the middle of opening and closing while inventory was closing, set the position variables to what it would have ended up as
for (var _bag_index = 0; _bag_index < INVENTORY_BAGS; _bag_index++) {
  var _bag = global.inventory.Bags[_bag_index];

  switch (_bag.Status) {
    case INVENTORY_BAG_STATUS.OPENING:
      _bag.Status = INVENTORY_BAG_STATUS.OPEN;
      _bag.Position = 1;
      break;

    case INVENTORY_BAG_STATUS.CLOSING:
      _bag.Status = INVENTORY_BAG_STATUS.CLOSED;
      _bag.Position = 0;
      break;
  }
}

with (obj_link) {
  if (state != LINK_STATE.PICK_UP)
    link_update_state(LINK_STATE.STANDING);
}

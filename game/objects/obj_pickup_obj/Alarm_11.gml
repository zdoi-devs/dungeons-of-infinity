/// @description obj_pickup_obj Alarm 11 Event - Check for holes

if (obj_link.state == LINK_STATE.PICK_UP)
  exit;

if (item_over_hole()) {
  item_fall_in_hole();
}

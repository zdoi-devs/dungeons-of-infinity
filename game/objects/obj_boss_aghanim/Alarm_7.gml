/// @description obj_boss_aghanim Alarm 7 Event - Take Link's items

take_items_show_bag = true;
image_index = 1;
take_items_bag_pos_x = obj_link.x;
take_items_bag_pos_y = obj_link.y - 16;
with (obj_link) {
  if (instance_exists(item_holding)) {
    instance_destroy(item_holding);
    item_holding = noone;
    image_index = 0;
  }
}

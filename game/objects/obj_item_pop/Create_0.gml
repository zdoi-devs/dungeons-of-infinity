/// @description obj_item_pop Create Event - Can of pop

event_inherited();

item_set_index(irandom(global.pop_flavors - 1));

shadow_offset_y = -2;

if (variable_instance_exists(id, "from")) {
  switch (from) {
    case ITEM_FROM.TREASURE:
      Amount = choose(1, 1, 1, 2, 2, 3);
      break;
    case ITEM_FROM.SHOP:
    case ITEM_FROM.KINSTONE_GREEN:
      Amount = choose(2, 2, 3);
      break;
  }
}

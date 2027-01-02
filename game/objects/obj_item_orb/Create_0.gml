/// @description obj_item_orb Create Event - Orb

event_inherited();

can_pickup = true;

shadow_offset_y = -2;

switch (from) {
  default:
    item_set_index(choose(ORB.FIRE, ORB.FIRE, ORB.FIRE, ORB.FIRE, ORB.ICE, ORB.ICE, ORB.ICE, ORB.ICE, ORB.FAIRY));
    break;

  case ITEM_FROM.MAGIC_STORE:
    item_set_index(choose(ORB.FIRE, ORB.ICE));
    break;

  case ITEM_FROM.TREASURE_STORE:
    item_set_index(ORB.FAIRY);
    break;
}

if (Index == ORB.FAIRY)
  exit;

switch (from) {
  default:
    Amount = choose(1, 1, 1, 1, 1, 2);
    break;

  case ITEM_FROM.TREASURE:
  case ITEM_FROM.SHOP:
  case ITEM_FROM.KINSTONE_GREEN:
  case ITEM_FROM.MAGIC_STORE:
    Amount = choose(3, 3, 3, 4, 4, 5);
    break;
}

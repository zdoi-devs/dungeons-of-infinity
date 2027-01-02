/// @description obj_inventory_full End Step Event

X = obj_link.x - floor(W / 2);
Y = obj_link.y - y_offset;
H = h_min;

can_consume = false;
can_pickup = false;

if (!instance_exists(item_inst))
  exit;

if (obj_link.item_holding == noone && !obj_link.star_active) {
  can_pickup = item_inst.can_pickup;
  can_consume = item_can_consume(item_inst.class, item_inst.Index);
}

if (can_consume || can_pickup) {
  H = h_min + 9;
  Y -= 8;
}

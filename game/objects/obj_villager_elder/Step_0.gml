/// @description obj_villager_elder Step Event

event_inherited();

if (db_init_grand_child) {
  db_init_grand_child = false;

  db_started_grand_child = true;

  exit;
}

if (db_started_grand_child) {
  if (!instance_exists(global.db_inst)) {
    db_started_grand_child = false;

    switch (response_index) {
      case -1:

        global.paused = true;
        with (obj_link) {
          var _inst = instance_create_layer(x, y, "ObjsHigher_Upper", obj_index_from_item_class(other.item_holding));
          link_hold_up_item(_inst);
        }
        inventory_delete_item_class(ITEM_CLASS.WISH_STONE);
        item_holding = -1;
        response_index = 0;
        alarm[2] = 90;
        break;

      case 0:
        response_index = 1;
        break;
    }
  }
}

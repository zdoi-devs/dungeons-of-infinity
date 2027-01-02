/// @description obj_villager_librarian Step Event

event_inherited();

if (db_init_grand_child) {
  if (item_holding != -1 && global.speedrun && global.inventory.ItemData[ITEM_CLASS.BOOK].Owns[0]) {
    db_init_grand_child = false;
    global.paused = true;
    with (obj_link) {
      inventory_delete_item_class(ITEM_CLASS.BOOK);
      var _inst = instance_create_layer(x, y, "ObjsHigher_Upper", obj_index_from_item_class(other.item_holding));
      link_hold_up_item(_inst);
    }
    item_holding = noone;
    response_index = 1;
    dialogue_skip_once = true;
    exit;
  }

  if (response_index == -1) {
    response_index = global.inventory.ItemData[ITEM_CLASS.BOOK].Owns[0] ? 0 : -1;
  }

  db_init_grand_child = false;

  db_started_grand_child = true;

  exit;
}

if (db_started_grand_child) {
  if (!instance_exists(global.db_inst)) {
    db_started_grand_child = false;

    switch (response_index) {
      case 0:
        global.paused = true;
        with (obj_link) {
          inventory_delete_item_class(ITEM_CLASS.BOOK);
          var _inst = instance_create_layer(x, y, "ObjsHigher_Upper", obj_index_from_item_class(other.item_holding));
          link_hold_up_item(_inst);
        }
        item_holding = noone;
        response_index = 1;
        break;
    }
  }
}

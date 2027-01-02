/// @description obj_villager_mirror_lady Step Event

event_inherited();

if (db_init_grand_child) {
  if (item_holding != -1 && global.speedrun && inventory_item_exists(ITEM_CLASS.MIRROR)) {
    db_init_grand_child = false;
    global.paused = true;
    with (obj_link) {
      var _inst = instance_create_layer(x, y, "ObjsHigher_Upper", obj_index_from_item_class(other.item_holding));
      link_hold_up_item(_inst);
    }
    inventory_delete_item_class(ITEM_CLASS.MIRROR);
    item_holding = -1;
    response_index = 1;
    dialogue_skip_once = true;
  }
  if (response_index == -1) {
    response_index = inventory_item_exists(ITEM_CLASS.MIRROR) ? 0 : -1;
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
        if (global.db_exit_code == 1) {
          npc_set_response(2);
        } else {
          npc_set_response(3);
        }
        break;

      case 2:
        global.paused = true;
        with (obj_link) {
          var _inst = instance_create_layer(x, y, "ObjsHigher_Upper", obj_index_from_item_class(other.item_holding));
          link_hold_up_item(_inst);
        }
        inventory_delete_item_class(ITEM_CLASS.MIRROR);
        item_holding = -1;
        response_index = 1;
        break;

      case 3:
        response_index = -1;
        break;
    }
  }
}

/// @description obj_villager_shop_keeper_foods Step Event - Shop keeper of the food store

event_inherited();

if (db_init_grand_child) {
  if (response_index == -1) {
    response_index = global.item_data[obj_item_mirror].Owns[0] ? 0 : -1;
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
        inventory_delete_obj(obj_item_mirror);
        with (obj_link) {
          var _inst = instance_create_layer(x, y, "ObjsHigher_Upper", other.item_holding);
          link_hold_up_item(_inst);
        }
        item_holding = noone;
        response_index = 1;
        break;

      case 3:
        response_index = -1;
        break;
    }
  }
}

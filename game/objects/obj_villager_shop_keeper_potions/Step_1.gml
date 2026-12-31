/// @description obj_villager_shop_keeper_potions Begin Step Event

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
        inventory_delete_obj(obj_item_mushroom);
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

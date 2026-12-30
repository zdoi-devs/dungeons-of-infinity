/// @description obj_shop Step Event

if (db_init) {
  global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box);

  global.db_inst.script = db_script;
  db_init = false;
  db_started = true;
}

if (db_started) {
  if (!instance_exists(global.db_inst)) {
    switch (global.db_exit_code) {
      case 1:
        rupees_add(-obj_link.shop_item_look.price_modified);

        if (INVENTORY_ITEM_IS_EQUIPED) {
          if (INVENTORY_EQUIPED_ITEM.ItemClass == ITEM_CLASS.COUPON) {
            if (obj_link.shop_item_look.price_coupon_applied) {
              INVENTORY_EQUIPED_ITEM.Amount--;
              if (INVENTORY_EQUIPED_ITEM.Amount <= 0)
                inventory_delete_slot(INVENTORY_EQUIPED_SLOT);
              inventory_update();
            }
          }
        }

        if (obj_link.shop_item_look.object_index == obj_item_treasure) {
          link_hold_up_item(obj_link.shop_item_look, obj_link.shop_item_look.from, false);
          treasure_open(obj_link.shop_item_look);
        } else {
          link_hold_up_item(obj_link.shop_item_look, obj_link.shop_item_look.from);
        }

        global.paused = true;

        items_sold++;

        break;
    }

    db_started = false;
  }
}

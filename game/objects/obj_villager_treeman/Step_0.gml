/// @description obj_villager_treeman Step Event

event_inherited();

if (transform_init && obj_link.state == LINK_STATE.IDLE) {
  alarm[2] = 40;
  transform_init = false;
}

if (transform_flash) {
  transform_flash_color = (transform_flash_color + 1) mod 5;
}

if (transform) {
  if (image_index >= image_number - 1) {
    obj_set_image_speed(0);
    transform = false;
    transformed = true;
    alarm[5] = 45;
  }
}

if (db_init_grand_child) {
  if (global.speedrun && transformed && item_holding != -1 && inventory_item_exists(ITEM_CLASS.POWDER)) {
    db_init_grand_child = false;
    global.paused = true;
    with (obj_link) {
      var _inst = instance_create_layer(x, y, "ObjsHigher_Upper", obj_index_from_item_class(other.item_holding));
      link_hold_up_item(_inst);
    }
    inventory_delete_item_class(ITEM_CLASS.POWDER);
    item_holding = -1;
    response_index = 4;
    dialogue_skip_once = true;
    exit;
  }

  if (response_index == -1) {
    response_index = transformed ? 0 : -1;
  }

  if (response_index == 1 && !inventory_item_exists(ITEM_CLASS.POWDER))
    response_index = 5;

  if (response_index == 5 && inventory_item_exists(ITEM_CLASS.POWDER))
    response_index = 1;

  db_init_grand_child = false;

  db_started_grand_child = true;

  exit;
}

if (db_started_grand_child) {
  if (!instance_exists(global.db_inst)) {
    db_started_grand_child = false;

    switch (response_index) {
      case 0:
        npc_set_response(1);
        break;

      case 1:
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
        inventory_delete_item_class(ITEM_CLASS.POWDER);
        item_holding = -1;
        response_index = 4;
        break;

      case 3:
        response_index = 1;
        break;

      case 4:
        break;
    }
  }
}

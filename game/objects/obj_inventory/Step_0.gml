/// @description obj_inventory Step Event

link_pause_hit_flashing_timer();

if (global.inventory.Bags[INVENTORY_BAG.MAIN].Status == INVENTORY_BAG_STATUS.CLOSING)
  exit;

if (!db_started && !instance_exists(global.db_inst)) {
  if (menu_enable)
    inventory_step_item_menu();
  else
    inventory_step_slots();
}

// Info was picked in the item menu
if (db_init) {
  global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box);
  global.db_inst.depth = depth - 1;
  global.db_inst.Y = global.inventory.DialogueBox_Y;

  global.db_inst.script = db_script;
  db_init = false;
  db_started = true;
}

if (db_started && !instance_exists(global.db_inst))
  db_started = false;

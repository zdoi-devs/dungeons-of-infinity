/// @description obj_pop_machine Step Event

if (db_init) {
  global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box);

  global.db_inst.script = db_script;

  db_init = false;
  db_started = true;
}

if (db_started) {
  if (!instance_exists(global.db_inst)) {
    if (global.db_exit_code == 1) {
      global.paused = true;

      var _inst = instance_create_layer(x, y, "ObjsHigher_Upper", obj_item_pop);

      link_hold_up_item(_inst);

      rupees_add(-POP_MACHINE_COST);

      cans--;
    }
    db_started = false;
  }
}

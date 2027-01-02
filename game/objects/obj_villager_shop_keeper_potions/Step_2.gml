/// @description obj_villager_shop_keeper_potions End Step Event

if (db_init && !db_delay && !dialogue_ignore) {
  if (dialogue_skip_once) {
    dialogue_skip_once = false;
    db_init_done = false;
    db_init = false;
    exit;
  }

  if (!db_init_done) {
    db_init_child = true;
    db_init_grand_child = true;
    exit;
  }
  db_init_done = false;

  if (dialogue_get_current_sentence() != "") {
    global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box);
    global.db_inst.script = db_script;
    db_started = true;
    db_init = false;
  }
}

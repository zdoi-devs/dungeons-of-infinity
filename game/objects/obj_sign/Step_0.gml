/// @description obj_sign Step Event

if (db_init) {
  if (dialogue != "") {
    global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box);
    global.db_inst.script = db_script;
    global.db_inst.center_text = true;
    db_started = true;
  }
  db_init = false;
}

if (db_started) {
  if (!instance_exists(global.db_inst)) {
    db_started = false;
  }
}

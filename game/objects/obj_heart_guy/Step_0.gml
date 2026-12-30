/// @description obj_heart_guy Step Event

if (db_init) {
  global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box);

  global.db_inst.script = db_script;

  db_init = false;
  db_started = true;
}

if (db_started) {
  if (!instance_exists(global.db_inst)) {
    if (global.db_exit_code == 1) {
      disappear = true;
      with (obj_link)
        link_update_state(LINK_STATE.TREASURE_OPENING);
      global.paused = true;
    }
    db_started = false;
  }
}

if (!disappeared) {
  flying_frame += 0.125;
  z += (sin(flying_frame) * 0.4);
}

if (disappear) {
  instance_create_layer(x, y - z - 8, "ObjsHigher_Upper", obj_poof);

  alarm[0] = 30;
  disappear = false;
  disappeared = true;
}

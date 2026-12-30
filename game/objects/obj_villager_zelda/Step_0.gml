/// @description obj_villager_zelda Step Event

event_inherited();

if (db_init_grand_child) {
  db_init_grand_child = false;

  db_started_grand_child = true;

  exit;
}

if (db_started_grand_child) {
  if (!instance_exists(global.db_inst)) {
    db_started_grand_child = false;

    response_index = 0;
  }
}

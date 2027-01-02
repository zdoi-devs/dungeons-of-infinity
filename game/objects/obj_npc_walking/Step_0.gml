/// @description obj_npc_walking Step Event

if (db_init_child) {
  npc_update_state(NPC_STATE.IDLE);
  image_index = 0;
  dir = dir_face_link();
  npc_update_dir();

  db_init_child = false;

  db_started_child = true;

  db_init_done = true;

  exit;
}

if (db_started_child) {
  if (!instance_exists(global.db_inst)) {
    db_started_child = false;
    npc_update_state(NPC_STATE.IDLE);
    alarm[0] = irandom_range(45, 75);
  }
}

if (can_pause_obj)
  PAUSE_OBJ;

switch (state) {
  case NPC_STATE.WALKING:

    x += vx;
    y += vy;
    var _dest_x = path_x[path[path_index_to]];
    var _dest_y = path_y[path[path_index_to]];
    if ((vx > 0 && x >= _dest_x) || (vx < 0 && x <= _dest_x) || (vy > 0 && y >= _dest_y) || (vy < 0 && y <= _dest_y)) {
      x = _dest_x;
      y = _dest_y;

      npc_set_next_path_index();
      npc_update_state(NPC_STATE.IDLE);

      alarm[0] = irandom_range(45, 75);
    }

    break;
}

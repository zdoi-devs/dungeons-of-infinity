/// @description obj_npc_sitting Step Event

if (db_init_child) {
  db_init_child = false;

  db_init_done = true;

  exit;
}

var _dist_check = distance_to_object(obj_link) < look_dist;

if (_dist_check && spr_up > -1 || (_dist_check && spr_up == -1 && y <= obj_link.y + 6)) {
  dir = dir_face_link();
  look_at_link = true;
  alarm[1] = -1;
} else {
  if (alarm[1] == -1) {
    if (look_at_link) {
      alarm[1] = 45;
    } else {
      dir = main_dir;
    }
  }
}

npc_update_dir();

/// @description obj_villager_chess_player Step Event

if (db_started) {
  if (!instance_exists(global.db_inst)) {
    if (global.db_exit_code == 1) {
      instance_create_layer(x - 12, y - 100, "ObjsHigher_Upper", obj_chess_board);
    }
    db_started = false;
  } else {
    exit;
  }
}

if (offer_game) {
  msg_box(text_get("chess_player.ask"), true);
  offer_game = false;
  db_started = true;
}

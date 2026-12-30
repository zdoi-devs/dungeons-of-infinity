/// @description obj_dead_guy Step Event

// Feather disable GM2064
if (db_init) {
  global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box);

  global.db_inst.script = db_script;

  db_init = false;
  db_started = true;
}

var _inst;
if (db_started) {
  if (!instance_exists(global.db_inst)) {
    if (global.db_exit_code == 1) {
      global.paused = true;

      if (!global.cursed && chance_roll(CHANCE_CURSE_DEAD_GUY)) {
        instance_create_layer(x, y - 18, "ObjsHighest", obj_cursed);
      } else {
        if (item_holding == RANDOM_ITEM) {
          _inst = instance_create_layer(x, y, "ObjsHigher_Upper", obj_index_from_item_class(probs_random_item_class(ITEM_FROM.TREASURE)), { from: ITEM_FROM.TREASURE });

          // If item is revival pendant, just set it as a large magic(a dead guy would have been revised if he had it)
          if (_inst.object_index == obj_item_pendant && _inst.Index == PENDANT.REVIVAL) {
            instance_destroy(_inst);
            _inst = instance_create_layer(x, y, "ObjsHigher_Upper", obj_item_magic_large, { from: ITEM_FROM.TREASURE });
          }

          if (item_valid(_inst.class, _inst.Index)) {
            link_hold_up_item(_inst);
          } else {
            instance_destroy(_inst);
            item_holding = -1;
          }
        }

        if (item_holding == -1)
          msg_box(text_get("dead_guy.no_loot"));
      }

      item_holding = -1;
    }
    db_started = false;
  }
}

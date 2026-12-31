/// @description obj_prisoner Begin Step Event

if (db_started) {
  state = PRISONER_STATE.TALKING;

  if (!instance_exists(global.db_inst)) {
    alarm[0] = 60;

    var _inst;
    switch (Index) {
      case PRISONER.JUSTIN:

        if (dialogue_sentence == 3) {
          global.paused = true;

          _inst = instance_create_layer(x, y, "ObjsHigher_Upper", obj_item_rupee);
          link_hold_up_item(_inst, ITEM_FROM.KINSTONE_GREEN);

          gave_rupees = true;
        }
        break;

      case PRISONER.LETTER:

        // Letter
        if (global.db_exit_code == 1) {
          global.paused = true;

          _inst = instance_create_layer(x, y, "ObjsHigher_Upper", obj_item_letter);
          link_hold_up_item(_inst);

          gave_letter = true;
        }
        break;

      case PRISONER.ASLEEP:
        state = PRISONER_STATE.SITTING;
        break;
    }

    db_started = false;
  }
}

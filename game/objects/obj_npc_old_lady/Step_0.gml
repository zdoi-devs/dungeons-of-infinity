/// @description obj_npc_old_lady Step Event

switch (state) {
  case NPC_STATE_OLD_LADY.SLEEPING:
    if (wake_init) {
      alarm[0] = ani_delay;
      state = NPC_STATE_OLD_LADY.WAKING;
    }
    break;

  case NPC_STATE_OLD_LADY.WAKING:
    break;

  case NPC_STATE_OLD_LADY.AWAKE:
    break;

  case NPC_STATE_OLD_LADY.LETTER:
  case NPC_STATE_OLD_LADY.REWARD:
  case NPC_STATE_OLD_LADY.FAREWELL:
}

if (turning_grey && !global.paused) {
  turning_grey_alpha += 0.0022;
  if (turning_grey_alpha > 1)
    turning_grey_alpha = 1;
}

if (db_init) {
  if (!global.speedrun) {
    global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box);

    switch (state) {
      case NPC_STATE_OLD_LADY.AWAKE:
        global.db_inst.script = db_script_awake;
        break;
      case NPC_STATE_OLD_LADY.LETTER:
        global.db_inst.script = db_script_letter;
        break;
      case NPC_STATE_OLD_LADY.FAREWELL:
        global.db_inst.script = db_script_farewell;
        break;
    }
    db_started = true;
  } else {
    if (inventory_item_exists(ITEM_CLASS.LETTER)) {
      image_index = 1;
      delivered_letter = true;
      inventory_delete_item_class(ITEM_CLASS.LETTER);
      var _inst = item_spawn(ITEM_CLASS.RUPEE, obj_link.x, obj_link.y, ITEM_FROM.LARGE_TREASURE, ITEM_SPAWN_TYPE.NONE, UPPER);
      link_hold_up_item(_inst, ITEM_FROM.LARGE_TREASURE);
    } else {
      wake_init = false;
      wake_head_frame = 0;
      image_index = 0;
      state = NPC_STATE_OLD_LADY.SLEEPING;
      global.paused = false;
      with (obj_link) {
        link_update_state(LINK_STATE.STANDING);
      }
    }
  }
  db_init = false;
}

if (db_started) {
  if (!instance_exists(global.db_inst)) {
    switch (state) {
      case NPC_STATE_OLD_LADY.AWAKE:

        image_index = 1;
        if (global.db_exit_code == 1) {
          delivered_letter = true;

          inventory_delete_item_class(ITEM_CLASS.LETTER);
          var _inst = item_spawn(ITEM_CLASS.RUPEE, obj_link.x, obj_link.y, ITEM_FROM.LARGE_TREASURE, ITEM_SPAWN_TYPE.NONE, UPPER);

          link_hold_up_item(_inst, ITEM_FROM.LARGE_TREASURE);

          alarm[1] = 90;
          alarm[2] = 200;
        } else {
          alarm[2] = 30;
          wake_init = false;
          wake_head_frame = 0;
          state = NPC_STATE_OLD_LADY.SLEEPING;
        }
        break;

      case NPC_STATE_OLD_LADY.LETTER:
        alarm[3] = 60;
        global.paused = true;
        with (obj_link) {
          link_update_state(LINK_STATE.IDLE);
          facing = DIR_LEFT;
          link_update_sprites();
        }
        break;

      case NPC_STATE_OLD_LADY.FAREWELL:

        break;
    }

    db_started = false;
  }
}

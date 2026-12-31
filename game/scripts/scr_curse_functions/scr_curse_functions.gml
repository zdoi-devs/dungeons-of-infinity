/// @function generate_curse()
/// @desc Curses Link with a random effect and picks the task that lifts it. Effects and tasks that cannot
/// work with the active challenges are left out.
function generate_curse() {
  var _curse_effect_list = ds_list_create_sequence(0, ENUM_COUNT_CURSE_EFFECTS - 1);
  var _curse_task_list = ds_list_create_sequence(0, ENUM_COUNT_CURSE_TASKS - 1);

  // Remove any effect or task that doesn't apply based on challenges
  if (global.challenges[CHALLENGES.NO_MAP]) {
    ds_list_find_delete(_curse_effect_list, CURSE_EFFECTS.MAP_NOT_VISIBLE);
  }

  // Remove effects that would be boring depending on things like lack of inventory, att/def points, etc

  if (!inventory_item_exists(ITEM_CLASS.PENDANT))
    ds_list_find_delete(_curse_effect_list, CURSE_EFFECTS.PENDANTS_NO_WORK);

  if (!inventory_item_exists(ITEM_CLASS.CAPE) &&
    !inventory_item_exists(ITEM_CLASS.MEDALLION) &&
    !inventory_item_exists(ITEM_CLASS.ROD) &&
    !inventory_item_exists(ITEM_CLASS.RING) &&
    !inventory_item_exists(ITEM_CLASS.CANE)) {
    ds_list_find_delete(_curse_effect_list, CURSE_EFFECTS.MAGIC_USES_DOUBLE);
    ds_list_find_delete(_curse_effect_list, CURSE_EFFECTS.MAGIC_NO_VALUE);
  }

  // If attack and/or defense points aren't enough to reduce, then don't use these effects
  if (obj_link.attack_points <= CURSE_ATT_DEF_REDUCTION)
    ds_list_find_delete(_curse_effect_list, CURSE_EFFECTS.ATTACK_REDUCED);
  if (obj_link.defense_points < CURSE_ATT_DEF_REDUCTION)
    ds_list_find_delete(_curse_effect_list, CURSE_EFFECTS.DEFENSE_REDUCED);

  // Remove the last used curse effect if there's more than 1 to choose from, to give the player some variety
  if (ds_list_size(_curse_effect_list) > 1 && global.curse_last_effect != -1) {
    ds_list_find_delete(_curse_effect_list, global.curse_last_effect);
  }

  ds_list_shuffle(_curse_effect_list);

  if (DEBUG) {
    global.curse_effect = _curse_effect_list[| 0];
  } else {
    global.curse_effect = _curse_effect_list[| 0];
  }
  global.curse_effect_str = text_get(global.curse_effect_str_array[global.curse_effect], [CURSE_ATT_DEF_REDUCTION]);
  global.curse_last_effect = global.curse_effect;

  // Specific effects can't have any task, some don't make sense like ShopsNoSell and CURSE_TASKS.BUY together
  switch (global.curse_effect) {
    case CURSE_EFFECTS.SHOPS_MAX_PRICE:
    case CURSE_EFFECTS.SHOPS_NO_SELL:
    case CURSE_EFFECTS.RUPEES_NO_VALUE:
      ds_list_find_delete(_curse_task_list, CURSE_TASKS.BUY);
      break;
  }

  // Don't use the treasure task if there's other treasures in the room.
  if (instance_number(obj_item_treasure) > 1)
    ds_list_find_delete(_curse_task_list, CURSE_TASKS.TREASURES);

  // Remove the last used curse task if there's more than 1 to choose from, to give the player some variety
  if (ds_list_size(_curse_task_list) > 1 && global.curse_last_task != -1) {
    ds_list_find_delete(_curse_task_list, global.curse_last_task);
  }

  ds_list_shuffle(_curse_task_list);
  if (DEBUG) {
    global.curse_task = _curse_task_list[| 0];
  } else {
    global.curse_task = _curse_task_list[| 0];
  }
  global.curse_last_task = global.curse_task;

  ds_list_destroy(_curse_effect_list);
  ds_list_destroy(_curse_task_list);

  var _text_key;
  switch (global.curse_task) {
    case CURSE_TASKS.KILL:
      global.curse_task_count = choose(15, 20, 25, 30, 35, 40, 45, 50);
      global.curse_task_str = text_get("curse.task.kill", [global.curse_task_count]);
      break;

    case CURSE_TASKS.TREASURES:
      global.curse_task_count = choose(2, 3, 3, 3, 4, 4, 5);
      global.curse_task_str = text_get("curse.task.treasures", [global.curse_task_count]);
      break;

    case CURSE_TASKS.BUY:
      global.curse_task_count = choose(1, 1, 1, 1, 2, 2, 3);
      global.curse_task_str = text_get(global.curse_task_count == 1 ? "curse.task.buy_one" : "curse.task.buy_many", [global.curse_task_count]);
      break;

    case CURSE_TASKS.COLLECT:

      // Make a list of the items you may have to collect. Some effects will cause some items to be removed from the list. At the end, randomly pick an item from the list for the collect task
      var _item_list = ds_list_create();
      ds_list_add(_item_list, ITEM_CLASS.RUPEE, ITEM_CLASS.RUPEE, ITEM_CLASS.RUPEE, ITEM_CLASS.HEART, ITEM_CLASS.HEART, ITEM_CLASS.HEART, ITEM_CLASS.HEART_PIECE);

      switch (global.curse_effect) {
        case CURSE_EFFECTS.RUPEES_NO_VALUE:
          ds_list_find_delete_all(_item_list, ITEM_CLASS.RUPEE);
          ds_list_find_delete_all(_item_list, ITEM_CLASS.HEART_PIECE); // Don't use heart piece as item to collect when rupees aren't worth anything because you will most likely need to buy the heart and might not have enough rupees
          break;

        case CURSE_EFFECTS.HEARTS_REDUCE_HEALTH:
          ds_list_find_delete_all(_item_list, ITEM_CLASS.HEART);
          break;
      }

      if (!item_allowed(ITEM_CLASS.HEART_PIECE, 0, ITEM_FROM.ANYWHERE))
        ds_list_find_delete_all(_item_list, ITEM_CLASS.HEART_PIECE);

      // Remove the last used curse item if there's more than 1 to choose from, to give the player some variety
      if (ds_list_size(_item_list) > 1 && global.curse_last_task_item != -1) {
        ds_list_find_delete(_item_list, global.curse_last_task_item);
      }

      ds_list_shuffle(_item_list);
      global.curse_task_item = _item_list[| 0];
      global.curse_last_task_item = global.curse_task_item;
      ds_list_destroy(_item_list);

      switch (global.curse_task_item) {
        case ITEM_CLASS.RUPEE:
          global.curse_task_count = irandom_range(2, 5) * 20;
          _text_key = "curse.task.collect_rupees";
          break;
        case ITEM_CLASS.HEART:
          global.curse_task_count = irandom_range(5, 10);
          _text_key = "curse.task.collect_hearts";
          break;
        case ITEM_CLASS.HEART_PIECE:
          global.curse_task_count = 1;
          _text_key = "curse.task.collect_heart_container";
          break;
      }

      global.curse_task_str = text_get(_text_key, [global.curse_task_count]);
      break;
  }

  link_update_attack_defence();
}

/// @function curse_check(_curse_effect)
/// @desc Checks whether Link has a certain curse.
/// @param {Enum.CURSE_EFFECTS} _curse_effect Curse to look for
/// @return {Bool} True if that curse is active
function curse_check(_curse_effect) {
  return global.cursed && global.curse_effect == _curse_effect;
}

/// @function curse_check_task(_task, [_item_class], [_amount])
/// @desc Counts progress towards the task that lifts the curse, and lifts it when the task is done.
/// @param {Enum.CURSE_TASKS} _task Task that was just performed
/// @param {Enum.ITEM_CLASS} [_item_class] Item involved, or -1 for any
/// @param {Real} [_amount] How much progress was made
/// @return {Bool} True if the curse was lifted
function curse_check_task(_task, _item_class = -1, _amount = 1) {
  if (global.cursed) {
    if (global.curse_task == _task && (_item_class == -1 || _item_class == global.curse_task_item)) {
      global.curse_task_count -= _amount;

      if (global.curse_task_count <= 0) {
        global.curse_task_count = 0;

        if (obj_link.state == LINK_STATE.STAR) {
          obj_link.uncurse_after_star = true;
          return false;
        } else {
          msg_box(text_get("curse.task_completed"),,, curse_done);
        }

        return true;
      }
    }
  }

  return false;
}

/// @function curse_done()
/// @desc Lifts the curse and undoes its effect.
function curse_done() {
  global.cursed = false;

  link_update_attack_defence();

  if (global.curse_effect == CURSE_EFFECTS.TOUGH_ENEMIES) {
    // Put enemy energies back to normal

    with (obj_enemy) {
      var _old_energy = energy;
      var _new_energy_index = max(energy_index - 1, 0);
      enemy_set_energy(_new_energy_index);
      energy = min(_old_energy, energy);
    }
    with (obj_boss_lanmola_c) { // Special case for Lanmola boss
      energy_index--;
      energy_max = enemy_get_max_energy(energy_index);
      energy[0] = min(energy[0], energy_max);
      energy[1] = min(energy[1], energy_max);
      energy[2] = min(energy[2], energy_max);
    }
  }
}

/// @function cheat_give_item(_cheat)
/// @desc Gives Link the item of a cheat, handling upgrades, ownership and containers. Skips items Link
/// already owns or has already received.
/// @self Id.Instance
/// @param {Struct} _cheat Entry of global.cheat_list
function cheat_give_item(_cheat) {
  var _item_class = _cheat.item;
  var _data = global.inventory.ItemData[_item_class];
  var _is_upgrade = global.item_data[_item_class].Type == ITEM_TYPE.INV_UPG;
  var _index = _cheat[$ "Index"] ?? (_is_upgrade ? _data.Index_Max : 0);

  // Already owned (e.g. a continued game where the cheat was applied before)
  if (_is_upgrade ? _data.Index >= _index : _data.Owns[_index])
    return;

  switch (_item_class) {
    case ITEM_CLASS.ARROW_QUIVER:
      cheat_give_container(ITEM_CLASS.ARROW_QUIVER, ITEM_CLASS.ARROWS);
      break;
    case ITEM_CLASS.BOMB_BAG:
      cheat_give_container(ITEM_CLASS.BOMB_BAG, ITEM_CLASS.BOMBS);
      break;
    default:
      if (item_get(_item_class, _index))
        break;

      // No free slot. Items like the Moon Pearl, Master Key and pendants only work by being owned, so they're
      // Owned without taking a slot (shops/treasures check ownership, so no duplicates will show up either)
      if (global.item_data[_item_class].Type == ITEM_TYPE.INV_BOOL) {
        _data.Owns[_index] = true;
        if (_item_class == ITEM_CLASS.PENDANT && _index == PENDANT.SECRETS)
          obj_hud.check_pendent_secret = true;
      }
      break;
  }
}

/// @function cheat_give_container(_container_class, _ammo_class)
/// @desc Gives Link the quiver or bomb bag and moves matching ammunition from the inventory slots into
/// it. Arrows that do not fit stay in their slots; extra bombs are removed so inventory_update does not
/// overwrite the existing stack.
/// @self Id.Instance
/// @param {Enum.ITEM_CLASS} _container_class Item class of the container
/// @param {Enum.ITEM_CLASS} _ammo_class Item class of the ammunition that goes in the container
function cheat_give_container(_container_class, _ammo_class) {
  var _is_quiver = _container_class == ITEM_CLASS.ARROW_QUIVER;
  var _capacity = _is_quiver ? MAX_ARROWS_QUIVER : MAX_BOMBS_BAG;
  var _moved = 0;

  for (var _bag_index = 0; _bag_index < INVENTORY_BAGS; _bag_index++) {
    var _bag = global.inventory.Bags[_bag_index];
    for (var i = 0; i < _bag.SlotCount; i++) {
      var _slot = _bag.Slots[i];
      if (_slot.ItemClass != _ammo_class)
        continue;

      var _take = _is_quiver ? min(_slot.Amount, _capacity - _moved) : _slot.Amount;
      _moved += _take;
      _slot.Amount -= _take;
      if (_slot.Amount <= 0)
        inventory_delete_slot([_bag_index, i]);
    }
  }
  _moved = min(_moved, _capacity);

  // Zeroed so the quiver doesn't convert the arrows itself (it would delete one of the slots kept above)
  global.inventory.ItemData[_ammo_class].Amount[0] = 0;
  item_get(_container_class);

  if (_is_quiver)
    global.inventory.ItemData[ITEM_CLASS.ARROWS].Amount[0] = _moved;
  else if (_moved > 0)
    inventory_add(ITEM_CLASS.BOMBS, 0, _moved);
}

/// @function cheat_fill_ammo(_ammo_class, _container_class)
/// @desc Fills ammunition to its maximum for the infinite arrows and bombs cheats. If there is no stack
/// and no free slot, Link gets the container instead.
/// @self Id.Instance
/// @param {Enum.ITEM_CLASS} _ammo_class Item class of the ammunition that goes in the container
/// @param {Enum.ITEM_CLASS} _container_class Item class of the container
function cheat_fill_ammo(_ammo_class, _container_class) {
  if (!global.inventory.ItemData[_container_class].Owns[0]) {
    var _slot = inventory_find_available_slot(_ammo_class, 0);
    if (_slot[0] == -1 || _slot[1] == -1)
      cheat_give_container(_container_class, _ammo_class);
  }
  item_get(_ammo_class, 0, inventory_max_amount(_ammo_class));
}

/// @function init_gameplay_cheats()
/// @desc Applies every enabled cheat to Link when a game starts or continues. Containers are given before
/// other items.
/// @self Id.Instance
function init_gameplay_cheats() {
  /// Item cheats
  // Containers first, then everything else in list order
  for (var _pass = 0; _pass < 2; _pass++) {
    for (var i = 0; i < array_length(global.cheat_list); i++) {
      var _cheat = global.cheat_list[i];
      if (_cheat[$ "item"] == undefined || !cheat_on(_cheat.key))
        continue;
      if (cheat_is_container(_cheat.item) == (_pass == 0))
        cheat_give_item(_cheat);
    }
  }

  // Inf. Health
  if (cheat_on("Cheat_Inf_Health")) {
    global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount = 16;
    LINK_HEALTH = global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount;
  }

  // Inf. Magic
  if (cheat_on("Cheat_Inf_Magic")) {
    global.inventory.ItemData[ITEM_CLASS.MAGIC].Amount = MAGIC_AMOUNT_MAX;
  }

  /// Inf. Rupees
  // Transactions still happen, but rupees_add keeps the total here
  if (cheat_on("Cheat_Inf_Rupees")) {
    global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount = CHEAT_INF_RUPEES;
    obj_hud.add_rupees = 0;
  }

  /// Inf. Keys
  // Using a key is skipped in item_consume
  if (cheat_on("Cheat_Inf_Keys")) {
    global.inventory.ItemData[ITEM_CLASS.KEY].Amount = MAX_KEYS;
  }

  /// Inf. Arrows / Bombs
  // Done after the item cheats, since they may need a free slot.
  // Shooting (LINK_STATE.BOW) and placing bombs (inventory_use_item) don't use any, and Pikits can't steal them.
  if (cheat_on("Cheat_Inf_Arrows"))
    cheat_fill_ammo(ITEM_CLASS.ARROWS, ITEM_CLASS.ARROW_QUIVER);
  if (cheat_on("Cheat_Inf_Bombs"))
    cheat_fill_ammo(ITEM_CLASS.BOMBS, ITEM_CLASS.BOMB_BAG);
}

/// @function debug_check_keys()
/// @desc Runs the debug shortcuts of the keyboard.
/// @self Id.Instance
function debug_check_keys() {
  if (DEBUG) {
    if (restart) {
      with (obj_link) {
        link_update_state(LINK_STATE.STANDING);
      }
      global.paused = false;
      dungeon_init_level(global.level.Index);
      restart = false;
      exit;
    }

    if (keyboard_check_pressed(ord("R"))) {
      if (keyboard_check(vk_shift)) {
        game_restart();
        exit;
      }

      restart = true; // Only resart a frame later above, we need to reactivate all objects in order to destroy them, which is done in obj_game End Draw event
    } else if (keyboard_check(vk_control) && keyboard_check(ord("R"))) {
      restart = true;
    }

    if (mouse_check_button(mb_left)) {
      var _mouse = window_get_mouse_pos();
      var _inst = instance_create_layer(_mouse.x, _mouse.y, "Objs_Upper", obj_item_stopwatch);
      ////	//sound_play(SND_HEART_CONTAINER);
    }

    if (keyboard_check_pressed(vk_f2)) {
      global.users[global.user_index].Prefs[PREF.CRT] = !global.users[global.user_index].Prefs[PREF.CRT];

      user_save();
    }

    if (keyboard_check_pressed(ord("S")))
      obj_render.Stats = !obj_render.Stats;

    if (keyboard_check_pressed(ord("L")))
      global.global_lighting = !global.global_lighting;

    if (keyboard_check_pressed(ord("B"))) {
      item_spawn(ITEM_CLASS.CRYSTAL, -100, -100, ITEM_FROM.ENEMY, ITEM_SPAWN_TYPE.DROP_SKY, UPPER);
    }

    if (keyboard_check_pressed(ord("H"))) {
      with (obj_link) {
        item_get(ITEM_CLASS.HEART);
      }
    }
    if (keyboard_check_pressed(ord("O")))
      global.inventory.ItemData[ITEM_CLASS.COMPASS].Owns[0] = !global.inventory.ItemData[ITEM_CLASS.COMPASS].Owns[0];
    if (keyboard_check_pressed(ord("P")))
      global.inventory.ItemData[ITEM_CLASS.MAP].Owns[0] = !global.inventory.ItemData[ITEM_CLASS.MAP].Owns[0];
    if (keyboard_check_pressed(ord("C")))
      global.clip = !global.clip;

    if (keyboard_check_pressed(ord("K")))
      item_consume(ITEM_CLASS.KEY, 0, 1);

    if (keyboard_check_pressed(vk_apostrophe)) {
      global.inventory.ItemData[ITEM_CLASS.TUNIC].Index = (global.inventory.ItemData[ITEM_CLASS.TUNIC].Index + 1) mod 4;
    }
    if (keyboard_check_pressed(vk_fslash)) {
      global.inventory.ItemData[ITEM_CLASS.TUNIC].Index--;
      if (global.inventory.ItemData[ITEM_CLASS.TUNIC].Index < 0)
        global.inventory.ItemData[ITEM_CLASS.TUNIC].Index = 3;
    }

    if (keyboard_check(vk_home))
      rupees_add(5, false);
    if (keyboard_check(vk_end))
      rupees_add(-5, false);

    if (keyboard_check_pressed(vk_pageup))
      health_add(0.25);
    if (keyboard_check_pressed(vk_pagedown))
      health_add(-0.25);

    if (keyboard_check_pressed(vk_f3)) {
      view_visible[4] = !view_visible[4];
    }

    if (keyboard_check_pressed(vk_f7)) {
      with (obj_wall)
        visible = !visible;
    }

    if (keyboard_check_pressed(vk_f8)) {
      with (obj_prob_stats) {
        visible = !visible;
        if (visible)
          reset = true;
      }
      with (obj_treasure_limiter) {
        visible = !visible;
      }
    }
    if (keyboard_check_pressed(vk_f9)) {
      with (obj_prob_stats) {
        reset = true;
      }
    }

    if (keyboard_check_pressed(vk_f10)) {
      global.show_link_mask = !global.show_link_mask;
    }

    if (keyboard_check_pressed(vk_f11)) {
      global.swordless = !global.swordless;
    }

    if (keyboard_check_pressed(vk_f12)) {
      global.deactivate_objs = !global.deactivate_objs;
    }
  }
}

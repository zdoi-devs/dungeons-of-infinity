// Feather disable GM2064

/// @function shop_create_item(_slot)
/// @desc Picks and creates the item for a slot of the shop.
/// @self Id.Instance
/// @param {Real} _slot Slot of the shop
/// @return {Id.Instance} The item
function shop_create_item(_slot) {
  var _item_index = -1;

  var _item_from = ITEM_FROM.SHOP;

  var _item_class;
  switch (shop_type) {
    case SHOP_TYPES.VARIOUS:

      _item_class = probs_random_item_class(ITEM_FROM.SHOP);

      if (global.swordless) {
        if (_item_class != ITEM_CLASS.BOW && item_allowed(ITEM_CLASS.BOW)) {
          if (chance_roll(CHANCE_SPAWN_SHOP_BOW_SWORDLESS))
            _item_class = ITEM_CLASS.BOW;
        }
      } else {
        if (_item_class != ITEM_CLASS.SWORD && item_allowed(ITEM_CLASS.SWORD)) {
          if (chance_roll(CHANCE_SPAWN_SHOP_SWORD))
            _item_class = ITEM_CLASS.SWORD;
        }
      }

      break;

    case SHOP_TYPES.WEAPONS:
      _item_from = ITEM_FROM.WEAPON_STORE;
      _item_class = probs_random_item_class(ITEM_FROM.WEAPON_STORE);
      break;
    case SHOP_TYPES.FOODS:
      _item_from = ITEM_FROM.FOOD_STORE;
      _item_class = probs_random_item_class(ITEM_FROM.FOOD_STORE);
      if (_item_class == ITEM_CLASS.POTION)
        _item_index = POTION.MILK;
      break;
    case SHOP_TYPES.POTIONS:
      _item_class = chance_roll(0.85) ? ITEM_CLASS.POTION : ITEM_CLASS.MAGIC_LARGE;
      if (_item_class == ITEM_CLASS.POTION)
        _item_index = choose(POTION.HEALTH, POTION.HEALTH_MAGIC, POTION.MAGIC, POTION.ANTIDOTE);
      break;
    case SHOP_TYPES.TREASURES:
      _item_from = ITEM_FROM.TREASURE_STORE;
      _item_class = probs_random_item_class(_item_from);
      break;
    case SHOP_TYPES.MAGIC:
      _item_from = ITEM_FROM.MAGIC_STORE;
      _item_class = probs_random_item_class(_item_from);
      break;
    case SHOP_TYPES.BOMBS:

      _item_class = ITEM_CLASS.BOMBS;

      if (chance_roll(0.2) && item_allowed(ITEM_CLASS.BOMB_BAG, 0, _item_from)) {
        _item_class = ITEM_CLASS.BOMB_BAG;
      } else if (chance_roll(0.2) && item_allowed(ITEM_CLASS.RING, RING.BOMBS, _item_from)) {
        _item_class = ITEM_CLASS.RING;
        _item_index = RING.BOMBS;
      }

      break;
  }

  var _item_inst;
  switch (_item_class) {
    case ITEM_CLASS.TREASURE:
      _item_inst = treasure_create(room_index, x, y, RANDOM_ITEM, false, shop_type == SHOP_TYPES.VARIOUS,, _item_from); // Temporarily create item at shop's x/y. Will reposition after
      break;
    default:
      _item_inst = instance_create_layer(x, y, "Objs_" + floor_level_str, obj_index_from_item_class(_item_class), { from: _item_from });
  }

  switch (_item_class) {
    case ITEM_CLASS.BAG_SLOT:
      global.level.shop_bag_slots_created++;
      break;
    case ITEM_CLASS.HEART_PIECE:
      global.level.shop_heart_pieces_created++;
      break;
    case ITEM_CLASS.MAGIC_LARGE:
      global.level.shop_large_magic_created++;
      break;
    case ITEM_CLASS.KEY:
      global.level.shop_keys_created++;
      break;
    case ITEM_CLASS.ARROWS:
      global.level.shop_arrows_created++;
      _item_inst.setup = false;
      _item_inst.Amount = arrows_pick_amount(_item_from);
      break;
    case ITEM_CLASS.BOMBS:
      global.level.shop_bombs_created++;
      _item_inst.setup = false;
      _item_inst.Amount = bombs_pick_amount(_item_from);
      if (_item_inst.Amount == 3)
        _item_inst.image_index = 1;
      break;
    case ITEM_CLASS.ORB:
      global.level.shop_orbs_created++;
      break;
    case ITEM_CLASS.POP:
      global.level.shop_pops_created++;
      break;
  }

  if (_item_index != -1) {
    with (_item_inst)
      item_set_index(_item_index);
  }
  _item_inst.Name = item_name(_item_inst.class, _item_inst.Index, _item_inst.Amount);

  var _item_price_base = item_price(_item_inst.class, _item_inst.Index, _item_inst.Amount);
  _item_inst.price = item_price_round_to_nearest(_item_price_base * global.level.Rooms[room_index].shop_price_multiplier, 5);
  _item_inst.price_max = item_price_round_to_nearest(_item_price_base * SHOP_PRICE_MAX_MULTIPLIER, 5);
  _item_inst.shop_item = true;
  _item_inst.show_value = true;
  _item_inst.show_price = true;
  _item_inst.floor_level = floor_level;

  Inventory[_slot] = _item_inst;

  if (item_is_non_duplicatable_class_type(_item_class))
    item_non_duplicatable_list_add(_item_class, _item_inst.Index);

  return _item_inst;
}

/// @function shop_destroy_item(_slot)
/// @desc Removes the item in a slot of the shop.
/// @self Id.Instance
/// @param {Real} _slot Slot of the shop
function shop_destroy_item(_slot) {
  instance_destroy(Inventory[_slot]);
  Inventory[_slot] = -1;
}

/// @function shop_get_slot_count()
/// @desc Returns how many items fit in the shop.
/// @self Id.Instance
/// @return {Real} Number of slots
function shop_get_slot_count() {
  if (global.challenges[CHALLENGES.NO_FOOD] && shop_type == SHOP_TYPES.FOODS)
    return 0;

  return min(floor(tile_w / 3.25), 6);
}

/// @function shop_space_items()
/// @desc Spreads the items of the shop evenly over its floor.
/// @self Id.Instance
function shop_space_items() {
  // Space the items on the shop floor evenly

  // Get width of all items plus spacing
  var _items_w = 0;
  var _item_spacing = 11;
  for (var _slot_index = 0; _slot_index < Slots; _slot_index++) {
    var _item_inst = Inventory[_slot_index];
    var _item_spr_w = 16; // All items should be 16 wide
    _items_w += (_item_spr_w + _item_spacing);
  }
  _items_w -= _item_spacing;

  var _items_x = x + ((shop_w - _items_w) / 2);
  var _item_x = _items_x;
  for (var _slot_index = 0; _slot_index < Slots; _slot_index++) {
    var _item_inst = Inventory[_slot_index];
    var _item_spr_w = 16;
    var _x = _item_x + (_item_spr_w / 2);
    var _y = shop_type == SHOP_TYPES.VARIOUS ? y + 42 : y + 10;
    if (_item_inst != noone) {
      if (_item_inst.object_index == obj_item_sword)
        _x += 0.5; // Since origin isn't centred for sword
      _item_inst.x = _x;

      with (_item_inst)
        obj_set_y(_y);
    }
    _item_x += (_item_spr_w + _item_spacing);
  }
}

/// @function shop_create_shop_keeper()
/// @desc Creates the shop keeper and picks who it is.
/// @self Id.Instance
function shop_create_shop_keeper() {
  shop_keeper_inst = instance_create_layer(x + (shop_w / 2), y + 21, "Objs_" + floor_level_str, obj_shop_keeper, { shop_type: shop_type });

  if (global.level.Index == DUNGEON_LEVEL.MINES) {
    shop_keeper_inst.sprite_index = spr_shop_keeper_mines;
  } else if (global.level.Index == DUNGEON_LEVEL.AGHANIM1 && !global.shopkeeper_justin) {
    shop_keeper_inst.sprite_index = spr_shop_keeper_justin;
    global.shopkeeper_justin = true;
  } else {
    var _shop_keeper_index;
    if (ds_list_size(global.unused_shop_keepers) > 0) {
      // The list is shuffled, so its first entry is a random one. Delete it so it's not picked twice
      _shop_keeper_index = global.unused_shop_keepers[| 0];
      ds_list_delete(global.unused_shop_keepers, 0);
    } else {
      // If all shop keepers were used, just pick random one
      _shop_keeper_index = irandom_range(0, SHOP_KEEPER_IDS - 2);
    }
    shop_keeper_inst.sprite_index = asset_get_index("spr_shop_keeper" + string(_shop_keeper_index));
  }

  shop_keeper_inst.shop_inst = id;
}

/// @function shop_create_torches()
/// @desc Creates a torch in both upper corners of the shop, unless the room has no lighting.
/// @self Id.Instance
function shop_create_torches() {
  if (!global.level.Rooms[room_index].Lighting || global.challenge_options[CHALLENGE_OPTION.DARKNESS] == CHALLENGE_OPTION_DARKNESS.NO_LIGHTS)
    return;

  var _torch1 = instance_create_layer(x, y, "ObjsDoors_" + floor_level_str, obj_torch, { room_index: room_index, lit: true });
  var _torch2 = instance_create_layer(x + shop_w - 16, y, "ObjsDoors_" + floor_level_str, obj_torch, { room_index: room_index, lit: true });

  // The torches stand at the sides, so the width of the shop decides how much their lights overlap:
  // a narrow shop gets too bright and a wide one too dark
  var _brightness_change = 0;
  if (Slots == 2)
    _brightness_change = -0.075;
  else if (Slots > 3)
    _brightness_change = 0.1;

  if (_brightness_change != 0) {
    var _new_rgb = _torch1.light_max_rgb + _brightness_change;
    lighting_update_light_rgb(room_index, _torch1.light_index, [_new_rgb, _new_rgb, _new_rgb]);
    lighting_update_light_rgb(room_index, _torch2.light_index, [_new_rgb, _new_rgb, _new_rgb]);
  }
}

/// @function shop_create_dialogue()
/// @desc Builds the dialogue script that runs when Link wants to buy an item. It ends with exit code 1 if
/// he buys it, and 0 if not.
/// @self Id.Instance
/// @return {Id.DsGrid} The script. The caller has to destroy it.
function shop_create_dialogue() {
  var _script = ds_grid_create(DB_SCRIPT_COLUMNS, SHOP_DIALOGUE.ROW_COUNT);

  // A curse stops the sale before the question is even asked
  dialogue_script_set_row(_script, SHOP_DIALOGUE.CHECK_CURSED, DB_SCRIPT_CODE.IF_GOTO, method(self, shop_dialogue_is_cursed), [SHOP_DIALOGUE.CURSED_SOUND, SHOP_DIALOGUE.ASK_TO_BUY]);

  // Choices: buy, do not buy, info
  dialogue_script_set_row(_script, SHOP_DIALOGUE.ASK_TO_BUY, DB_SCRIPT_CODE.DIALOGUE_BUY, method(self, shop_dialogue_item_name), [SHOP_DIALOGUE.CHECK_ALREADY_OWN, SHOP_DIALOGUE.END_NO_SALE, SHOP_DIALOGUE.ITEM_INFO]);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.ITEM_INFO, DB_SCRIPT_CODE.DIALOGUE, method(self, shop_dialogue_item_info), [SHOP_DIALOGUE.ASK_TO_BUY]);

  // Each check goes to its refusal if it is true, and to the next check if not
  dialogue_script_set_row(_script, SHOP_DIALOGUE.CHECK_ALREADY_OWN, DB_SCRIPT_CODE.IF_GOTO, method(self, shop_dialogue_is_already_owned), [SHOP_DIALOGUE.ALREADY_OWN_SOUND, SHOP_DIALOGUE.CHECK_DOWNGRADE]);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.CHECK_DOWNGRADE, DB_SCRIPT_CODE.IF_GOTO, method(self, shop_dialogue_is_downgrade), [SHOP_DIALOGUE.DOWNGRADE_SOUND, SHOP_DIALOGUE.CHECK_MAX_HEARTS]);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.CHECK_MAX_HEARTS, DB_SCRIPT_CODE.IF_GOTO, method(self, shop_dialogue_has_max_hearts), [SHOP_DIALOGUE.MAX_HEARTS_SOUND, SHOP_DIALOGUE.CHECK_MAX_SLOTS]);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.CHECK_MAX_SLOTS, DB_SCRIPT_CODE.IF_GOTO, method(self, shop_dialogue_has_max_slots), [SHOP_DIALOGUE.MAX_SLOTS_SOUND, SHOP_DIALOGUE.CHECK_COST]);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.CHECK_COST, DB_SCRIPT_CODE.IF_GOTO, method(self, shop_dialogue_is_too_expensive), [SHOP_DIALOGUE.TOO_EXPENSIVE_SOUND, SHOP_DIALOGUE.END_SALE]);

  // Refusals: the error sound replaces the usual text sounds
  dialogue_script_set_row(_script, SHOP_DIALOGUE.CURSED_SOUND, DB_SCRIPT_CODE.ERROR, SHOP_DIALOGUE.CURSED);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.CURSED, DB_SCRIPT_CODE.DIALOGUE_NO_SOUND, text_get("shop.cursed"), [SHOP_DIALOGUE.END_NO_SALE]);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.ALREADY_OWN_SOUND, DB_SCRIPT_CODE.ERROR, SHOP_DIALOGUE.ALREADY_OWN);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.ALREADY_OWN, DB_SCRIPT_CODE.DIALOGUE_NO_SOUND, text_get("shop.already_own"), [SHOP_DIALOGUE.END_NO_SALE]);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.DOWNGRADE_SOUND, DB_SCRIPT_CODE.ERROR, SHOP_DIALOGUE.DOWNGRADE);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.DOWNGRADE, DB_SCRIPT_CODE.DIALOGUE_NO_SOUND, text_get("shop.downgrade"), [SHOP_DIALOGUE.END_NO_SALE]);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.MAX_HEARTS_SOUND, DB_SCRIPT_CODE.ERROR, SHOP_DIALOGUE.MAX_HEARTS);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.MAX_HEARTS, DB_SCRIPT_CODE.DIALOGUE_NO_SOUND, text_get("shop.max_hearts"), [SHOP_DIALOGUE.END_NO_SALE]);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.MAX_SLOTS_SOUND, DB_SCRIPT_CODE.ERROR, SHOP_DIALOGUE.MAX_SLOTS);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.MAX_SLOTS, DB_SCRIPT_CODE.DIALOGUE_NO_SOUND, text_get("shop.max_slots"), [SHOP_DIALOGUE.END_NO_SALE]);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.TOO_EXPENSIVE_SOUND, DB_SCRIPT_CODE.ERROR, SHOP_DIALOGUE.TOO_EXPENSIVE);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.TOO_EXPENSIVE, DB_SCRIPT_CODE.DIALOGUE_NO_SOUND, text_get("shop.not_enough_rupees"), [SHOP_DIALOGUE.END_NO_SALE]);

  dialogue_script_set_row(_script, SHOP_DIALOGUE.END_NO_SALE, DB_SCRIPT_CODE.END, 0);
  dialogue_script_set_row(_script, SHOP_DIALOGUE.END_SALE, DB_SCRIPT_CODE.END, 1);

  return _script;
}

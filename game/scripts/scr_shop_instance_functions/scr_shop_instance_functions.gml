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

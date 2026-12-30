// Feather disable GM2064

/// @function inventory_set_position(_bag_index, _x1, _y1, _x2, _y2)
/// @desc Sets where a bag rests on screen and where it slides to when it opens.
/// @param {Enum.INVENTORY_BAG} _bag_index Bag to use
/// @param {Real} _x1 X position when closed
/// @param {Real} _y1 Y position when closed
/// @param {Real} _x2 X position when open
/// @param {Real} _y2 Y position when open
function inventory_set_position(_bag_index, _x1, _y1, _x2, _y2) {
  // (_X1, _Y1) = start position
  // (_X2, _Y2) = end position

  var _bag = global.inventory.Bags[_bag_index];

  _bag.X = _x1;
  _bag.Y = _y1;

  _bag.X1 = _x1;
  _bag.Y1 = _y1;
  _bag.X2 = _x2;
  _bag.Y2 = _y2;

  var _slots_x = _bag.X + 7;
  var _slots_y = _bag.Y + 7;

  for (var i = 0; i < _bag.SlotCount; i++) {
    _bag.Slots[i].X = _slots_x + ((i mod _bag.Columns) * INVENTORY_SLOT_W);
    _bag.Slots[i].Y = _slots_y + ((i div _bag.Columns) * INVENTORY_SLOT_W);
  }
}

/// @function inventory_set_selector(_dir)
/// @desc Moves the inventory selector, skipping slots that cannot be selected.
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
function inventory_set_selector(_dir) {
  _dir -= 1; // Assuming using dir macros which start at 1, so subtract 1 since array for up is 0

  do {
    var _bag_index_selected = global.inventory.SlotSelected[0];
    var _slot_index_selected = global.inventory.SlotSelected[1];

    if (_bag_index_selected == INVENTORY_BAG.MAIN && _slot_index_selected < global.inventory.Bags[_bag_index_selected].Columns) {
      // On the main bag row, check if we own the bag, if so select array 0,1, otherwise select 2,3

      var _check_bag_index_true = global.inventory_slot_map[INVENTORY_BAG.MAIN][_slot_index_selected][_dir][0];
      var _check_slot_index_true = global.inventory_slot_map[INVENTORY_BAG.MAIN][_slot_index_selected][_dir][1];
      var _check_bag_index_false = global.inventory_slot_map[INVENTORY_BAG.MAIN][_slot_index_selected][_dir][2];
      var _check_slot_index_false = global.inventory_slot_map[INVENTORY_BAG.MAIN][_slot_index_selected][_dir][3];

      if (global.inventory.Bags[_check_bag_index_true].Owns) {
        global.inventory.SlotSelected[0] = _check_bag_index_true;
        global.inventory.SlotSelected[1] = _check_slot_index_true;
      } else {
        global.inventory.SlotSelected[0] = _check_bag_index_false;
        global.inventory.SlotSelected[1] = _check_slot_index_false;
      }
    } else {
      global.inventory.SlotSelected[0] = global.inventory_slot_map[_bag_index_selected][_slot_index_selected][_dir][0];
      global.inventory.SlotSelected[1] = global.inventory_slot_map[_bag_index_selected][_slot_index_selected][_dir][1];
    }
  } until (global.inventory.Bags[global.inventory.SlotSelected[0]].Slots[global.inventory.SlotSelected[1]].Enabled);

  audio_play_sound_stopall(snd_text);
}

/// @function inventory_add(_item_class, _item_index, [_amount], [_slot])
/// @desc Adds an item to the inventory.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _item_index Variant of the item inside its class (e.g. a SWORDS or POTION value)
/// @param {Real} [_amount] Amount to apply
/// @param {Array} [_slot] Where to put it as [bag index, slot index], or [-1, -1] to find a slot
/// @return {Bool} False if there is no room for it
function inventory_add(_item_class, _item_index, _amount = 1, _slot = [-1, -1]) {
  if (_item_class == -1)
    return false;

  // No slot is given, find available slot
  if (_slot[0] == -1 || _slot[1] == -1) {
    _slot = inventory_find_available_slot(_item_class, _item_index, _amount);
  }

  // No slot found, return false
  if (_slot[0] == -1 || _slot[1] == -1)
    return false;

  var _inventory_slot = global.inventory.Bags[_slot[0]].Slots[_slot[1]];

  var _inventory_item_data = global.inventory.ItemData[_item_class];

  // Just in case the inv amount gets lower than 0, make sure it starts at 0 here, otherwise items can dissapear.
  // There was a bug that wasn't replicated that made coupons disappear, it might have had to do with potions having 0 amount normally, which was now fixed to have 1.
  // So coupons were adding 1 from -1 making it 0, so it got deleted. That's the only explanation I could come up with
  _inventory_slot.Amount = max(_inventory_slot.Amount, 0);

  var _max_amount = inventory_max_amount(_item_class, _item_index);

  switch (global.item_data[_item_class].Type) {
    case ITEM_TYPE.INV_BOOL:
      _inventory_item_data.Index = _item_index;
      _inventory_item_data.Owns[_item_index] = true;
      break;

    case ITEM_TYPE.INV_UPG:
      // Make sure we don't downgrade to a lower item
      if (_item_index < _inventory_item_data.Index) {
        item_non_duplicatable_list_remove(_item_class, _item_index);
        _item_index = _inventory_item_data.Index;
      }

      _inventory_item_data.Index = _item_index;
      _inventory_item_data.Owns = true;

      break;

    case ITEM_TYPE.INV_STK:
    case ITEM_TYPE.INV_NO_STK:
      if (_amount > 0 && _inventory_slot.Amount >= _max_amount)
        return false;

      _inventory_slot.Amount = clamp(_inventory_slot.Amount + _amount, 0, _max_amount);

      if (_inventory_slot.Amount == 0) {
        inventory_delete_slot(_slot);
        _item_class = -1;
        _item_index = 0;
      }

      break;

    case ITEM_TYPE.INV_CHRG:
      _inventory_item_data.Index = _item_index;
      _inventory_item_data.Owns[_item_index] = true;
      _inventory_slot.Amount = clamp(_inventory_slot.Amount + _amount, 0, _max_amount);
      break;
  }

  switch (_item_class) {
    default:
      _inventory_slot.ItemClass = _item_class;
      _inventory_slot.ItemIndex = _item_index;
      break;
  }

  switch (_item_class) {
    case ITEM_CLASS.ARROW_QUIVER:
      // Turn arrows into a pickup item instead of stack item
      var _arrow_count = global.inventory.ItemData[ITEM_CLASS.ARROWS].Amount[0];
      global.item_data[ITEM_CLASS.ARROWS].Type = ITEM_TYPE.PICKUP;
      if (_arrow_count > 0) {
        inventory_delete_item_class(ITEM_CLASS.ARROWS);
        global.inventory.ItemData[ITEM_CLASS.ARROWS].Amount[0] = _arrow_count;
      }
      _inventory_slot.ItemClass = _item_class;
      _inventory_slot.ItemIndex = _item_index;
      break;

    case ITEM_CLASS.FOOD_BAG:
      global.inventory.Bags[INVENTORY_BAG.FOOD].Owns = true;
      break;
    case ITEM_CLASS.BOMB_BAG:
      global.inventory.Bags[INVENTORY_BAG.BOMBS].Owns = true;
      break;
    case ITEM_CLASS.PENDANT_BAG:
      global.inventory.Bags[INVENTORY_BAG.PENDANTS].Owns = true;
      break;
    case ITEM_CLASS.GEM_BAG:
      global.inventory.Bags[INVENTORY_BAG.GEMS].Owns = true;
      break;
  }

  if (_item_class == ITEM_CLASS.PENDANT && _item_index == PENDANT.SECRETS)
    obj_hud.check_pendent_secret = true;

  item_non_duplicatable_list_remove(_item_class, _item_index);

  inventory_update();

  link_update_attack_defence();

  return true;
}

/// @function inventory_find_available_slot(_item_class, _item_index, [_amount])
/// @desc Finds the slot an item would go in, including the bag it belongs to and stacks that are not
/// full.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _item_index Variant of the item inside its class (e.g. a SWORDS or POTION value)
/// @param {Real} [_amount] Amount to apply
/// @return {Array} [bag index, slot index], or [-1, -1] if there is no room
function inventory_find_available_slot(_item_class, _item_index, _amount = 1) {
  // Returns [bag index, slot index] if item can be added to inventory, otherwise returns [-1, -1]

  if (_item_class == -1)
    return [-1, -1];

  var _bag_index = INVENTORY_BAG.MAIN;
  var _slot_index = -1;

  // Certain items occupy specific bags and slots, set them here
  switch (_item_class) {
    case ITEM_CLASS.SWORD:
    case ITEM_CLASS.TUNIC:
    case ITEM_CLASS.SHIELD:
    case ITEM_CLASS.GLOVES:
    case ITEM_CLASS.LAMP:
    case ITEM_CLASS.ARROW_QUIVER:
      _bag_index = INVENTORY_BAG.GEAR;
      break;

    case ITEM_CLASS.FOOD:
    case ITEM_CLASS.POP:
      if (global.inventory.ItemData[ITEM_CLASS.FOOD_BAG].Owns[0])
        _bag_index = INVENTORY_BAG.FOOD;
      break;

    case ITEM_CLASS.POTION:
      if (global.inventory.ItemData[ITEM_CLASS.FOOD_BAG].Owns[0] && _item_index == POTION.MILK)
        _bag_index = INVENTORY_BAG.FOOD;
      break;

    case ITEM_CLASS.BOMBS:
      if (global.inventory.ItemData[ITEM_CLASS.BOMB_BAG].Owns[0])
        _bag_index = INVENTORY_BAG.BOMBS;
      break;

    case ITEM_CLASS.PENDANT:
      if (global.inventory.ItemData[ITEM_CLASS.PENDANT_BAG].Owns[0])
        _bag_index = INVENTORY_BAG.PENDANTS;
      break;

    case ITEM_CLASS.GEM:
    case ITEM_CLASS.KINSTONE:
    case ITEM_CLASS.WISH_STONE:
      if (global.inventory.ItemData[ITEM_CLASS.GEM_BAG].Owns[0])
        _bag_index = INVENTORY_BAG.GEMS;
      break;

    case ITEM_CLASS.FOOD_BAG:
      _slot_index = 1;
      break;
    case ITEM_CLASS.BOMB_BAG:
      _slot_index = 2;
      break;
    case ITEM_CLASS.PENDANT_BAG:
      _slot_index = 3;
      break;
    case ITEM_CLASS.GEM_BAG:
      _slot_index = 4;
      break;
  }

  if (_slot_index != -1)
    return [_bag_index, _slot_index];

  var _find_existing_item_class = -1;
  var _find_existing_item_index = -1;

  switch (global.item_data[_item_class].Type) {
    case ITEM_TYPE.INV_BOOL:
    case ITEM_TYPE.INV_CHRG:
    case ITEM_TYPE.INV_STK:
      _find_existing_item_class = _item_class;
      _find_existing_item_index = _item_index;

      break;

    case ITEM_TYPE.INV_UPG:
      _find_existing_item_class = _item_class;

      break;
  }

  var _slot = inventory_find_item(_find_existing_item_class, _find_existing_item_index, _bag_index);

  if (_slot[0] != -1 && _slot[1] != -1)
    return [_slot[0], _slot[1]];

  if (_bag_index != INVENTORY_BAG.MAIN) {
    var _empty_slot_index = inventory_find_empty_slot(_bag_index);
    if (_empty_slot_index != -1)
      return [_bag_index, _empty_slot_index];

    _slot = inventory_find_item(_find_existing_item_class, _find_existing_item_index, INVENTORY_BAG.MAIN);

    if (_slot[0] != -1 && _slot[1] != -1)
      return [_slot[0], _slot[1]];
  }

  return [INVENTORY_BAG.MAIN, inventory_find_empty_slot(INVENTORY_BAG.MAIN)];
}

/// @function inventory_find_item(_item_class, [_item_index], [_force_bag_index])
/// @desc Finds an item in the bags.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} [_item_index] Variant of the item, or -1 for any
/// @param {Enum.INVENTORY_BAG} [_force_bag_index] Only bag to search, or -1 for all
/// @return {Array} [bag index, slot index], or [-1, -1] if it is not there
function inventory_find_item(_item_class, _item_index = -1, _force_bag_index = -1) {
  // Returns [bag index, slotindex] if _item_class && _item_index exists in one of the inventory bags
  // If _return_bool is true, it returns true or false if item is found
  // _bag_index is to specify to only look in that bag

  if (_item_class == -1 && _item_index == -1)
    return [-1, -1];

  for (var _bag_index = 0; _bag_index < INVENTORY_BAGS; _bag_index++) {
    if (_force_bag_index != -1 && _bag_index != _force_bag_index)
      continue;

    var _bag = global.inventory.Bags[_bag_index];

    for (var i = 0; i < _bag.SlotCount; i++) {
      if (_item_index == -1) {
        if (_bag.Slots[i].ItemClass == _item_class)
          return [_bag_index, i];
      } else {
        if (_bag.Slots[i].ItemClass == _item_class && _bag.Slots[i].ItemIndex == _item_index)
          return [_bag_index, i];
      }
    }
  }

  return [-1, -1];
}

/// @function inventory_find_empty_slot(_bag_index)
/// @desc Finds the first empty slot of a bag.
/// @param {Enum.INVENTORY_BAG} _bag_index Bag to use
/// @return {Real} Slot index, or -1 if the bag is full
function inventory_find_empty_slot(_bag_index) {
  if (_bag_index == -1)
    return -1;

  for (var i = 0; i < global.inventory.Bags[_bag_index].SlotCount; i++) {
    var _slot = global.inventory.Bags[_bag_index].Slots[i];

    if (_slot.Locked || _slot.Ignore)
      continue;

    if (_slot.ItemClass == -1)
      return i;
  }

  return -1;
}

/// @function inventory_item_exists(_item_class, [_item_index])
/// @desc Checks whether an item is in one of the bags.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} [_item_index] Variant of the item, or -1 for any
/// @return {Bool} True if the item is there
function inventory_item_exists(_item_class, _item_index = -1) {
  // Returns [bag index, slotindex] if _item_class && _item_index exists in one of the inventory bags
  // If _return_bool is true, it returns true or false if item is found

  if (_item_class == -1 && _item_index == -1)
    return false;

  for (var _bag_index = 0; _bag_index < INVENTORY_BAGS; _bag_index++) {
    var _bag = global.inventory.Bags[_bag_index];

    for (var i = 0; i < _bag.SlotCount; i++) {
      if (_item_index == -1) {
        if (_bag.Slots[i].ItemClass == _item_class)
          return true;
      } else {
        if (_bag.Slots[i].ItemClass == _item_class && _bag.Slots[i].ItemIndex == _item_index)
          return true;
      }
    }
  }

  return false;
}

/// @function inventory_delete_slot(_slot)
/// @desc Removes the item in a slot and updates its item data.
/// @param {Array} _slot Inventory position, as [bag index, slot index]
function inventory_delete_slot(_slot) {
  var _bag_index = _slot[0];
  var _slot_index = _slot[1];

  if (_bag_index == -1 || _slot_index == -1)
    exit;

  var _inv_slot = global.inventory.Bags[_bag_index].Slots[_slot_index];

  if (_inv_slot.ItemClass == -1)
    exit;

  var _inv_item_data = global.inventory.ItemData[_inv_slot.ItemClass];

  switch (global.item_data[_inv_slot.ItemClass].Type) {
    case ITEM_TYPE.INV_BOOL:
      _inv_item_data.Owns[_inv_slot.ItemIndex] = false;
      break;

    case ITEM_TYPE.INV_CHRG:
      _inv_item_data.Owns[_inv_slot.ItemIndex] = false;
      _inv_item_data.Amount[_inv_slot.ItemIndex] = 0;
      break;

    case ITEM_TYPE.INV_UPG:
      _inv_item_data.Owns = false;
      _inv_item_data.Index = _inv_item_data.Index_Min;
      break;

    case ITEM_TYPE.INV_STK:
      _inv_item_data.Owns[_inv_slot.ItemIndex] = _inv_item_data.Amount[_inv_slot.ItemIndex] > 0;
      break;
  }

  inventory_clear_slot(_slot);

  link_update_attack_defence();

  if (global.inventory.SlotEquiped[0] == _bag_index && global.inventory.SlotEquiped[1] == _slot_index)
    global.inventory.SlotEquiped = [-1, -1];
}

/// @function inventory_delete_item_class(_item_class)
/// @desc Removes the first item of a class.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
function inventory_delete_item_class(_item_class) {
  // Finds the first _item_class in inventory starting from last slot going down, then deletes it

  var _inv_slot = inventory_find_item(_item_class);
  if (_inv_slot[0] != -1)
    inventory_delete_slot(_inv_slot);
}

/// @function inventory_delete_item_index(_item_class, _item_index)
/// @desc Removes the first item of a class and variant.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _item_index Variant of the item inside its class (e.g. a SWORDS or POTION value)
function inventory_delete_item_index(_item_class, _item_index) {
  // Finds the first _item_class with index _item_index in inventory starting from last slot going down, then deletes it
  var _inv_slot = inventory_find_item(_item_class, _item_index);
  if (_inv_slot[0] != -1 && _inv_slot[1] != -1)
    inventory_delete_slot(_inv_slot);
}

/// @function inventory_update()
/// @desc Brings the inventory up to date after a change: fills the bags, closes gaps and recounts.
function inventory_update() {
  inventory_transfer_items_to_bags();

  inventory_defrag();

  inventory_count_stack_items();

  with (obj_inventory) {
    bag_count[INVENTORY_BAG.FOOD] = inventory_count_bag_items(INVENTORY_BAG.FOOD);
    bag_count[INVENTORY_BAG.BOMBS] = inventory_count_bag_items(INVENTORY_BAG.BOMBS);
    bag_count[INVENTORY_BAG.PENDANTS] = inventory_count_bag_items(INVENTORY_BAG.PENDANTS);
    bag_count[INVENTORY_BAG.GEMS] = inventory_count_bag_items(INVENTORY_BAG.GEMS);
  }
}

/// @function inventory_count_stack_items()
/// @desc Recounts how many of each stackable item Link has.
function inventory_count_stack_items() {
  // First clear all the item data amounts for stack items
  for (var _item_class = 0; _item_class < ITEM_CLASSES; _item_class++) {
    switch (global.item_data[_item_class].Type) {
      case ITEM_TYPE.INV_STK:
        var _obj_index = obj_index_from_item_class(_item_class);
        var _indexes = sprite_get_number(object_get_sprite(_obj_index));
        var _inv_item_data = global.inventory.ItemData[_item_class];

        for (var j = 0; j < _indexes; j++) {
          _inv_item_data.Amount[j] = 0;
        }
        break;
    }
  }

  // Now count all stack items in inventory and add to itemdata
  for (var _bag_index = 0; _bag_index < INVENTORY_BAGS; _bag_index++) {
    var _bag = global.inventory.Bags[_bag_index];

    if (!_bag.Owns)
      continue;

    for (var _slot_index = 0; _slot_index < _bag.SlotCount; _slot_index++) {
      var _slot = _bag.Slots[_slot_index];

      if (_slot.ItemClass == -1)
        continue;

      var _inv_item_data = global.inventory.ItemData[_slot.ItemClass];
      switch (global.item_data[_slot.ItemClass].Type) {
        case ITEM_TYPE.INV_STK:
          _inv_item_data.Amount[_slot.ItemIndex] = min(_inv_item_data.Amount[_slot.ItemIndex] + _slot.Amount, inventory_max_amount(_slot.ItemClass));
          break;
      }
    }
  }
}

/// @function inventory_defrag()
/// @desc Moves the items of every bag to the front, so there are no gaps.
function inventory_defrag() {
  // Shifts over all the items to the front of bags removing empty slots in between them

  for (var _bag_index = 0; _bag_index < INVENTORY_BAGS; _bag_index++) {
    var _bag = global.inventory.Bags[_bag_index];

    if (!_bag.Owns)
      continue;

    for (var _slot_index1 = 0; _slot_index1 < _bag.SlotCount - 1; _slot_index1++) {
      var _slot1 = _bag.Slots[_slot_index1];

      if (_slot1.Ignore || _slot1.Locked)
        continue;

      if (_slot1.ItemClass != -1)
        continue;

      for (var _slot_index2 = _slot_index1 + 1; _slot_index2 < _bag.SlotCount; _slot_index2++) {
        var _slot2 = _bag.Slots[_slot_index2];

        if (_slot2.Ignore || _slot2.Locked)
          continue;

        if (_slot2.ItemClass == -1)
          continue;

        inventory_move_slot([_bag_index, _slot_index2], [_bag_index, _slot_index1]);

        break;
      }
    }
  }
}

/// @function inventory_move_slot(_source, _dest)
/// @desc Moves an item to another slot, swapping them if both are in use.
/// @param {Array} _source Slot to move from, as [bag index, slot index]
/// @param {Array} _dest Slot to move to, as [bag index, slot index]
function inventory_move_slot(_source, _dest) {
  var _bag_index_source = _source[0];
  var _slot_index_source = _source[1];
  var _bag_index_dest = _dest[0];
  var _slot_index_dest = _dest[1];

  if (_bag_index_source == -1 || _slot_index_source == -1 || _bag_index_dest == -1 || _slot_index_dest == -1)
    exit;

  if (global.inventory.SlotEquiped[0] == _bag_index_source && global.inventory.SlotEquiped[1] == _slot_index_source) {
    global.inventory.SlotEquiped[0] = _dest[0];
    global.inventory.SlotEquiped[1] = _dest[1];
  }

  global.inventory.Bags[_bag_index_dest].Slots[_slot_index_dest].ItemClass = global.inventory.Bags[_bag_index_source].Slots[_slot_index_source].ItemClass;
  global.inventory.Bags[_bag_index_dest].Slots[_slot_index_dest].ItemIndex = global.inventory.Bags[_bag_index_source].Slots[_slot_index_source].ItemIndex;
  global.inventory.Bags[_bag_index_dest].Slots[_slot_index_dest].Amount = global.inventory.Bags[_bag_index_source].Slots[_slot_index_source].Amount;
  inventory_clear_slot(_source);
}

/// @function inventory_transfer_items_to_bags()
/// @desc Moves items from the main bag into the special bags they belong to.
function inventory_transfer_items_to_bags() {
  // Moves all items from the main inventory to the bag slots

  for (var _slot_index = 0; _slot_index < global.inventory.Bags[INVENTORY_BAG.MAIN].SlotCount; _slot_index++) {
    var _slot = global.inventory.Bags[INVENTORY_BAG.MAIN].Slots[_slot_index];

    if (_slot.ItemClass == -1)
      continue;

    var _available_slot = inventory_find_available_slot(_slot.ItemClass, _slot.ItemIndex, _slot.Amount);

    if (_available_slot[0] != INVENTORY_BAG.MAIN) {
      inventory_move_slot([INVENTORY_BAG.MAIN, _slot_index], _available_slot);
    }
  }
}

/// @function inventory_clear_slot(_slot)
/// @desc Empties a slot without touching the item data.
/// @param {Array} _slot Inventory position, as [bag index, slot index]
function inventory_clear_slot(_slot) {
  var _bag_index = _slot[0];
  var _slot_index = _slot[1];

  if (_bag_index == -1 || _slot_index == -1)
    exit;

  var _inv_slot = global.inventory.Bags[_slot[0]].Slots[_slot[1]];

  _inv_slot.ItemClass = -1;
  _inv_slot.ItemIndex = -1;
  _inv_slot.Amount = 0;
  _inv_slot.Enabled = true;
}

/// @function inventory_clear_all()
/// @desc Empties the whole inventory for a new game.
function inventory_clear_all() {
  global.inventory.ItemData[ITEM_CLASS.KEY].Amount = 0;
  global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount = 0;
  global.inventory.ItemData[ITEM_CLASS.MAGIC].Amount = 0;
  global.inventory.ItemData[ITEM_CLASS.ARROWS].Amount[0] = 0;
  global.inventory.ItemData[ITEM_CLASS.BOMBS].Amount[0] = 0;
  global.item_data[ITEM_CLASS.ARROWS].Type = ITEM_TYPE.INV_STK;
  global.item_data[ITEM_CLASS.BOMBS].Type = ITEM_TYPE.INV_STK;

  for (var _bag_index = 0; _bag_index < INVENTORY_BAGS; _bag_index++) {
    var _bag = global.inventory.Bags[_bag_index];
    for (var i = 0; i < _bag.SlotCount; i++) {
      inventory_delete_slot([_bag_index, i]);
    }
    _bag.Owns = false;
    _bag.Status = INVENTORY_BAG_STATUS.CLOSED;
    _bag.Position = 0;
  }

  // Deleting slots only resets items that are in a slot. Some items are owned without one
  // (e.g. the Moon Pearl or Master Key given by a cheat when the inventory was full), so reset every item's data too.
  // Hearts are kept; Aghanim calls this mid-fight, and a new game sets them in link_set_starting_items.
  for (var _item_class = 0; _item_class < ITEM_CLASSES; _item_class++) {
    if (_item_class == ITEM_CLASS.HEART || _item_class == ITEM_CLASS.HEART_PIECE)
      continue;
    inventory_reset_item_data(global.inventory.ItemData[_item_class]);
  }

  global.inventory.Bags[INVENTORY_BAG.MAIN].Owns = true;
  global.inventory.Bags[INVENTORY_BAG.GEAR].Owns = true;

  var _main_bag = global.inventory.Bags[INVENTORY_BAG.MAIN];
  for (var i = 0; i < _main_bag.Columns * 2; i++) {
    var _slot = _main_bag.Slots[_main_bag.Columns + i];
    _slot.Locked = true;
  }

  global.inventory.SlotSelected = [INVENTORY_BAG.MAIN, global.inventory.Bags[INVENTORY_BAG.MAIN].Columns];
  global.inventory.SlotEquiped = [-1, -1];
}

/// @function inventory_reset_item_data(_inv_item_data)
/// @desc Resets an item's data to "not owned": Owns to false, Amount to 0, and an upgrade's Index to its
/// minimum.
/// @param {Struct} _inv_item_data Entry of global.inventory.ItemData
function inventory_reset_item_data(_inv_item_data) {
  if (!is_struct(_inv_item_data))
    exit;

  if (variable_struct_exists(_inv_item_data, "Owns")) {
    if (is_array(_inv_item_data.Owns)) {
      for (var i = 0; i < array_length(_inv_item_data.Owns); i++)
        _inv_item_data.Owns[i] = false;
    } else {
      _inv_item_data.Owns = false;
    }
  }

  if (variable_struct_exists(_inv_item_data, "Amount")) {
    if (is_array(_inv_item_data.Amount)) {
      for (var i = 0; i < array_length(_inv_item_data.Amount); i++)
        _inv_item_data.Amount[i] = 0;
    } else {
      _inv_item_data.Amount = 0;
    }
  }

  if (variable_struct_exists(_inv_item_data, "Index")) {
    _inv_item_data.Index = _inv_item_data[$ "Index_Min"] ?? -1;
  }
}

/// @function inventory_find_locked_slot()
/// @desc Finds the first slot of the main bag that is still locked.
/// @return {Real} Slot index, or -1 if every slot is unlocked
function inventory_find_locked_slot() {
  for (var i = 0; i < global.inventory.Bags[INVENTORY_BAG.MAIN].SlotCount; i++) {
    if (global.inventory.Bags[INVENTORY_BAG.MAIN].Slots[i].Locked)
      return i;
  }
  return -1;
}

/// @function inventory_max_amount(_item_class, [_item_index])
/// @desc Returns how many of an item fit in one stack.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} [_item_index] Variant of the item inside its class (e.g. a SWORDS or POTION value)
/// @return {Real} Maximum amount
function inventory_max_amount(_item_class, _item_index = 0) {
  switch (_item_class) {
    case ITEM_CLASS.ARROWS:
      return global.inventory.ItemData[ITEM_CLASS.ARROW_QUIVER].Owns[0] ? MAX_ARROWS_QUIVER : MAX_ARROWS;
    case ITEM_CLASS.BOMBS:
      return global.inventory.ItemData[ITEM_CLASS.BOMB_BAG].Owns[0] ? MAX_BOMBS_BAG : MAX_BOMBS;
    case ITEM_CLASS.ROD:
      return global.max_rod_charge[_item_index];
  }

  return 99;
}

/// @function inventory_count_bag_items(_bag_index)
/// @desc Counts the items in a bag.
/// @param {Enum.INVENTORY_BAG} _bag_index Bag to use
/// @return {Real} Number of items
function inventory_count_bag_items(_bag_index) {
  // Counts items in bag
  var _count = 0;
  var _bag = global.inventory.Bags[_bag_index];
  for (var i = 0; i < _bag.SlotCount; i++) {
    if (_bag.Slots[i].ItemClass != -1) {
      var _item_type = global.item_data[_bag.Slots[i].ItemClass].Type;

      switch (_item_type) {
        default:
          _count++;
          break;

        case ITEM_TYPE.INV_STK:
          _count += _bag.Slots[i].Amount;
          break;
      }
    }
  }
  return _count;
}

/// @function inventory_resolve_bomb_bag(_bag_index, _slot_index)
/// @desc Returns the slot to use when the bomb bag is selected: the bombs inside it.
/// @param {Enum.INVENTORY_BAG} _bag_index Bag to use
/// @param {Real} _slot_index Slot inside the bag
/// @return {Array} [bag index, slot index], or [-1, -1] if the bag is empty
function inventory_resolve_bomb_bag(_bag_index, _slot_index) {
  var _slot = global.inventory.Bags[_bag_index].Slots[_slot_index];

  if (_slot.ItemClass == ITEM_CLASS.BOMB_BAG) {
    var _bomb_slot = global.inventory.Bags[INVENTORY_BAG.BOMBS].Slots[0];
    if (_bomb_slot.ItemClass == ITEM_CLASS.BOMBS) {
      return [INVENTORY_BAG.BOMBS, 0];
    }
    return [-1, -1];
  }

  return [_bag_index, _slot_index];
}

/// @function add_inventory_slot()
/// @desc Unlocks one more slot in the main bag.
function add_inventory_slot() {
  var _slot_index = inventory_find_locked_slot();

  if (_slot_index != -1)
    global.inventory.Bags[INVENTORY_BAG.MAIN].Slots[_slot_index].Locked = false;
}

/// @function item_class_to_inventory_bag(_item_class)
/// @desc Returns the bag that a bag item opens.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @return {Enum.INVENTORY_BAG} The bag, or -1 if the item is not a bag
function item_class_to_inventory_bag(_item_class) {
  switch (_item_class) {
    case ITEM_CLASS.FOOD_BAG:
      return INVENTORY_BAG.FOOD;
    case ITEM_CLASS.BOMB_BAG:
      return INVENTORY_BAG.BOMBS;
    case ITEM_CLASS.PENDANT_BAG:
      return INVENTORY_BAG.PENDANTS;
    case ITEM_CLASS.GEM_BAG:
      return INVENTORY_BAG.GEMS;
  }

  return -1;
}

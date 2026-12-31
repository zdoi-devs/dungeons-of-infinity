/// @function inventory_draw_bags()
/// @desc Draws every open bag with its items, then the selector.
/// @self Id.Instance
function inventory_draw_bags() {
  // The whole inventory fades together with the main bag
  var _main_bag = global.inventory.Bags[INVENTORY_BAG.MAIN];
  var _is_fading = _main_bag.Status == INVENTORY_BAG_STATUS.OPENING || _main_bag.Status == INVENTORY_BAG_STATUS.CLOSING;
  var _alpha = _is_fading ? _main_bag.Position : 1;

  for (var i = 0; i < INVENTORY_BAGS; i++) {
    var _bag_index = global.inventory_draw_bag_order[i];
    var _bag = global.inventory.Bags[_bag_index];

    if (_bag.Status == INVENTORY_BAG_STATUS.CLOSED)
      continue;

    // Every bag has its own colors in the palette
    pixel_render(false, false, true, spr_hud_window_inventory_pal, _bag_index, false, [],, _alpha);
    draw_sprite_stretched(sprite_index, 0, obj_camera.X + _bag.X, obj_camera.Y + _bag.Y, _bag.W, _bag.H);
    shader_reset();

    draw_set_alpha(_alpha);
    if (_bag_index == INVENTORY_BAG.MAIN)
      inventory_draw_main_bag_slots();
    else
      inventory_draw_bag_slots(_bag_index);
  }

  draw_set_alpha(_main_bag.Position);
  inventory_draw_selector();
  draw_set_alpha(1);
}

/// @function inventory_draw_main_bag_slots()
/// @desc Draws the slots of the main bag: the row with the other bags, then the rows with items.
/// @self Id.Instance
function inventory_draw_main_bag_slots() {
  var _bag = global.inventory.Bags[INVENTORY_BAG.MAIN];

  for (var i = 0; i < _bag.SlotCount; i++) {
    var _slot = _bag.Slots[i];
    var _slot_x = obj_camera.X + _slot.X;
    var _slot_y = obj_camera.Y + _slot.Y;

    if (i >= _bag.Columns)
      draw_sprite(_slot.Locked ? spr_inventory_slot_locked : spr_inventory_slot, 0, _slot_x, _slot_y);
    else if (_slot.Enabled)
      draw_sprite(spr_inventory_slot, 0, _slot_x, _slot_y);
    else if (i != INVENTORY_BAG.GEAR)
      draw_sprite(spr_inventory_greyed_bag, 0, _slot_x + 10, Y + 25); // Bag that Link does not own yet

    inventory_draw_item(INVENTORY_BAG.MAIN, i);

    // The gear bag is not an item, so its slot shows Link's tunic
    if (i == INVENTORY_BAG.GEAR)
      draw_sprite(spr_hud_tunic, max(global.inventory.ItemData[ITEM_CLASS.TUNIC].Index, 0), _slot_x + 2, _slot_y + 4);
  }
}

/// @function inventory_draw_bag_slots(_bag_index)
/// @desc Draws the slots of a bag that slides out of the main bag.
/// @self Id.Instance
/// @param {Enum.INVENTORY_BAG} _bag_index Bag to draw
function inventory_draw_bag_slots(_bag_index) {
  // Slot positions are those of the closed bag, so add how far it has moved
  var _bag = global.inventory.Bags[_bag_index];
  var _offset_x = _bag.X - _bag.X1;
  var _offset_y = _bag.Y - _bag.Y1;

  for (var i = 0; i < _bag.SlotCount; i++) {
    draw_sprite(spr_inventory_slot, 0, obj_camera.X + _bag.Slots[i].X + _offset_x, obj_camera.Y + _bag.Slots[i].Y + _offset_y);
    inventory_draw_item(_bag_index, i, _offset_x, _offset_y);
  }
}

/// @function inventory_draw_selector()
/// @desc Draws the frame around the selected slot. It moves along with its bag.
/// @self Id.Instance
function inventory_draw_selector() {
  var _bag = global.inventory.Bags[global.inventory.SlotSelected[0]];
  var _slot = _bag.Slots[global.inventory.SlotSelected[1]];
  var _x = _slot.X + _bag.X - _bag.X1;
  var _y = _slot.Y + _bag.Y - _bag.Y1;
  draw_sprite_stretched(spr_inventory_selection, 0, obj_camera.X + _x, obj_camera.Y + _y, 20, 20);
}

/// @function inventory_update_bag_counts()
/// @desc Counts the items in the special bags, for the numbers shown on them.
/// @self Id.Instance
function inventory_update_bag_counts() {
  bag_count[INVENTORY_BAG.FOOD] = inventory_count_bag_items(INVENTORY_BAG.FOOD);
  bag_count[INVENTORY_BAG.BOMBS] = inventory_count_bag_items(INVENTORY_BAG.BOMBS);
  bag_count[INVENTORY_BAG.PENDANTS] = inventory_count_bag_items(INVENTORY_BAG.PENDANTS);
  bag_count[INVENTORY_BAG.GEMS] = inventory_count_bag_items(INVENTORY_BAG.GEMS);
}

/// @function inventory_draw_item(_bag_index, _slot_index, [_offset_x], [_offset_y])
/// @desc Draws the item of one slot, with its amount or charge.
/// @self Id.Instance
/// @param {Enum.INVENTORY_BAG} _bag_index Bag to use
/// @param {Real} _slot_index Slot inside the bag
/// @param {Real} [_offset_x] Extra x offset
/// @param {Real} [_offset_y] Extra y offset
function inventory_draw_item(_bag_index, _slot_index, _offset_x = 0, _offset_y = 0) {
  var _slot = global.inventory.Bags[_bag_index].Slots[_slot_index];
  var _item_class = _slot.ItemClass;
  var _item_index = _slot.ItemIndex;

  if (_item_class == -1)
    exit;

  // Swords have a separate sprite for the inventory
  var _spr_ind = _item_class == ITEM_CLASS.SWORD ? spr_item_sword_inventory : object_get_sprite(obj_index_from_item_class(_item_class));

  // The Moon Pearl has the color of the blocks that are down
  if (_item_class == ITEM_CLASS.MOON_PEARL)
    _item_index = global.level.switch_block_active_color;

  var _slot_x = obj_camera.X + _slot.X + _offset_x;
  var _slot_y = obj_camera.Y + _slot.Y + _offset_y;

  var _spr_offset = inventory_get_pos_offset(_spr_ind, _item_index);
  draw_sprite(_spr_ind, _item_index, _slot_x + _spr_offset[0] + 2, _slot_y + _spr_offset[1] + 1);

  // Amount in the corner. The quiver and the bags show what is inside them
  var _item_amount = _slot.Amount;
  var _draw_amount = false;
  switch (_item_class) {
    case ITEM_CLASS.ARROW_QUIVER:
      _item_amount = global.inventory.ItemData[ITEM_CLASS.ARROWS].Amount[0];
      _draw_amount = global.inventory.ItemData[ITEM_CLASS.ARROW_QUIVER].Owns[0];
      break;

    case ITEM_CLASS.FOOD_BAG:
    case ITEM_CLASS.BOMB_BAG:
    case ITEM_CLASS.PENDANT_BAG:
    case ITEM_CLASS.GEM_BAG:
      _item_amount = bag_count[item_class_to_inventory_bag(_item_class)];
      _draw_amount = global.inventory.ItemData[_item_class].Owns[0] && _item_amount > 0;
      break;

    default:
      _draw_amount = global.item_data[_item_class].Type == ITEM_TYPE.INV_CHRG || _item_amount > 1;
      break;
  }

  if (_draw_amount) {
    draw_set_halign(fa_right);
    draw_set_font(global.font_item_values);
    draw_text(_slot_x + 18, _slot_y + 11, _item_amount == 0 ? "O" : string(_item_amount));
  }
  draw_set_halign(fa_left);
}

/// @function inventory_use_item(_slot, _from_inventory)
/// @desc Uses the item in a slot.
/// @self Id.Instance
/// @param {Array} _slot Inventory position, as [bag index, slot index]
/// @param {Bool} _from_inventory True if it was used from the inventory screen, false for the item button
/// @return {Bool} True if the item was used
function inventory_use_item(_slot, _from_inventory) {
  var _bag_index = _slot[0];
  var _slot_index = _slot[1];

  if (_bag_index == -1 || _slot_index == -1)
    return false;

  var _inv_slot = global.inventory.Bags[_bag_index].Slots[_slot_index];
  var _item_class = _inv_slot.ItemClass;
  var _item_index = _inv_slot.ItemIndex;

  var _error = false;

  switch (_item_class) {
    case ITEM_CLASS.BOW:
      if (global.inventory.ItemData[ITEM_CLASS.ARROWS].Amount[0] > 0) {
        with (obj_link) {
          link_update_state(LINK_STATE.BOW);
        }
      } else {
        _error = true;
      }
      break;

    case ITEM_CLASS.BOOMERANG:
      if (!instance_exists(obj_boomerang)) {
        with (obj_link)
          link_update_state(LINK_STATE.BOOMERANG);
      }
      break;

    case ITEM_CLASS.HOOKSHOT:
      if (!instance_exists(obj_hookshot)) {
        with (obj_link)
          link_update_state(LINK_STATE.HOOKSHOT);
      }
      break;

    case ITEM_CLASS.ROD:
      // The rod is stuck in a charger right now
      with (obj_rod_charger) {
        if (rod_inserted)
          exit;
      }

      if (_inv_slot.Amount > 0) {
        with (obj_link)
          link_update_state(LINK_STATE.ROD);
        inventory_add(_item_class, _item_index, -1, [_bag_index, _slot_index]);
        inventory_update();
      } else {
        _error = true;
      }

      break;

    case ITEM_CLASS.RING:
      _error = inventory_use_ring(_item_index);
      break;

    case ITEM_CLASS.POWDER:
      if (magic_use(3) > 0) {
        with (obj_link)
          link_update_state(LINK_STATE.POWDER);
      } else {
        _error = true;
      }
      break;

    case ITEM_CLASS.BOMBS:
    case ITEM_CLASS.GEM:
    case ITEM_CLASS.ORB:
    case ITEM_CLASS.WISH_STONE:
      inventory_use_carried_item(_slot, _item_class, _item_index, _from_inventory);
      break;

    case ITEM_CLASS.MEDALLION:
      if (magic_use(MAGIC_AMOUNT_QUARTER) > 0) {
        if (instance_exists(global.inventory_inst))
          global.inventory.Bags[INVENTORY_BAG.MAIN].Status = INVENTORY_BAG_STATUS.CLOSING;
        with (obj_link)
          instance_create_layer(x, y, "ObjsHigher_" + get_floor_level_string(floor_level), obj_medallion);
      } else {
        _error = true;
      }
      break;

    case ITEM_CLASS.CAPE:
      // The cape drains magic while it is worn, so putting it on only needs some to be left
      if (magic_use(1) > 0) {
        magic_use(-1); // Put back the amount used to check
        if (instance_exists(global.inventory_inst))
          global.inventory.Bags[INVENTORY_BAG.MAIN].Status = INVENTORY_BAG_STATUS.CLOSING;
        with (obj_link) {
          // Using it again takes the cape off
          if (instance_exists(obj_cape)) {
            instance_destroy(obj_cape);
          } else {
            if (!star_active)
              instance_create_layer(x, y, "ObjsHigher_Upper", obj_cape);
          }
        }
      } else {
        _error = true;
      }
      break;

    default:
      if (_item_class == -1)
        break;

      if (item_can_use(_item_class, _item_index)) {
        item_consume(_item_class, _item_index);

        if (global.item_data[_item_class].Type == ITEM_TYPE.INV_STK || global.item_data[_item_class].Type == ITEM_TYPE.INV_NO_STK) {
          _inv_slot.Amount--;

          if (_inv_slot.Amount <= 0)
            inventory_delete_slot([_bag_index, _slot_index]);

          inventory_update();
        }
      } else {
        _error = true;
      }
      break;
  }

  if (_error)
    audio_play_sound_stopall(snd_error);

  return !_error;
}

/// @function inventory_use_ring(_item_index)
/// @desc Trades magic for what the ring gives: health, rupees, bombs or arrows.
/// @self Id.Instance
/// @param {Enum.RING} _item_index Variant of the ring
/// @return {Bool} True if the ring could not be used
function inventory_use_ring(_item_index) {
  var _magic_used = magic_use(8);
  if (_magic_used == 0)
    return true;

  var _error = false;
  switch (_item_index) {
    case RING.HEALTH:
      if (health_add(RING_HEALTH_AMOUNT) == 0)
        _error = true;
      else
        audio_play_sound(snd_health_refill, 1, false);
      break;

    case RING.RUPEES:
      if (!item_consume(ITEM_CLASS.RUPEE, 0, RING_RUPEE_AMOUNT))
        _error = true;
      else
        audio_play_sound(snd_rupee_get, 1, false);
      break;

    case RING.BOMBS:
      inventory_give_ammo(ITEM_CLASS.BOMBS, ITEM_CLASS.BOMB_BAG, RING_BOMB_AMOUNT);
      break;

    case RING.ARROWS:
      inventory_give_ammo(ITEM_CLASS.ARROWS, ITEM_CLASS.ARROW_QUIVER, RING_ARROW_AMOUNT);
      break;
  }

  if (_error) {
    // Nothing was gained, so give the magic back
    var _magic_data = global.inventory.ItemData[ITEM_CLASS.MAGIC];
    _magic_data.Amount = min(_magic_data.Amount + _magic_used, MAGIC_AMOUNT_MAX);
    return true;
  }

  audio_play_sound(snd_cane_magic, 1, false);
  audio_play_sound(snd_text_done, 1, false);
  audio_play_sound(snd_throw, 1, false);
  return false;
}

/// @function inventory_give_ammo(_item_class, _container_class, _amount)
/// @desc Gives Link bombs or arrows. If he has no room for them, they drop to the floor.
/// @self Id.Instance
/// @param {Enum.ITEM_CLASS} _item_class ITEM_CLASS.BOMBS or ITEM_CLASS.ARROWS
/// @param {Enum.ITEM_CLASS} _container_class Bag that holds them: the bomb bag or the quiver
/// @param {Real} _amount Amount to give
function inventory_give_ammo(_item_class, _container_class, _amount) {
  // With the bag, they are picked up like any pickup. Without it, they need a slot
  var _is_added = global.inventory.ItemData[_container_class].Owns[0]
    ? item_consume(_item_class, 0, _amount)
    : inventory_add(_item_class, 0, _amount);

  if (!_is_added) {
    var _drop_pos = item_drop_pos();
    item_drop(_drop_pos[0], _drop_pos[1], _item_class, 0, _amount, ITEM_FROM.INVENTORY);
  }
}

/// @function inventory_use_carried_item(_slot, _item_class, _item_index, _from_inventory)
/// @desc Takes a bomb, gem, orb or wish stone out of the bag, into Link's hands. With the item button,
/// bombs are placed on the floor instead.
/// @param {Array} _slot Slot the item is in, as [bag index, slot index]
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _item_index Index of the item in its class
/// @param {Bool} _from_inventory True when the item was used from the inventory screen
function inventory_use_carried_item(_slot, _item_class, _item_index, _from_inventory) {
  // No room to put something down in a doorway
  if (obj_link.in_door_block_item || obj_link.in_door_house || !obj_link.in_door_aligned)
    exit;

  var _obj_index;
  switch (_item_class) {
    case ITEM_CLASS.BOMBS:
      _obj_index = obj_bomb;
      break;
    case ITEM_CLASS.GEM:
      _obj_index = obj_gem;
      break;
    case ITEM_CLASS.ORB:
      _obj_index = obj_orb;
      break;
    case ITEM_CLASS.WISH_STONE:
      _obj_index = obj_wish_stone;
      break;
  }

  // Create it in front of Link
  var _x = obj_link.x;
  var _y = obj_link.y;
  switch (obj_link.facing) {
    case DIR_LEFT:
      _x -= 14;
      break;
    case DIR_RIGHT:
      _x += 14;
      break;
    case DIR_UP:
      _y -= 12;
      break;
    case DIR_DOWN:
      _y += 12;
      break;
  }
  var _inst = instance_create_layer(_x, _y, obj_link.layer, _obj_index, { from: ITEM_FROM.INVENTORY, floor_level: obj_link.floor_level });
  _inst.Index = _item_index;

  if (_item_class == ITEM_CLASS.BOMBS && !_from_inventory) {
    _inst.alarm[0] = BOMB_IGNITE_DELAY;
  } else {
    with (obj_link)
      link_update_state(LINK_STATE.PICK_UP, _inst);
  }

  // Inf. Bombs cheat
  if (!(_item_class == ITEM_CLASS.BOMBS && cheat_on("Cheat_Inf_Bombs")))
    inventory_add(_item_class, _item_index, -1, _slot);
}

/// @function inventory_get_pos_offset(_sprite_index, _item_index)
/// @desc Returns how far to move an item sprite so it sits centered in its slot.
/// @param {Asset.GMSprite} _sprite_index Sprite of the item
/// @param {Real} _item_index Variant of the item inside its class (e.g. a SWORDS or POTION value)
/// @return {Array} [x offset, y offset]
function inventory_get_pos_offset(_sprite_index, _item_index) {
  // Undoing the origin of the sprite is enough for most items. Smaller ones are moved a bit further
  var _offset = [sprite_get_xoffset(_sprite_index), sprite_get_yoffset(_sprite_index)];

  switch (_sprite_index) {
    case spr_item_boomerang:
    case spr_item_coupon:
    case spr_item_letter:
      _offset[0] += 1;
      _offset[1] += 3;
      break;

    case spr_item_mirror:
    case spr_item_book:
      _offset[0] += 1;
      _offset[1] += 1;
      break;

    case spr_item_arrow_quiver:
    case spr_item_arrows:
    case spr_item_bomb_bag:
    case spr_item_food_bag:
    case spr_item_pendant_bag:
    case spr_item_gem_bag:
    case spr_item_bow:
    case spr_item_map:
    case spr_item_compass:
    case spr_item_cane:
    case spr_item_cape:
    case spr_item_magic_large:
    case spr_item_rod:
    case spr_item_medallion:
    case spr_item_hookshot:
    case spr_item_gloves:
    case spr_item_lamp:
    case spr_item_sword_inventory:
    case spr_item_pendant:
    case spr_item_pop:
    case spr_item_potion:
    case spr_item_ring:
    case spr_item_kinstone:
    case spr_item_key_master:
    case spr_item_key_special:
    case spr_item_moon_pearl:
    case spr_item_mushroom:
    case spr_item_treasure:
      _offset[1] += 1;
      break;

    case spr_item_tunic:
    case spr_item_powder:
    case spr_item_wish_stone:
      _offset[1] += 2;
      break;
  }

  return _offset;
}

/// @function inventory_step_slots()
/// @desc Controls of the inventory screen while no item menu is open: moves the selector, equips items
/// and opens the item menu.
/// @self Id.Instance
function inventory_step_slots() {
  var _dir = DIR_NONE;
  if (input_check_pressed("up"))
    _dir = DIR_UP;
  else if (input_check_pressed("down"))
    _dir = DIR_DOWN;
  else if (input_check_pressed("left"))
    _dir = DIR_LEFT;
  else if (input_check_pressed("right"))
    _dir = DIR_RIGHT;

  if (_dir != DIR_NONE) {
    inventory_set_selector(_dir);
    hover_debounce = true;
    return;
  }

  var _bag_index = global.inventory.SlotSelected[0];
  var _slot_index = global.inventory.SlotSelected[1];
  var _item_class = global.inventory.Bags[_bag_index].Slots[_slot_index].ItemClass;
  if (_item_class == -1)
    return;

  var _can_equip = global.item_data[_item_class].CanEquip;
  if (_can_equip && global.hover_equip && hover_debounce) {
    // Equip on hover: once for every move of the selector
    inventory_try_equip(_bag_index, _slot_index);
    hover_debounce = false;
  } else if (_can_equip && input_check_pressed("item")) {
    inventory_try_equip(_bag_index, _slot_index);
  } else if (input_check_pressed("sword")) {
    inventory_open_item_menu();
  }
}

/// @function inventory_open_item_menu()
/// @desc Opens the menu for the selected item, on the first action that is possible.
/// @self Id.Instance
function inventory_open_item_menu() {
  var _slot = global.inventory.Bags[global.inventory.SlotSelected[0]].Slots[global.inventory.SlotSelected[1]];
  var _item_class = _slot.ItemClass;
  var _item_data = global.item_data[_item_class];

  // Info is always possible, so there is always something to select
  menu_item_enabled[INVENTORY_ACTION.EQUIP] = _item_data.CanEquip;
  menu_item_enabled[INVENTORY_ACTION.USE] = _item_data.CanUse && item_can_use(_item_class, _slot.ItemIndex);

  // The sword can also be dropped before the first dungeon
  var _can_drop = _item_data.CanDrop && !obj_link.in_door_facing;
  menu_item_enabled[INVENTORY_ACTION.DROP] = _can_drop || (_item_class == ITEM_CLASS.SWORD && global.level.Index == DUNGEON_LEVEL.START);

  menu_selection_index = 0;
  if (!menu_item_enabled[menu_selection_index])
    inventory_move_item_menu(1);

  menu_enable = true;

  audio_play_sound(snd_text_done, 1, false);
}

/// @function inventory_move_item_menu(_dir)
/// @desc Moves the selection of the item menu to the next possible action, wrapping around.
/// @self Id.Instance
/// @param {Real} _dir -1 for left, 1 for right
function inventory_move_item_menu(_dir) {
  do {
    menu_selection_index = (menu_selection_index + _dir + menu_items) mod menu_items;
  } until (menu_item_enabled[menu_selection_index]);
}

/// @function inventory_step_item_menu()
/// @desc Controls of the inventory screen while the item menu is open.
/// @self Id.Instance
function inventory_step_item_menu() {
  if (input_check_pressed("left")) {
    inventory_move_item_menu(-1);
    audio_play_sound(snd_text, 1, false);
  } else if (input_check_pressed("right")) {
    inventory_move_item_menu(1);
    audio_play_sound(snd_text, 1, false);
  } else if (input_check_pressed("sword")) {
    inventory_run_item_action(menu_selection_index);
  } else if (input_check_pressed("action")) {
    menu_enable = false;
  }
}

/// @function inventory_run_item_action(_action)
/// @desc Runs an action of the item menu on the selected item.
/// @self Id.Instance
/// @param {Enum.INVENTORY_ACTION} _action Action to run
function inventory_run_item_action(_action) {
  // Using an item decides for itself whether the menu closes
  if (_action == INVENTORY_ACTION.USE) {
    inventory_use_selected_item();
    return;
  }

  var _bag_index = global.inventory.SlotSelected[0];
  var _slot_index = global.inventory.SlotSelected[1];
  var _slot = global.inventory.Bags[_bag_index].Slots[_slot_index];

  switch (_action) {
    case INVENTORY_ACTION.EQUIP:
      if (!inventory_try_equip(_bag_index, _slot_index))
        audio_play_sound_stopall(snd_error);
      break;

    case INVENTORY_ACTION.DROP:
      var _drop_pos = item_drop_pos();
      var _dropped_item_inst = item_drop(_drop_pos[0], _drop_pos[1], _slot.ItemClass, _slot.ItemIndex, _slot.Amount, ITEM_FROM.INVENTORY);
      _dropped_item_inst.get_show_dialogue = false; // Link already knows the item when he picks it up again
      inventory_delete_slot(INVENTORY_SELECTED_SLOT);
      inventory_update();
      audio_play_sound(snd_text_done, 1, false);
      break;

    case INVENTORY_ACTION.INFO:
      // The Step event opens the dialogue box
      db_init = true;
      db_script = db_script_info;
      break;
  }

  menu_enable = false;
}

/// @function inventory_use_selected_item()
/// @desc Uses the selected item, then closes the item menu or the whole inventory if the item needs it.
/// Both stay open if the item could not be used.
/// @self Id.Instance
function inventory_use_selected_item() {
  var _bag_index = global.inventory.SlotSelected[0];
  var _slot_index = global.inventory.SlotSelected[1];
  var _slot = global.inventory.Bags[_bag_index].Slots[_slot_index];
  var _item_class = _slot.ItemClass; // Using the last one empties the slot, so remember what it was

  if (!item_can_use(_item_class, _slot.ItemIndex)) {
    audio_play_sound_stopall(snd_error);
    return;
  }

  var _is_used = inventory_use_item(INVENTORY_SELECTED_SLOT, true);
  audio_play_sound(snd_text_done, 1, false);
  if (!_is_used)
    return;

  switch (_item_class) {
    default:
      menu_enable = false;
      break;

    case ITEM_CLASS.RING:
      break; // Rings are often used several times in a row, so keep the menu open

    // Link holds these in his hands now, or changes right away
    case ITEM_CLASS.BOMBS:
    case ITEM_CLASS.ORB:
    case ITEM_CLASS.STAR:
    case ITEM_CLASS.GEM:
    case ITEM_CLASS.WISH_STONE:
      global.inventory.Bags[INVENTORY_BAG.MAIN].Status = INVENTORY_BAG_STATUS.CLOSING;
      break;

    // Also equip the cape, so the item button takes it off again
    case ITEM_CLASS.CAPE:
      menu_enable = false;
      global.inventory.SlotEquiped[0] = _bag_index;
      global.inventory.SlotEquiped[1] = _slot_index;
      global.inventory.Bags[INVENTORY_BAG.MAIN].Status = INVENTORY_BAG_STATUS.CLOSING;
      break;
  }
}

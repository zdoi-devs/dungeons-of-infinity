/// @function inventory_draw_bags()
/// @desc Draws every open bag with its items and selector.
/// @self Id.Instance
function inventory_draw_bags() {
  var _bag_alpha, _bag;
  for (var _b = 0; _b < INVENTORY_BAGS; _b++) {
    var _bag_index = global.inventory_draw_bag_order[_b];

    _bag = global.inventory.Bags[_bag_index];

    if (_bag.Status == INVENTORY_BAG_STATUS.CLOSED)
      continue;

    switch (global.inventory.Bags[INVENTORY_BAG.MAIN].Status) {
      case INVENTORY_BAG_STATUS.OPENING:
      case INVENTORY_BAG_STATUS.CLOSING:
        _bag_alpha = global.inventory.Bags[INVENTORY_BAG.MAIN].Position;
        break;

      default:
        _bag_alpha = 1;
        break;
    }

    pixel_render(false, false, true, spr_hud_window_inventory_pal, _bag_index, false, [],, _bag_alpha);
    draw_sprite_stretched(sprite_index, 0, obj_camera.X + _bag.X, obj_camera.Y + _bag.Y, _bag.W, _bag.H);
    shader_reset();

    draw_set_alpha(_bag_alpha);

    switch (_bag_index) {
      case INVENTORY_BAG.MAIN:
        // Main bag area
        for (var i = 0; i < global.inventory.Bags[INVENTORY_BAG.MAIN].Columns; i++) {
          var _slot = global.inventory.Bags[INVENTORY_BAG.MAIN].Slots[i];

          var _slot_x = obj_camera.X + _slot.X;
          var _slot_y = obj_camera.Y + _slot.Y;

          if (_slot.Enabled) {
            draw_sprite(spr_inventory_slot, 0, _slot_x, _slot_y);
          } else {
            var _pos_x = _slot_x + 10;
            var _pos_y = Y + 25;

            switch (i) {
              case INVENTORY_BAG.FOOD:
              case INVENTORY_BAG.BOMBS:
              case INVENTORY_BAG.PENDANTS:
              case INVENTORY_BAG.GEMS:
                draw_sprite(spr_inventory_greyed_bag, 0, _pos_x, _pos_y);
                break;
            }
          }

          inventory_draw_item(_bag_index, i);
        }

        // tunic
        draw_sprite(spr_hud_tunic, max(global.inventory.ItemData[ITEM_CLASS.TUNIC].Index, 0), obj_camera.X + global.inventory.Bags[INVENTORY_BAG.MAIN].Slots[0].X + 2, obj_camera.Y + global.inventory.Bags[INVENTORY_BAG.MAIN].Slots[0].Y + 4);

        // Main rows
        for (var i = global.inventory.Bags[INVENTORY_BAG.MAIN].Columns; i < global.inventory.Bags[INVENTORY_BAG.MAIN].SlotCount; i++) {
          var _slot = global.inventory.Bags[INVENTORY_BAG.MAIN].Slots[i];

          var _slot_x = obj_camera.X + _slot.X;
          var _slot_y = obj_camera.Y + _slot.Y;

          draw_sprite(_slot.Locked ? spr_inventory_slot_locked : spr_inventory_slot, 0, _slot_x, _slot_y);

          inventory_draw_item(_bag_index, i);
        }

        break;

      default:
        var _obj_offset_x = (_bag.X - _bag.X1);
        var _obj_offset_y = (_bag.Y - _bag.Y1);

        draw_set_alpha(_bag_alpha);

        for (var i = 0; i < _bag.SlotCount; i++) {
          var _slot_x = obj_camera.X + _bag.Slots[i].X + _obj_offset_x;
          var _slot_y = obj_camera.Y + _bag.Slots[i].Y + _obj_offset_y;
          draw_sprite(spr_inventory_slot, 0, _slot_x, _slot_y);
          inventory_draw_item(_bag_index, i, _obj_offset_x, _obj_offset_y);
        }

        break;
    }
  }

  var _bag_selected = global.inventory.SlotSelected[0];
  var _slot_selected = global.inventory.SlotSelected[1];

  var _selector_bag = global.inventory.Bags[_bag_selected];
  var _slot_offset_x = (_selector_bag.X - _selector_bag.X1);
  var _slot_offset_y = (_selector_bag.Y - _selector_bag.Y1);

  var _slot_position_x = global.inventory.Bags[_bag_selected].Slots[_slot_selected].X + _slot_offset_x;
  var _slot_position_y = global.inventory.Bags[_bag_selected].Slots[_slot_selected].Y + _slot_offset_y;

  draw_set_alpha(_bag.Position);

  draw_sprite_stretched(spr_inventory_selection, 0, obj_camera.X + _slot_position_x, obj_camera.Y + _slot_position_y, 20, 20);

  draw_set_alpha(1);
}

/// @function inventory_draw_item(_bag_index, _slot_index, [_offset_x], [_offset_y])
/// @desc Draws the item of one slot, with its amount or charge.
/// @self Id.Instance
/// @param {Enum.INVENTORY_BAG} _bag_index Bag to use
/// @param {Real} _slot_index Slot inside the bag
/// @param {Real} [_offset_x] Extra x offset
/// @param {Real} [_offset_y] Extra y offset
function inventory_draw_item(_bag_index, _slot_index, _offset_x = 0, _offset_y = 0) {
  var _item_class = global.inventory.Bags[_bag_index].Slots[_slot_index].ItemClass;
  var _item_index = global.inventory.Bags[_bag_index].Slots[_slot_index].ItemIndex;

  if (_item_class == -1)
    exit;

  // Get item sprite
  var _spr_ind;
  switch (_item_class) {
    case ITEM_CLASS.SWORD:
      _spr_ind = spr_item_sword_inventory;
      break;
    default:
      _spr_ind = object_get_sprite(obj_index_from_item_class(_item_class));
      break;
  }

  switch (_item_class) {
    case ITEM_CLASS.MOON_PEARL:
      _item_index = global.level.switch_block_active_color;
      break;
  }

  var _slot_position_x = obj_camera.X + global.inventory.Bags[_bag_index].Slots[_slot_index].X + _offset_x;
  var _slot_position_y = obj_camera.Y + global.inventory.Bags[_bag_index].Slots[_slot_index].Y + _offset_y;

  offset = inventory_get_pos_offset(_spr_ind, _item_index);
  var _draw_item_x = _slot_position_x + offset[0] + 2;
  var _draw_item_y = _slot_position_y + offset[1] + 1;

  draw_sprite(_spr_ind, _item_index, _draw_item_x, _draw_item_y);

  var _draw_amount, _item_amount;
  switch (_item_class) {
    case ITEM_CLASS.ARROW_QUIVER:
      if (global.inventory.ItemData[ITEM_CLASS.ARROW_QUIVER].Owns[0]) {
        _item_amount = global.inventory.ItemData[ITEM_CLASS.ARROWS].Amount[0];
        _draw_amount = true;
      }
      break;

    case ITEM_CLASS.FOOD_BAG:
    case ITEM_CLASS.BOMB_BAG:
    case ITEM_CLASS.PENDANT_BAG:
    case ITEM_CLASS.GEM_BAG:
      var _inventory_bag = item_class_to_inventory_bag(_item_class);
      if (global.inventory.ItemData[_item_class].Owns[0]) {
        _item_amount = bag_count[_inventory_bag];
        _draw_amount = _item_amount > 0;
      }
      break;

    default:
      _item_amount = global.inventory.Bags[_bag_index].Slots[_slot_index].Amount;
      _draw_amount = global.item_data[_item_class].Type == ITEM_TYPE.INV_CHRG || global.inventory.Bags[_bag_index].Slots[_slot_index].Amount > 1;
      break;
  }

  draw_set_halign(fa_right);

  if (_draw_amount) {
    draw_set_font(global.font_item_values);
    draw_text(_slot_position_x + 18, _slot_position_y + 11, _item_amount == 0 ? "O" : string(_item_amount));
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

  var _item_class = global.inventory.Bags[_bag_index].Slots[_slot_index].ItemClass;
  var _item_index = global.inventory.Bags[_bag_index].Slots[_slot_index].ItemIndex;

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
      with (obj_rod_charger) {
        if (rod_inserted)
          exit;
      }

      if (global.inventory.Bags[_bag_index].Slots[_slot_index].Amount > 0) {
        with (obj_link)
          link_update_state(LINK_STATE.ROD);
        inventory_add(_item_class, _item_index, -1, [_bag_index, _slot_index]);
        inventory_update();
      } else {
        _error = true;
      }

      break;

    case ITEM_CLASS.RING:
      _error = inventory_use_ring(_item_index, _error);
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
      if (magic_use(1) > 0) {
        magic_use(-1); // Put back the amount used to check
        if (instance_exists(global.inventory_inst))
          global.inventory.Bags[INVENTORY_BAG.MAIN].Status = INVENTORY_BAG_STATUS.CLOSING;
        with (obj_link) {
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
          global.inventory.Bags[_bag_index].Slots[_slot_index].Amount--;

          if (global.inventory.Bags[_bag_index].Slots[_slot_index].Amount <= 0)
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

/// @function inventory_use_ring(_item_index, _error)
/// @desc Turns Link into the form of the equipped ring, or back.
/// @self Id.Instance
/// @param {Real} _item_index Index of the item in its class
/// @param {Bool} _error True when the item can't be used
/// @return {Bool} True when the item can't be used
function inventory_use_ring(_item_index, _error) {
  var _magic_used = magic_use(8);
  if (_magic_used == 0) {
    _error = true;
  } else {
    switch (_item_index) {
      case RING.HEALTH:
        if (health_add(RING_HEALTH_AMOUNT) == 0) {
          _error = true;
          break;
        }
        audio_play_sound(snd_health_refill, 1, false);
        break;
      case RING.RUPEES:
        if (!item_consume(ITEM_CLASS.RUPEE, 0, RING_RUPEE_AMOUNT)) {
          _error = true;
          break;
        }
        audio_play_sound(snd_rupee_get, 1, false);
        break;
      case RING.BOMBS:
        var _added;
        if (global.inventory.ItemData[ITEM_CLASS.BOMB_BAG].Owns[0]) {
          _added = item_consume(ITEM_CLASS.BOMBS, 0, RING_BOMB_AMOUNT);
        } else {
          _added = inventory_add(ITEM_CLASS.BOMBS, 0, RING_BOMB_AMOUNT);
        }

        if (!_added) {
          var _drop_pos = item_drop_pos();
          item_drop(_drop_pos[0], _drop_pos[1], ITEM_CLASS.BOMBS, 0, RING_BOMB_AMOUNT, ITEM_FROM.INVENTORY);
        }
        break;

      case RING.ARROWS:
        if (global.inventory.ItemData[ITEM_CLASS.ARROW_QUIVER].Owns[0]) {
          _added = item_consume(ITEM_CLASS.ARROWS, 0, RING_ARROW_AMOUNT);
        } else {
          _added = inventory_add(ITEM_CLASS.ARROWS, 0, RING_ARROW_AMOUNT);
        }
        if (!_added) {
          var _drop_pos = item_drop_pos();
          item_drop(_drop_pos[0], _drop_pos[1], ITEM_CLASS.ARROWS, 0, RING_ARROW_AMOUNT, ITEM_FROM.INVENTORY);
        }
        break;
    }

    if (_error)
      global.inventory.ItemData[ITEM_CLASS.MAGIC].Amount = min(global.inventory.ItemData[ITEM_CLASS.MAGIC].Amount + _magic_used, MAGIC_AMOUNT_MAX);
  }

  if (!_error) {
    if (_magic_used > 0) {
      audio_play_sound(snd_cane_magic, 1, false);
      audio_play_sound(snd_text_done, 1, false);
      audio_play_sound(snd_throw, 1, false);
    } else {
      _error = true;
    }
  }

  return _error;
}

/// @function inventory_use_carried_item(_slot, _item_class, _item_index, _from_inventory)
/// @desc Takes a bomb, gem, orb or wish stone out of the bag, into Link's hands.
/// @param {Real} _slot Slot the item is in
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _item_index Index of the item in its class
/// @param {Bool} _from_inventory True when the item was used from the inventory screen
function inventory_use_carried_item(_slot, _item_class, _item_index, _from_inventory) {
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

  var _inst;
  switch (obj_link.facing) {
    case DIR_LEFT:
      _inst = instance_create_layer(obj_link.x - 14, obj_link.y, obj_link.layer, _obj_index, { from: ITEM_FROM.INVENTORY, floor_level: obj_link.floor_level });
      break;
    case DIR_RIGHT:
      _inst = instance_create_layer(obj_link.x + 14, obj_link.y, obj_link.layer, _obj_index, { from: ITEM_FROM.INVENTORY, floor_level: obj_link.floor_level });
      break;
    case DIR_UP:
      _inst = instance_create_layer(obj_link.x, obj_link.y - 12, obj_link.layer, _obj_index, { from: ITEM_FROM.INVENTORY, floor_level: obj_link.floor_level });
      break;
    case DIR_DOWN:
      _inst = instance_create_layer(obj_link.x, obj_link.y + 12, obj_link.layer, _obj_index, { from: ITEM_FROM.INVENTORY, floor_level: obj_link.floor_level });
      break;
  }
  _inst.Index = _item_index;

  with (obj_link) {
    if (_item_class == ITEM_CLASS.BOMBS) {
      if (!_from_inventory) {
        _inst.alarm[0] = BOMB_IGNITE_DELAY; // Ignite bomb
        break; // If not using bomb from inventory, don't pickup
      }
    }
    link_update_state(LINK_STATE.PICK_UP, _inst);
  }

  // Inf. Bombs cheat
  if (!(_item_class == ITEM_CLASS.BOMBS && cheat_on("Cheat_Inf_Bombs")))
    inventory_add(_item_class, _item_index, -1, _slot);

  if (obj_link.state == LINK_STATE.PICK_UP)
    exit;
}

/// @function inventory_get_pos_offset(_sprite_index, _item_index)
/// @desc Returns how far to move an item sprite so it sits centered in its slot.
/// @self Id.Instance
/// @param {Asset.GMSprite} _sprite_index Sprite of the item
/// @param {Real} _item_index Variant of the item inside its class (e.g. a SWORDS or POTION value)
/// @return {Array} [x offset, y offset]
function inventory_get_pos_offset(_sprite_index, _item_index) {
  // Inventory sprites have all sorts of sizes and x/y offsets, so this function sends back how much we wish to offset the sprite when drawing it on the inventory sprite.
  // Default is just sprite_get_x/yoffset(), most sprites this will already work. Some others we shift some more

  offset[0] = sprite_get_xoffset(_sprite_index);
  offset[1] = sprite_get_yoffset(_sprite_index);

  switch (_sprite_index) {
    case spr_item_boomerang:
    case spr_item_coupon:
    case spr_item_letter:
      offset[0] += 1;
      offset[1] += 3;
      break;

    case spr_item_mirror:
    case spr_item_book:
      offset[0] += 1;
      offset[1] += 1;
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
      offset[1] += 1;
      break;

    case spr_item_tunic:
    case spr_item_powder:
    case spr_item_wish_stone:
      offset[1] += 2;
      break;
  }

  return offset;
}

/// @function inventory_move_selection(_bag_index_selected, _slot_index_selected, _item_class_selected, _item_index_selected)
/// @desc Moves the cursor of the inventory screen.
/// @self Id.Instance
/// @param {Real} _bag_index_selected Bag of the selected slot
/// @param {Real} _slot_index_selected Selected slot
/// @param {Enum.ITEM_CLASS} _item_class_selected Item in the selected slot, or -1
/// @param {Real} _item_index_selected Index of the selected item in its class
function inventory_move_selection(_bag_index_selected, _slot_index_selected, _item_class_selected, _item_index_selected) {
  if (input_check_pressed("up")) {
    inventory_set_selector(DIR_UP);
    hover_debounce = true;
  } else if (input_check_pressed("down")) {
    inventory_set_selector(DIR_DOWN);
    hover_debounce = true;
  } else if (input_check_pressed("left")) {
    inventory_set_selector(DIR_LEFT);
    hover_debounce = true;
  } else if (input_check_pressed("right")) {
    inventory_set_selector(DIR_RIGHT);
    hover_debounce = true;
  } else if (_item_class_selected != -1) {
    if (global.hover_equip == true && hover_debounce == true && global.item_data[_item_class_selected].CanEquip) {
      var _target = inventory_resolve_bomb_bag(_bag_index_selected, _slot_index_selected);
      if (_target[0] != -1) {
        global.inventory.SlotEquiped[0] = _target[0];
        global.inventory.SlotEquiped[1] = _target[1];
        audio_play_sound(snd_text_done, 1, false);
      }
      hover_debounce = false;
    } else if (input_check_pressed("item") && global.item_data[_item_class_selected].CanEquip) {
      var _target = inventory_resolve_bomb_bag(_bag_index_selected, _slot_index_selected);
      if (_target[0] != -1) {
        global.inventory.SlotEquiped[0] = _target[0];
        global.inventory.SlotEquiped[1] = _target[1];
        audio_play_sound(snd_text_done, 1, false);
      }
    } else if (input_check_pressed("sword")) {
      // Enable menu items based on conditions
      menu_item_grid[# 1, 0] = global.item_data[_item_class_selected].CanEquip;

      menu_item_grid[# 1, 1] = global.item_data[_item_class_selected].CanUse && item_can_use(_item_class_selected, _item_index_selected);

      var _can_drop = global.item_data[_item_class_selected].CanDrop && !obj_link.in_door_facing;
      menu_item_grid[# 1, 2] = _can_drop || (_item_class_selected == ITEM_CLASS.SWORD && global.level.Index == DUNGEON_LEVEL.START);

      menu_selection_index = 0;
      while (!menu_item_grid[# 1, menu_selection_index]) {
        menu_selection_index = (menu_selection_index + 1) mod menu_items;
      }

      menu_enable = true;

      audio_play_sound(snd_text_done, 1, false);
    }
  }
}

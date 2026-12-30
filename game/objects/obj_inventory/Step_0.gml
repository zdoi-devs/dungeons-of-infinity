/// @description obj_inventory Step Event

link_pause_hit_flashing_timer();

if (global.inventory.Bags[INVENTORY_BAG.MAIN].Status == INVENTORY_BAG_STATUS.CLOSING)
  exit;

var _item_used, _item_class, _bag_index, _slot_index;
if (!db_started && !instance_exists(global.db_inst)) {
  if (menu_enable) {
    if (input_check_pressed("left")) {
      menu_selection_index--;
      if (menu_selection_index < 0)
        menu_selection_index = menu_items - 1;
      while (!menu_item_grid[# 1, menu_selection_index]) {
        menu_selection_index--;
        if (menu_selection_index < 0)
          menu_selection_index = menu_items - 1;
      }
      audio_play_sound(snd_text, 1, false);
    } else if (input_check_pressed("right")) {
      menu_selection_index = (menu_selection_index + 1) mod menu_items;
      while (!menu_item_grid[# 1, menu_selection_index]) {
        menu_selection_index = (menu_selection_index + 1) mod menu_items;
      }
      audio_play_sound(snd_text, 1, false);
    } else if (input_check_pressed("sword")) {
      if (menu_item_grid[# 1, menu_selection_index]) {
        _bag_index = global.inventory.SlotSelected[0];
        _slot_index = global.inventory.SlotSelected[1];

        var _bag = global.inventory.Bags[_bag_index];
        var _slot = _bag.Slots[_slot_index];

        _item_class = _slot.ItemClass;
        var _item_index = _slot.ItemIndex;

        switch (menu_selection_index) {
          case 0: // equip
            var _target = inventory_resolve_bomb_bag(_bag_index, _slot_index);
            if (_target[0] != -1) {
              global.inventory.SlotEquiped[0] = _target[0];
              global.inventory.SlotEquiped[1] = _target[1];
              audio_play_sound(snd_text_done, 1, false);
            } else {
              audio_play_sound_stopall(snd_error);
            }
            break;

          case 1: // use
            if (item_can_use(_item_class, _item_index)) {
              _item_used = inventory_use_item(INVENTORY_SELECTED_SLOT, true);
              audio_play_sound(snd_text_done, 1, false);
            } else {
              _item_used = false;
              audio_play_sound_stopall(snd_error);
            }
            break;

          case 2: // drop
            var _drop_pos = item_drop_pos();
            var _dopped_item_inst = item_drop(_drop_pos[0], _drop_pos[1], _item_class, _item_index, _slot.Amount, ITEM_FROM.INVENTORY);
            _dopped_item_inst.get_show_dialogue = false;
            inventory_delete_slot(INVENTORY_SELECTED_SLOT);

            inventory_update();

            audio_play_sound(snd_text_done, 1, false);
            break;

          case 3: // info
            db_init = true;
            db_script = db_script_info;
            break;
        }
      }

      if (menu_selection_index == 1) { // Use item
        if (_item_used) {
          switch (_item_class) {
            default:
              menu_enable = false;
              break;

            case ITEM_CLASS.BOMBS:
            case ITEM_CLASS.ORB:
            case ITEM_CLASS.STAR:
            case ITEM_CLASS.GEM:
            case ITEM_CLASS.WISH_STONE:
              global.inventory.Bags[INVENTORY_BAG.MAIN].Status = INVENTORY_BAG_STATUS.CLOSING;
              exit;

            case ITEM_CLASS.RING: // Don't disable the menu if using a ring since you generally want to use it multiple times in a row
              break;
          }

          // Also equip certain items
          switch (_item_class) {
            case ITEM_CLASS.CAPE:
              global.inventory.SlotEquiped[0] = _bag_index;
              global.inventory.SlotEquiped[1] = _slot_index;
              global.inventory.Bags[INVENTORY_BAG.MAIN].Status = INVENTORY_BAG_STATUS.CLOSING;
              exit;
          }
        }
      } else {
        menu_enable = false;
      }
    } else if (input_check_pressed("action")) {
      menu_enable = false;
    }
  } else {
    var _bag_index_selected = global.inventory.SlotSelected[0];
    var _slot_index_selected = global.inventory.SlotSelected[1];

    var _bag = global.inventory.Bags[_bag_index_selected];
    var _slot = _bag.Slots[_slot_index_selected];

    var _item_class_selected = _slot.ItemClass;
    var _item_index_selected = _slot.ItemIndex;

    inventory_move_selection(_bag_index_selected, _slot_index_selected, _item_class_selected, _item_index_selected);
  }
}

if (db_init) {
  global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box);
  global.db_inst.depth = depth - 1;
  global.db_inst.Y = global.inventory.DialogueBox_Y;

  global.db_inst.script = db_script;
  db_init = false;
  db_started = true;
}

if (db_started) {
  if (!instance_exists(global.db_inst)) {
    db_started = false;
  }
}

/// @description obj_hungry_guy Step Event

if (db_init) {
  global.db_inst = instance_create_layer(0, 0, "System", obj_dialogue_box);

  global.db_inst.script = db_script;

  db_init = false;
  db_started = true;
}

var _food_value;
if (db_started) {
  if (!instance_exists(global.db_inst)) {
    if (global.db_exit_code == 1) {
      // Find cheapest food item to give
      var _food_bag_index = -1;
      var _food_slot_index = -1;
      var _food_min_value = 100;

      for (var _bag_index = 0; _bag_index < INVENTORY_BAGS; _bag_index++) {
        var _bag = global.inventory.Bags[_bag_index];

        if (!_bag.Owns)
          continue;

        for (var _slot_index = 0; _slot_index < _bag.SlotCount; _slot_index++) {
          var _slot = _bag.Slots[_slot_index];

          if (_slot.Locked || _slot.Ignore)
            continue;

          var _item_class = _slot.ItemClass;
          var _item_index = _slot.ItemIndex;

          switch (_item_class) {
            case ITEM_CLASS.FOOD:
              switch (_item_index) {
                default:
                  _food_value = food_hearts(_item_index);
                  break;
                case FOOD.GOLDEN_EGG:
                  _food_value = 0; // Make this the highest priority
                  break;
              }
              break;

            case ITEM_CLASS.POP:
              _food_value = POP_HEARTS;
              break;

            case ITEM_CLASS.POTION:
              switch (_item_index) {
                case POTION.MILK:
                  _food_value = MILK_HEARTS;
                  break;

                default:
                  continue;
              }
              break;

            default:
              continue;
          }

          if (_food_value < _food_min_value) {
            _food_min_value = _food_value;
            _food_bag_index = _bag_index;
            _food_slot_index = _slot_index;
          }
        }
      }

      var _food_slot = global.inventory.Bags[_food_bag_index].Slots[_food_slot_index];

      if (_food_slot.ItemClass == ITEM_CLASS.FOOD && _food_slot.ItemIndex == FOOD.GOLDEN_EGG) {
        var _rupee_inst = item_spawn(ITEM_CLASS.RUPEE, obj_link.x, obj_link.y - 16, ITEM_FROM.KINSTONE_GOLD, ITEM_SPAWN_TYPE.FLOAT, floor_level);
        with (_rupee_inst) {
          setup = false;
          rupee_init(500);
        }
      } else {
        item_spawn(ITEM_CLASS.RUPEE, obj_link.x, obj_link.y - 16, ITEM_FROM.KINSTONE_GREEN, ITEM_SPAWN_TYPE.FLOAT, floor_level);
      }

      audio_play_sound(snd_item_get_fanfare, 1, false);

      with (obj_link)
        link_update_state(LINK_STATE.TREASURE_OPENING);
      global.paused = true;

      inventory_add(_food_slot.ItemClass, _food_slot.ItemIndex, -1, [_food_bag_index, _food_slot_index]);

      received_food = true;
    }
    db_started = false;
  }
}

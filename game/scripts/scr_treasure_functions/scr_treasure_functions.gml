// Feather disable GM2064

/// @function treasure_open(_inst)
/// @desc Opens a small treasure and releases its contents, or a curse.
/// @param {Id.Instance} _inst Treasure to open
function treasure_open(_inst) {
  var _do_curse;
  switch (global.challenge_options[CHALLENGE_OPTION.CURSES]) {
    default: // 0 and 1
      _do_curse = chance_roll(CHANCE_CURSE) && !from_any_kinstone(_inst.contents_from) && global.level.Index != DUNGEON_LEVEL.CASTLE && global.level.Index != DUNGEON_LEVEL.VILLAGE && global.level.Index != DUNGEON_LEVEL.MINES;
      break;

    case 2:
      _do_curse = chance_roll(CHANCE_CURSE) && !from_any_kinstone(_inst.contents_from);
      break;

    case 3:
      _do_curse = chance_roll(CHANCE_CURSE);
      break;
  }

  if (!global.cursed && _inst.contents_obj == RANDOM_ITEM && _do_curse) {
    var _cursed_inst = instance_create_layer(_inst.x, _inst.y - 12, "ObjsHighest", obj_cursed);

    if (from_any_store(_inst.from))
      _cursed_inst.depth = _inst.depth - 10; // Otherwise when link is holding treasure from shop, curse animation is behind treasure
  } else {
    if (_inst.contents_obj == RANDOM_ITEM) {
      _inst.contents_obj = probs_random_item_class(_inst.contents_from);

      if (global.swordless) {
        if (_inst.contents_obj != ITEM_CLASS.BOW) {
          if (item_allowed(ITEM_CLASS.BOW)) {
            // Give more chance that a bow is generated if swordless
            if (chance_roll(CHANCE_SPAWN_TREASURE_BOW_SWORDLESS))
              _inst.contents_obj = ITEM_CLASS.BOW;
          }
        }
      } else {
        if (_inst.contents_obj != ITEM_CLASS.SWORD) {
          if (global.inventory.ItemData[ITEM_CLASS.SWORD].Index == 0 && global.level.Index > DUNGEON_LEVEL.CASTLE && !from_any_kinstone(_inst.from)) {
            if (item_allowed(ITEM_CLASS.SWORD)) {
              // Give more chance that a sword is generated the further you go downwith with only a level 0 sword
              if (chance_roll(CHANCE_SPAWN_TREASURE_SWORD))
                _inst.contents_obj = ITEM_CLASS.SWORD;
            }
          }
        }
      }

      // Extra prob in case you're cursed and shops can't sell to you, it can be tricky to find a heart container
      if (curse_check(CURSE_EFFECTS.SHOPS_NO_SELL)) {
        if (_inst.contents_obj != ITEM_CLASS.HEART_PIECE) {
          if (global.curse_task_item == ITEM_CLASS.HEART_PIECE) {
            if (item_allowed(ITEM_CLASS.HEART_PIECE)) {
              if (chance_roll(CHANCE_CURSE_EXTRA_CHANCE_TREASURE_HEART_PIECE))
                _inst.contents_obj = ITEM_CLASS.HEART_PIECE;
            }
          }
        }
      }

      if (curse_check(CURSE_EFFECTS.HEALTH_NO_VALUE)) {
        if (_inst.contents_obj == ITEM_CLASS.HEART_PIECE) {
          if (global.curse_task == CURSE_TASKS.TREASURES && global.curse_task_count == 1) {
            global.curse_treasure_heart_piece = true; // See curse script for explanation
          }
        }
      }

      if (curse_check(CURSE_EFFECTS.RUPEES_NO_VALUE)) {
        if (_inst.contents_obj == ITEM_CLASS.RUPEE) {
          if (global.curse_task == CURSE_TASKS.TREASURES && global.curse_task_count == 1) {
            global.curse_treasure_rupees = true; // See curse script for explanation
          }
        }
      }
    }

    var _item = item_spawn(_inst.contents_obj, _inst.x, _inst.y - 6, _inst.contents_from, ITEM_SPAWN_TYPE.FLOAT, UPPER);
    if (_item != noone) {
      _item.depth = 0;
      audio_play_sound(snd_chest_open, 1, false);
    } else {
      audio_play_sound(snd_arrow_hit, 1, false);
      msg_box(text_get("message.nothing_inside"));
    }
  }

  _inst.image_index = 1;

  global.stats_to_add[STAT.TREASURES]++;
}

/// @function treasure_large_open(_inst)
/// @desc Opens a large treasure and releases its contents.
/// @param {Id.Instance} _inst Treasure to open
function treasure_large_open(_inst) {
  var _item = item_spawn(_inst.contents_obj == RANDOM_ITEM ? probs_random_item_class(ITEM_FROM.LARGE_TREASURE) : _inst.contents_obj, _inst.x + 16, _inst.y + 6, ITEM_FROM.LARGE_TREASURE, ITEM_SPAWN_TYPE.FLOAT, UPPER);

  if (_item != noone) {
    audio_play_sound(snd_chest_open, 1, false);
  } else {
    audio_play_sound(snd_arrow_hit, 1, false);
    msg_box(text_get("message.nothing_inside"));
  }

  _inst.image_index = 1;

  global.stats_to_add[STAT.TREASURES]++;
}

/// @function treasure_set_sprite_index(_inst)
/// @desc Picks the sprite of a treasure: key chests look different, and so do chests at Christmas.
/// @param {Id.Instance} _inst Treasure to update
function treasure_set_sprite_index(_inst) {
  if (_inst.contents_obj == ITEM_CLASS.KEY) {
    _inst.sprite_index = (global.xmas ? spr_item_treasure_xmas_key : spr_item_treasure_key);
  } else {
    _inst.sprite_index = (global.xmas ? choose(spr_item_treasure_xmas1, spr_item_treasure_xmas2) : spr_item_treasure);
  }
}

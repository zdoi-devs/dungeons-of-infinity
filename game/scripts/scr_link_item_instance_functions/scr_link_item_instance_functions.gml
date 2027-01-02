// Feather disable GM2064

/// @function link_interact()
/// @desc Handles the action button: talking, reading, opening, lifting, pushing, buying and dashing.
/// @self Id.Instance
function link_interact() {
  switch (state) {
    case LINK_STATE.SWORD_SPIN:
    case LINK_STATE.SWORD_POKE:
    case LINK_STATE.STAR:
    case LINK_STATE.HIT:
      exit;
  }

  if (global.save_level) {
    if (obj_link.facing == DIR_RIGHT) {
      var _save_tent_inst = instance_position(bbox_right, y, obj_save_tent);
      if (_save_tent_inst != noone) {
        msg_box(text_get("message.save_and_quit"), true);
        _save_tent_inst.db_started = true;
      }
    }
  }

  var _holding_item = (item_holding != noone && instance_exists(item_holding));

  if (_holding_item && !in_door_facing && in_door_aligned) {
    link_update_state(LINK_STATE.THROWING);
    exit;
  }

  if (link_interact_treasure())
    exit;

  if (link_interact_shop(_holding_item))
    exit;

  if (link_interact_kinstone_sign())
    exit;

  // consume/pickup inventory full item

  if (link_interact_pickup_item())
    exit;

  if (link_interact_lift())
    exit;

  if (link_interact_torch())
    exit;

  if (link_interact_npc())
    exit;

  if (link_interact_curtain())
    exit;

  if (global.level.Index == DUNGEON_LEVEL.VILLAGE) {
    // Old Lady NPC

    if (link_interact_village())
      exit;
  }

  // Prisoners
  if (global.level.Index == DUNGEON_LEVEL.CASTLE_JAILS) {
    if (facing == DIR_UP) {
      var _prisoner_inst = collision_rectangle(x - 16, y - 48, x + 16, y, obj_prisoner, false, true);
      if (_prisoner_inst != noone) {
        _prisoner_inst.db_init = true;
        exit;
      }
    }
  }

  if (link_can_dash())
    link_start_dash();
}

/// @function link_interact_treasure()
/// @desc Opens the treasure chest above Link.
/// @self Id.Instance
/// @return {Bool} True if the caller has to stop here
function link_interact_treasure() {
  // Treasure Small
  var _treasure_inst = instance_position(x, bbox_top - 3, obj_item_treasure);
  if (_treasure_inst != noone && facing == DIR_UP && _treasure_inst.visible && _treasure_inst.sprite_index != spr_item_treasure_block && _treasure_inst.image_index == 0) {
    link_update_state(LINK_STATE.TREASURE_OPENING);
    treasure_open(_treasure_inst);
    return true;
  }

  // Treasure Large
  _treasure_inst = instance_position(x, bbox_top - 3, obj_treasure_large);
  if (_treasure_inst != noone && facing == DIR_UP && _treasure_inst.visible && _treasure_inst.image_index == 0) {
    link_update_state(LINK_STATE.TREASURE_OPENING);
    treasure_large_open(_treasure_inst);
    return true;
  }

  return false;
}

/// @function link_interact_shop(_holding_item)
/// @desc Talks to the shop, or buys the item in front of Link.
/// @self Id.Instance
/// @param {Bool} _holding_item True when Link carries something
/// @return {Bool} True if the caller has to stop here
function link_interact_shop(_holding_item) {
  // Store
  if (obj_link.facing == DIR_UP && !_holding_item) {
    var _wall_inst = instance_place(x, y - 6, obj_shop_wall);
    if (_wall_inst != noone) {
      if (_wall_inst.floor_level == obj_link.floor_level) {
        var _shop_inst = _wall_inst.shop_inst;

        if (_shop_inst != noone) {
          // We have to check all items in front of shop and make sure they are FromShop, since other dropped items may be sitting in front also.
          ds_list_clear(collided_shop_item_list);

          var _shop_items = collision_rectangle_list(x - 4, y - 30, x + 4, y - 16, obj_item, false, true, collided_shop_item_list, false);

          for (var i = 0; i < _shop_items; i++) {
            shop_item_look = collided_shop_item_list[| i];
            if (shop_item_look != noone) {
              if (shop_item_look.shop_item && from_any_store(shop_item_look.from)) {
                link_update_state(LINK_STATE.STANDING);
                _shop_inst.db_init = true;
                return true;
              }
            }
          }
        }
      }
    }
  }

  return false;
}

/// @function link_interact_kinstone_sign()
/// @desc Uses the kinstone lock below Link or reads the sign above him.
/// @self Id.Instance
/// @return {Bool} True if the caller has to stop here
function link_interact_kinstone_sign() {
  // Kinstones
  if (facing == DIR_DOWN) {
    var _kinstone_inst = instance_position(x, bbox_bottom - 9, obj_item_kinstone_main);

    if (_kinstone_inst != noone) {
      if (_kinstone_inst.state == KINSTONE_STATE.IDLE) {
        _kinstone_inst.db_init = true;
        return true;
      }
    }
  }

  // Sign
  if (facing == DIR_UP) {
    var _sign_inst = instance_position(x, bbox_top - 3, obj_sign);
    if (_sign_inst != noone) {
      if (_sign_inst.active) {
        _sign_inst.db_init = true;
        return true;
      }
    }
  }

  return false;
}

/// @function link_interact_pickup_item()
/// @desc Uses or picks up the item Link stands at.
/// @self Id.Instance
/// @return {Bool} True if the caller has to stop here
function link_interact_pickup_item() {
  var _can_pickup_inst = noone;
  if (inventory_full_inst != noone) {
    if (inventory_full_inst.can_consume) {
      var _item_inst = inventory_full_inst.item_inst;
      item_consume(_item_inst.class, _item_inst.Index);
      if (_item_inst.class == ITEM_CLASS.POTION && _item_inst.Index == POTION.ANTIDOTE)
        _item_inst.get_sound = noone;
      if (_item_inst.get_sound != noone)
        sound_play(_item_inst.get_sound);
      _item_inst.Amount--;
      if (_item_inst.Amount <= 0) {
        instance_destroy(_item_inst);
        instance_destroy(inventory_full_inst);
        inventory_full_inst = noone;
      }
      return true;
    }

    if (inventory_full_inst.can_pickup) {
      _can_pickup_inst = link_check_pickup_item(inventory_full_inst.item_inst);
      if (_can_pickup_inst != noone)
        return true;
    }
  }

  if (_can_pickup_inst == noone) {
    if (link_check_pickup_item(obj_item_orb) != noone)
      return true;
    if (link_check_pickup_item(obj_item_bombs) != noone)
      return true;
    if (link_check_pickup_item(obj_item_gem) != noone)
      return true;
    if (link_check_pickup_item(obj_item_wish_stone) != noone)
      return true;
  }

  return false;
}

/// @function link_interact_lift()
/// @desc Lifts the object in front of Link.
/// @self Id.Instance
/// @return {Bool} True if the caller has to stop here
function link_interact_lift() {
  var _inst;
  switch (facing) {
    case DIR_LEFT:
      _inst = instance_place(bbox_left, y, obj_pickup_obj);
      break;
    case DIR_RIGHT:
      _inst = instance_place(bbox_right, y, obj_pickup_obj);
      break;
    case DIR_UP:
      _inst = instance_place(x, bbox_top + 9, obj_pickup_obj);
      break;
    case DIR_DOWN:
      _inst = instance_place(x, bbox_bottom + 2, obj_pickup_obj);
      break;
  }
  if (_inst != noone) {
    var _pickup = true;

    switch (_inst.object_index) {
      case obj_orb: // There's never a need to pick up these objs, anytime you would need to pick them up they would be in their oItem_ form
      case obj_gem:
      case obj_wish_stone:
        _pickup = false;
        break;

      default:
        if (_inst.hidden || _inst.state == PICKUP_OBJ_STATE.DESTROYED)
          _pickup = false;
        if (_inst.state == PICKUP_OBJ_STATE.TRAVELLING && _inst.z > 2 && _inst.bounces > 1)
          _pickup = false;
        break;
    }

    if (_pickup) {
      link_update_state(LINK_STATE.PICK_UP, _inst);
      if (_inst.object_index == obj_bomb) {
        if (global.level.Index != DUNGEON_LEVEL.AGHANIM2 && !_inst.red) { // For Aghanim fight, bombs must ignite even when picking up
          _inst.alarm[0] = -1; // Don't ignite it if picking up bomb item, it'll be ignited when thrown. This also cancels igniting a bomb if it wasn't ignited yet
        }
      }
      return true;
    }
  }

  return false;
}

/// @function link_interact_torch()
/// @desc Lights the torch in front of Link when he owns the lamp.
/// @self Id.Instance
/// @return {Bool} True if the caller has to stop here
function link_interact_torch() {
  // Light Torch
  if (global.inventory.ItemData[ITEM_CLASS.LAMP].Index > -1 && !instance_exists(obj_lamp_flame)) {
    var _inst = noone;
    switch (facing) {
      case DIR_LEFT:
        _inst = instance_place(bbox_left, y, obj_torch);
        break;
      case DIR_RIGHT:
        _inst = instance_place(bbox_right, y, obj_torch);
        break;
      case DIR_UP:
        _inst = instance_place(x, bbox_top + 9, obj_torch);
        break;
      case DIR_DOWN:
        _inst = instance_place(x, bbox_bottom + 2, obj_torch);
        break;
    }
    if (_inst != noone) {
      if (!_inst.lit) {
        _inst.Lighting = true;
        return true;
      }
    }
  }

  return false;
}

/// @function link_interact_npc()
/// @desc Talks to the character in front of Link.
/// @self Id.Instance
/// @return {Bool} True if the caller has to stop here
function link_interact_npc() {
  // Dead/Hungry Guy
  var _dead_guy_inst;
  switch (facing) {
    case DIR_LEFT:
      _dead_guy_inst = instance_position(bbox_left - 5, y - 6, obj_dead_hungry_guy);
      break;
    case DIR_RIGHT:
      _dead_guy_inst = instance_position(bbox_right + 5, y - 6, obj_dead_hungry_guy);
      break;
    case DIR_UP:
      _dead_guy_inst = instance_position(x, bbox_top - 3, obj_dead_hungry_guy);
      break;
    case DIR_DOWN:
      _dead_guy_inst = instance_position(x, bbox_bottom + 3, obj_dead_hungry_guy);
      break;
  }
  if (_dead_guy_inst != noone) {
    _dead_guy_inst.db_init = true;
    return true;
  }

  // HeartGuy
  var _heart_guy_inst;
  switch (facing) {
    case DIR_LEFT:
      _heart_guy_inst = instance_position(bbox_left - 5, y - 6, obj_heart_guy);
      break;
    case DIR_RIGHT:
      _heart_guy_inst = instance_position(bbox_right + 5, y - 6, obj_heart_guy);
      break;
    case DIR_UP:
      _heart_guy_inst = instance_position(x, bbox_top - 3, obj_heart_guy);
      break;
    case DIR_DOWN:
      _heart_guy_inst = instance_position(x, bbox_bottom + 3, obj_heart_guy);
      break;
  }
  if (_heart_guy_inst != noone) {
    _heart_guy_inst.db_init = true;
    return true;
  }

  // NPC
  var _npc_inst;
  switch (facing) {
    case DIR_LEFT:
      _npc_inst = instance_position(bbox_left - 5, y - 6, obj_npc);
      break;
    case DIR_RIGHT:
      _npc_inst = instance_position(bbox_right + 5, y - 6, obj_npc);
      break;
    case DIR_UP:
      _npc_inst = instance_position(x, bbox_top - 5, obj_npc);
      break;
    case DIR_DOWN:
      _npc_inst = instance_position(x, bbox_bottom + 5, obj_npc);
      break;
  }

  if (_npc_inst != noone) {
    _npc_inst.db_init = true;
    return true;
  }

  return false;
}

/// @function link_interact_curtain()
/// @desc Opens the curtain in front of Link.
/// @self Id.Instance
/// @return {Bool} True if the caller has to stop here
function link_interact_curtain() {
  // curtain
  var _inst = noone;
  switch (facing) {
    case DIR_LEFT:
      _inst = instance_place(bbox_left, y, obj_curtain);
      break;
    case DIR_RIGHT:
      _inst = instance_place(bbox_right, y, obj_curtain);
      break;
    case DIR_UP:
      _inst = instance_place(x, bbox_top + 9, obj_curtain);
      break;
    case DIR_DOWN:
      _inst = instance_place(x, bbox_bottom + 2, obj_curtain);
      break;
  }
  if (_inst != noone) {
    if (!_inst.revealed && _inst.floor_level == floor_level && door_location_to_dir(_inst.Location) == facing) {
      curtain_reveal(_inst);
      return true;
    }
  }

  return false;
}

/// @function link_interact_village()
/// @desc Uses the village characters, enemies and machines in front of Link.
/// @self Id.Instance
/// @return {Bool} True if the caller has to stop here
function link_interact_village() {
  if (facing == DIR_LEFT) {
    var _old_lady_inst = instance_position(bbox_left - 9, y - 6, obj_npc_old_lady);
    if (_old_lady_inst != noone) {
      if (_old_lady_inst.state == NPC_STATE_OLD_LADY.SLEEPING && (!global.speedrun || inventory_item_exists(ITEM_CLASS.LETTER))) {
        _old_lady_inst.wake_init = true;
        global.paused = true;
        link_update_state(LINK_STATE.IDLE);
        return true;
      }
    }
  }

  var _inst;
  switch (facing) {
    case DIR_LEFT:
      _inst = instance_place(bbox_left, y, obj_enemy_chicken);
      break;
    case DIR_RIGHT:
      _inst = instance_place(bbox_right, y, obj_enemy_chicken);
      break;
    case DIR_UP:
      _inst = instance_place(x, bbox_top - 5, obj_enemy_chicken);
      break;
    case DIR_DOWN:
      _inst = instance_place(x, bbox_bottom + 2, obj_enemy_chicken);
      break;
  }
  if (_inst != noone) {
    if (_inst.state != ENEMY_STATE.ON_FIRE && _inst.state != ENEMY_STATE.STONE && _inst.state != ENEMY_STATE.FROZEN && !obj_link.in_door && !obj_link.in_door_house) {
      link_update_state(LINK_STATE.PICK_UP, _inst);
      return true;
    }
  }

  // PopMachine
  if (obj_link.facing == DIR_UP) {
    var _pop_machine_inst = instance_position(x, bbox_top + 6, obj_pop_machine);
    if (_pop_machine_inst != noone) {
      if (global.challenges[CHALLENGES.NO_FOOD]) {
        msg_box(text_get("message.out_of_order"),,,,, true);
      } else {
        _pop_machine_inst.db_init = true;
      }
      return true;
    }
    var _claw_machine_inst = instance_position(x, bbox_top + 6, obj_claw_machine);
    if (_claw_machine_inst != noone) {
      _claw_machine_inst.db_init = true;
      return true;
    }
  }

  // Frogs
  if (facing == DIR_UP) {
    _inst = instance_place(x, bbox_top - 5, obj_simon_frogs);
    if (_inst != noone) {
      if (!_inst.play_note) {
        _inst.Index = floor((x - _inst.x) / 18);
        _inst.play_note_init = true;
      }
    }
  }

  return false;
}

/// @function link_check_pickup_item(_item_obj, [_inst])
/// @desc Finds an object Link can lift.
/// @self Id.Instance
/// @param {Asset.GMObject} _item_obj Kind of object to look for
/// @param {Id.Instance} [_inst] Object to check, or noone to look in front of Link
/// @return {Id.Instance} The object, or noone
function link_check_pickup_item(_item_obj, _inst = noone) {
  if (_inst == noone) {
    switch (facing) {
      case DIR_LEFT:
        _inst = instance_place(bbox_left, y, _item_obj);
        break;
      case DIR_RIGHT:
        _inst = instance_place(bbox_right, y, _item_obj);
        break;
      case DIR_UP:
        _inst = instance_place(x, bbox_top + 9, _item_obj);
        break;
      case DIR_DOWN:
        _inst = instance_place(x, bbox_bottom + 2, _item_obj);
        break;
    }
  }
  if (_inst != noone) {
    if (!_inst.shop_item && _inst.floor_level == floor_level) {
      link_update_state(LINK_STATE.PICK_UP, _inst);
    }
  }

  return _inst;
}

/// @function link_throw()
/// @desc Throws whatever Link is carrying.
/// @self Id.Instance
function link_throw() {
  if (item_holding == noone || !instance_exists(item_holding)) {
    item_holding = noone;
    exit;
  }

  switch (item_holding.object_index) {
    case obj_enemy_chicken:
      with (item_holding) {
        enemy_update_state(ENEMY_STATE.JUMPING);
      }

      break;

    case obj_bomb:
      if (in_door) {
        item_holding.check_wall_collide = false; // It'll collide with the door so wait to check, alarm will reset the check
        item_holding.alarm[2] = 20;
      }
    default:
      item_holding.state = PICKUP_OBJ_STATE.THROW;
      break;
  }

  item_holding = noone;
}

/// @function link_check_items()
/// @desc Picks up the items Link or his sword touches.
/// @self Id.Instance
function link_check_items() {
  if (instance_exists(obj_inventory))
    exit;

  var _inventory_full = false;

  obj_collision_list(collided_obj_list, x, y, obj_item, floor_level);

  var _picked_with_sword = false;

  if (ds_list_size(collided_obj_list) == 0 && instance_exists(obj_sword)) {
    with (obj_sword) {
      var _img_index = floor(obj_link.image_index);
      if ((_img_index >= 2 && _img_index <= 9) || obj_link.state == LINK_STATE.STAR || obj_link.state == LINK_STATE.SWORD_SPIN) {
        sword_collision(obj_item, other.collided_obj_list);
      }
    }
    _picked_with_sword = ds_list_size(collided_obj_list) > 0;
  }

  var _playing_get_sound = false; // Only allow 1 get sound per group pickup, otherwise it can get too loud if multiple sounds play at once

  for (var i = 0; i < ds_list_size(collided_obj_list); i++) {
    if (global.db_inst != noone)
      break;

    var _item_inst = collided_obj_list[| i];

    standing_on_map = (_item_inst.class == ITEM_CLASS.MAP);
    standing_on_compass = (_item_inst.class == ITEM_CLASS.COMPASS);

    if ((!_item_inst.spawning || _item_inst.get_allowed) && !_item_inst.shop_item && _item_inst.get_when_link_collides) {
      switch (_item_inst.object_index) {
        default:
          var _amount = global.item_data[_item_inst.class].Type == ITEM_TYPE.INV_CHRG ? _item_inst.Amount : max(_item_inst.Amount, 1);
          var _get_dialogue = _item_inst.get_show_dialogue && item_get_dialogue_class(_item_inst.class) && _item_inst.from != ITEM_FROM.INVENTORY && state != LINK_STATE.STAR && state != LINK_STATE.SWORD_SPIN;

          dash_item_dialogue = true; // item_get() can already open a dialogue box
          var _item_got = item_get(_item_inst.class, _item_inst.Index, _amount);

          if (_item_got) {
            if (_get_dialogue) {
              item_get_dialogue(_item_inst.class, _item_inst.Index, _item_inst.Amount);
            }

            curse_get_item_uncurse_msg(_item_inst.class, _item_inst.Index);
            dash_item_dialogue = (global.db_inst != noone);

            if (_item_inst.get_sound != noone && !_playing_get_sound && !sound_is_playing(SND_ANTIDOTE)) {
              sound_play(_item_inst.get_sound);
              _playing_get_sound = true;
            }
            instance_destroy(_item_inst);
          } else {
            dash_item_dialogue = false;

            if (_picked_with_sword) {
              switch (_item_inst.class) {
                case ITEM_CLASS.MAP:
                  standing_on_map = false;
                  break;
                case ITEM_CLASS.COMPASS:
                  standing_on_compass = false;
                  break;
              }
              break;
            }

            _inventory_full = true;

            if (inventory_full_inst == noone) {
              inventory_full_inst = instance_create_layer(0, 0, "System", obj_inventory_full);
            }

            // Determine if Maxed Out message should show
            switch (_item_inst.class) {
              case ITEM_CLASS.BOMBS:
              case ITEM_CLASS.ARROWS:
                var _item_amount = global.inventory.ItemData[_item_inst.class].Amount[0];
                var _max_amount = inventory_max_amount(_item_inst.class);

                inventory_full_inst.maxed_out = (_item_amount >= _max_amount);

                break;
            }

            inventory_full_inst.item_inst = _item_inst;
          }

          break;

        case obj_item_crystal:
          _item_inst.spawn_animation = false;
          _item_inst.spawn_animation_finish = true;
          if (instance_exists(item_holding)) {
            var _drop_pos = item_drop_pos();
            var _class = item_class_from_obj_index(item_from_obj(item_holding.object_index));
            var _dropped_item_inst = item_drop(_drop_pos[0], _drop_pos[1], _class, item_holding.Index, 1, ITEM_FROM.INVENTORY);
            instance_destroy(item_holding);
            item_holding = noone;
          }
          with (obj_cape) {
            instance_destroy(id);
          }
          music_stop();
          sound_play(MUS_BOSS_DEFEATED);
          link_hold_up_item(_item_inst,, false, false);
          hold_boss_crystal = true;
          var _music_len = sound_get_length(MUS_BOSS_DEFEATED);
          alarm[10] = global.music_vol > 0 && _music_len != -1 ? _music_len * 60 : 180; // Hold delay
          break;
      }
    }
  }

  if (!_inventory_full && instance_exists(inventory_full_inst)) {
    instance_destroy(inventory_full_inst);
    inventory_full_inst = noone;
  }
}

/// @function link_check_special_items()
/// @desc Checks the things Link reacts to by walking into them, such as the castle entrance and curses.
/// @self Id.Instance
function link_check_special_items() {
  // 1st level Entrance Wall
  if (global.level.Index <= DUNGEON_LEVEL.CASTLE) {
    if (allow_castle_entrance_wall_collide) {
      var _entrance_wall_inst = instance_position(x, y + 4, castle_entrance_wall_inst);
      if (_entrance_wall_inst != noone) {
        allow_castle_entrance_wall_collide = false;
        msg_box(text_get("message.wrong_way"));
      }
    } else {
      if (!instance_position(x, y + 4, castle_entrance_wall_inst))
        allow_castle_entrance_wall_collide = true;
    }
  }

  if (global.current_room_index == -1)
    exit;

  // Fairy_Health

  if (template_check(global.current_room_index, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.FAIRY)) {
    var _fairy_inst = collision_circle(x, y, 50, obj_fairy_health, false, true);

    if (_fairy_inst != noone) {
      if (allow_fairy) {
        _fairy_inst.db_init = true;
        allow_fairy = false;
      }
    } else {
      allow_fairy = true;
    }
  }

  // Floor Switches
  var _switch_inst = instance_position(x, y - 2, obj_floor_switch);
  if (_switch_inst != noone && _switch_inst.floor_level == floor_level) {
    _switch_inst.activated = true;
  }

  // Warps
  var _warp_inst = instance_position(x, y - 2, obj_warp);
  if (_warp_inst != noone) {
    if (_warp_inst.floor_level == floor_level && _warp_inst.visible) {
      stop_star();

      with (obj_cape)
        instance_destroy(id);

      warp_room_index_from = global.current_room_index;
      warp_room_index_to = global.level.Rooms[_warp_inst.room_index].Warp_DestRoomIndex;

      mosaic(MOSAIC_TYPE.WARP);

      link_update_state(LINK_STATE.WARPING);

      dungeon_room_activate(warp_room_index_to);

      sound_play(SND_WARP);
    }
  }
}

/// @function link_update_carry_item()
/// @desc Keeps the object Link is carrying above his head.
/// @self Id.Instance
function link_update_carry_item() {
  if (!instance_exists(item_holding) || item_holding == noone || state == LINK_STATE.PICK_UP || state == LINK_STATE.PUT_DOWN || state == LINK_STATE.HOLDING_ITEM)
    exit;

  item_holding.x = x;
  var _new_y = y - 18 + ((state == LINK_STATE.WALKING || state == LINK_STATE.AUTO_MOVE) ? floor(image_index mod 3) : 0); // If moving, make the item go up and down relative to link's head

  item_holding.floor_level = floor_level;

  item_holding.layer = (floor_level == UPPER || on_stairs(item_holding.x, item_holding.y) != DIR_NONE ? global.layer_id_objs_higher_upper : global.layer_id_objs_higher_lower);

  switch (item_holding.id) {
    case obj_enemy_chicken:
      obj_set_y(_new_y);
      break;
    default:
      item_holding.y = _new_y;
      break;
  }
}

/// @function link_pickup_obj_pos(_img_index)
/// @desc Moves the object Link is lifting along with the lifting animation.
/// @self Id.Instance
/// @param {Real} _img_index Frame of the animation
function link_pickup_obj_pos(_img_index) {
  switch (facing) {
    case DIR_LEFT:
      if (_img_index >= 0 && _img_index <= 2) {
        item_holding.x = x - 13;
        item_holding.y = y - 10;
      }
      if (_img_index == 3) {
        item_holding.x = x - 10;
        item_holding.y = y - 13;
      }
      if (_img_index >= 4) {
        item_holding.x = x - 5;
        item_holding.y = y - 16;
      }
      break;
    case DIR_RIGHT:
      if (_img_index >= 0 && _img_index <= 2) {
        item_holding.x = x + 13;
        item_holding.y = y - 10;
      }
      if (_img_index == 3) {
        item_holding.x = x + 10;
        item_holding.y = y - 13;
      }
      if (_img_index >= 4) {
        item_holding.x = x + 5;
        item_holding.y = y - 16;
      }
      break;
    case DIR_UP:
      if (_img_index >= 0 && _img_index <= 2) {
        item_holding.x = x;
        item_holding.y = y - 15;
      }
      if (_img_index == 3) {
        item_holding.x = x;
        item_holding.y = y - 16;
      }
      if (_img_index >= 4) {
        item_holding.x = x;
        item_holding.y = y - 17;
      }
      break;
    case DIR_DOWN:
      if (_img_index >= 0 && _img_index <= 2) {
        item_holding.x = x;
        item_holding.y = y - 2;
      }
      if (_img_index == 3) {
        item_holding.x = x;
        item_holding.y = y - 12;
      }
      if (_img_index >= 4) {
        item_holding.x = x;
        item_holding.y = y - 16;
      }
      break;
  }
}

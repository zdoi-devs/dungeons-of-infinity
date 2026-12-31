// Feather disable GM2064

/// @function dungeon_draw_special_objs(_room_index)
/// @desc Fills a room with its special objects: altars, monuments, pots, treasures, crystals, enemies and
/// so on, based on what the room needs.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @return {Bool} False if something the room needs did not fit
function dungeon_draw_special_objs(_room_index) {
  if (global.level.Index == DUNGEON_LEVEL.AGHANIM2)
    return true;

  // This sets up the altars, monuments, pots, treasures, crystals, etc, based on if the Room needs keys, treasures, crystals, etc

  global.used_objs = ds_list_create(); // Contains obj types and their index so they don't get used twice

  global.altar_data = {};

  global.spawned_pots = false;
  global.spawned_treasure = false;
  global.spawned_crystal = false;
  global.spawned_monument = false;
  global.spawned_monument_special_obj = false;
  global.spawned_kinstone = false;
  global.spawned_altar = false;
  global.spawned_shop = false;
  global.spawned_gem_pond = false;
  global.spawned_jail = false;
  global.spawned_torches = false;
  global.spawned_rolling_spikes = false;
  global.spawned_moving_spike_blocks = false;
  global.spawned_guru_bar = false;
  global.spawned_enemies = false;

  global.switch_add = false;
  global.switch_spawned = false;

  global.spawned_star_inst = noone;
  global.spawned_enemy_count_for_star = 0;

  global.pot_group_amount = 2; // When spawning pots, use this random value to cap the groups to a certain value. This way all groups that have 2+ pots will look symetrical
  global.pot_spawned_group = false; // Only allow 1 large group

  global.enemy_has_special_item = false;

  spawn_switch_blocks(_room_index);

  // If you're in the entrance or adjacent boss Room, don't draw any special objects.
  if (global.level.is_boss_level && _room_index == global.level.room_index_boss_adjacent)
    return true;

  if (global.level.Index == DUNGEON_LEVEL.CASTLE_JAILS) {
    if (chance_roll(CHANCE_SPAWN_JAIL))
      global.spawned_jail = spawn_jail(_room_index, CURRENT_ROOM.unused_zone);
  }

  if (_room_index != global.level.room_index_entrance && CURRENT_ROOM.Section_ID == 0 && CURRENT_ROOM.special_object == SPECIAL_DUNGEON_OBJ.NONE && CURRENT_ROOM.unused_zone == -1 && !CURRENT_ROOM.warp_dest) {
    global.spawned_rolling_spikes = spawn_rolling_spikes(_room_index);
  }

  if (STARTING_ROOM) {
    global.spawned_monument = spawn_monuments(_room_index, false, CURRENT_ROOM.unused_zone);
  }

  switch (CURRENT_ROOM.special_object) {
    case SPECIAL_DUNGEON_OBJ.KEY:
    case SPECIAL_DUNGEON_OBJ.JAIL_KEY:
      var _key_spawned = special_objs_spawn_key(_room_index);

      if (!_key_spawned) {
        if (DEBUG)
          error_spawn(_room_index, "key", false);
        return false;
      }

      break;

    case SPECIAL_DUNGEON_OBJ.CRYSTAL:
    case SPECIAL_DUNGEON_OBJ.WARP:
      var _obj_spawned = special_objs_spawn_warp(_room_index);

      if (!_obj_spawned) {
        if (DEBUG)
          error_spawn(_room_index, "Crystal or Warp", false);
        return false;
      }

      break;

    case SPECIAL_DUNGEON_OBJ.DOOR_SWITCH:
      global.switch_spawned = spawn_switch(_room_index, SWITCH_ACTION.OPEN_DOORS);
      if (global.switch_spawned == SPAWN_SWITCH_RETURN_CODE.ADD_SWITCH_FAIL) {
        if (DEBUG)
          error_spawn(_room_index, "door switch", false);
        return false;
      }
      break;

    case SPECIAL_DUNGEON_OBJ.NONE: // Only spawn these if there's no special items

      // Shop
      if (global.level.Index > DUNGEON_LEVEL.CASTLE &&
        !(global.level.Index == DUNGEON_LEVEL.AGHANIM1 && _room_index == global.level.room_index_boss_adjacent) &&
        CURRENT_ROOM.SizeIndex == ROOM_SIZE._1X1 &&
        CURRENT_ROOM.secret == -1 &&
        global.level.shop_count < global.level.max_shops &&
        !global.spawned_jail &&
        !obstacle_class_check(_room_index, ROOM_OBSTACLE_CLASS.MOVING_FLOORS) &&
        !CURRENT_ROOM.warp_dest &&
        !global.spawned_rolling_spikes &&
        !global.spawned_moving_spike_blocks) {
        var _in_section = (CURRENT_ROOM.Section_ID != 0 ? flip_coin_bool() : false);

        global.spawned_shop = spawn_shop(_room_index, _in_section, CURRENT_ROOM.unused_zone);
        if (!global.spawned_shop)
          global.spawned_shop = spawn_shop(_room_index, !_in_section, CURRENT_ROOM.unused_zone); // Try the other section if not spawned
      }

      break;
  }

  if (CURRENT_ROOM.warp_dest && !CURRENT_ROOM.warp_dest_created) {
    var _spawned_warp_dest = spawn_warp_dest(_room_index);
    if (!_spawned_warp_dest) {
      if (DEBUG)
        error_spawn(_room_index, "warp dest", false);
      return false;
    }
  }

  global.spawned_kinstone = spawn_kinstone(_room_index, CURRENT_ROOM.unused_zone);

  // Bonus treasures
  global.spawned_monument_special_obj = false;

  if (global.level.Index == DUNGEON_LEVEL.CASTLE && global.level.bonus_treasure_count == 0)
    CURRENT_ROOM.bonus_treasure = true; // Always have at least 1 treasure in castle level

  special_objs_spawn_bonus_treasure(_room_index);

  if (!global.spawned_monument && !obstacle_class_check(_room_index, ROOM_OBSTACLE_CLASS.MOVING_FLOORS)) {
    if (chance_roll(CHANCE_DECOR_MONUMENTS) || CURRENT_ROOM.GridW == 2 || CURRENT_ROOM.GridH == 2) {
      global.spawned_monument = spawn_monuments(_room_index, false, CURRENT_ROOM.unused_zone);
    }
  }

  global.spawned_guru_bar = spawn_guru_bars(_room_index);

  if (!global.spawned_torches && !obstacle_class_check(_room_index, ROOM_OBSTACLE_CLASS.MOVING_FLOORS)) {
    if (chance_roll(CHANCE_SPAWN_TORCHES))
      spawn_torches(_room_index);
  }

  if (!global.spawned_pots && _room_index != global.level.room_index_entrance && !obstacle_class_check(_room_index, ROOM_OBSTACLE_CLASS.MOVING_FLOORS)) {
    if (chance_roll(CHANCE_SPAWN_POTS))
      global.spawned_pots = spawn_pots(_room_index, false, -1);
  }

  if (CURRENT_ROOM.special_object == SPECIAL_DUNGEON_OBJ.ENEMY_TRAP)
    global.spawned_enemies = spawn_enemies(_room_index);

  if (!global.spawned_enemies && _room_index != global.level.room_index_entrance && !global.spawned_shop) {
    if (global.level.no_enemy_room_count >= global.level.max_no_enemy_rooms) {
      global.spawned_enemies = spawn_enemies(_room_index);
    } else {
      if ((CURRENT_ROOM.template_class == ROOM_TEMPLATE_CLASS.OBSTACLES && CURRENT_ROOM.obstacle == ROOM_OBSTACLE.BLOCKS) || CURRENT_ROOM.SizeIndex > ROOM_SIZE._1X1) {
        if (chance_roll(0.9))
          global.spawned_enemies = spawn_enemies(_room_index); // Higher prob if these conditions are met
      }

      if (!global.spawned_enemies)
        global.level.no_enemy_room_count++;
    }
  }

  if (!CURRENT_ROOM.warp_dest && !global.spawned_rolling_spikes && !global.spawned_shop) {
    global.spawned_moving_spike_blocks = spawn_moving_spike_blocks(_room_index);
  }

  if (global.spawned_altar)
    global.level.altar_count++;
  if (global.spawned_shop)
    global.level.shop_count++;

  // Star

  // Certain conditions demands we destroy these enemies
  var _destroy_rolling_spikes = false;
  var _destroy_guru_bars = false;
  var _destroy_moving_spike_blocks = false;

  if (global.level.stars && CURRENT_ROOM.star_enemy_count >= MIN_ENEMIES_FOR_STAR) {
    if (CURRENT_ROOM.Section_ID == 0 && CURRENT_ROOM.template_class != ROOM_TEMPLATE_CLASS.STAIRS && CURRENT_ROOM.SizeIndex > ROOM_SIZE._1X1 && !global.spawned_shop && !obstacle_class_check(_room_index, ROOM_OBSTACLE_CLASS.MOVING_FLOORS)) {
      spawn_obj(_room_index, SPECIAL_OBJ.STAR, false, -1, -1);
      global.level.stars = false;

      _destroy_rolling_spikes = true; // These enemies either are awkward to destroy or don't destroy with star. So just don't put them in star rooms
      _destroy_guru_bars = true;
    }
  }

  spawn_spikes(_room_index);

  // Destroy any rolling spikes, moving spikes, or guru bars in single rooms with only 1 door when no other enemies have been generated
  if (!global.spawned_enemies) {
    if (CURRENT_ROOM.SizeIndex == ROOM_SIZE._1X1 && CURRENT_ROOM.door_count == 1) {
      _destroy_rolling_spikes = true;
      _destroy_guru_bars = true;
      _destroy_moving_spike_blocks = true;
    }
  }

  if (_destroy_rolling_spikes) {
    with (obj_enemy_rolling_spike) {
      if (room_index == _room_index) {
        used_space_del_inst_space(_room_index, id);
        instance_destroy(id);
      }
    }
  }
  if (_destroy_guru_bars) {
    with (obj_enemy_guru_bar) {
      if (room_index == _room_index) {
        used_space_del_inst_space(_room_index, id);
        instance_destroy(id);
      }
    }
  }
  if (_destroy_moving_spike_blocks) {
    with (obj_enemy_moving_spike_block) {
      if (room_index == _room_index) {
        used_space_del_inst_space(_room_index, id);
        instance_destroy(id);
      }
    }
  }

  // Check if cannon is the only enemy in room, if so delete it
  var _enemy_count = 0;
  var _cannon_inst = noone;
  with (obj_enemy) {
    if (room_index == _room_index) {
      _enemy_count++;
      if (object_index == obj_enemy_cannon)
        _cannon_inst = id;
    }
  }
  if (_enemy_count == 1 && _cannon_inst != noone) {
    instance_destroy(_cannon_inst);
  }

  ds_list_destroy(global.used_objs);

  delete global.altar_data;

  return true;
}

/// @function special_objs_spawn_key(_room_index)
/// @desc Spawns the key of a room, using a random method that fits.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @return {Bool} True when the key was spawned
function special_objs_spawn_key(_room_index) {
  var _spawn_method_list_key = ds_list_create();

  ds_list_add(_spawn_method_list_key, SPAWN_METHOD_KEY.POT, SPAWN_METHOD_KEY.TREASURE, SPAWN_METHOD_KEY.MONUMENT, SPAWN_METHOD_KEY.ALTAR);

  if (global.level.Index > DUNGEON_LEVEL.CASTLE) { // Only add switches and enemy keys past castle level

    if (CURRENT_ROOM.Section_ID == 0 && !(CURRENT_ROOM.SizeIndex == ROOM_SIZE._1X1 && CURRENT_ROOM.lower_doors)) { // No enemy keys in cramped room, since there may be an issue with generating enough enemies
      // only use a switch or enemy to reveal treasure if section id = 0
      // SPAWN_METHOD_KEY.TREASURE_SWITCH is not offered for keys: it sometimes creates soft locks

      if (DEBUG) {
        if (!global.test_game)
          ds_list_add(_spawn_method_list_key, SPAWN_METHOD_KEY.ENEMY);
      } else {
        ds_list_add(_spawn_method_list_key, SPAWN_METHOD_KEY.ENEMY);
      }
    }
  }

  ds_list_shuffle(_spawn_method_list_key);

  var _key_spawned = false;
  while (!_key_spawned && ds_list_size(_spawn_method_list_key) > 0) {
    var _key_spawn_method = _spawn_method_list_key[| 0];

    switch (_key_spawn_method) {
      case SPAWN_METHOD_KEY.POT:
        global.spawned_pots = spawn_pots(_room_index, CURRENT_ROOM.special_object_in_section, ITEM_CLASS.KEY);
        _key_spawned = global.spawned_pots;
        break;

      case SPAWN_METHOD_KEY.TREASURE:
        global.spawned_treasure = spawn_obj(_room_index, SPECIAL_OBJ.TREASURE, CURRENT_ROOM.special_object_in_section, CURRENT_ROOM.unused_zone, ITEM_CLASS.KEY);
        _key_spawned = global.spawned_treasure;
        break;

      case SPAWN_METHOD_KEY.TREASURE_SWITCH:
        global.switch_spawned = spawn_switch(_room_index, SWITCH_ACTION.REVEAL_HIDDEN_OBJ, SWITCH_HIDDEN_OBJ_TYPE.TREASURE, CURRENT_ROOM.special_object_in_section, ITEM_CLASS.KEY);
        _key_spawned = (global.switch_spawned == SPAWN_SWITCH_RETURN_CODE.SUCCESS);
        break;

      case SPAWN_METHOD_KEY.ENEMY:
        global.spawned_enemies = spawn_enemies(_room_index, ITEM_CLASS.KEY);
        _key_spawned = (global.spawned_enemies && global.enemy_has_special_item);

        break;

      case SPAWN_METHOD_KEY.MONUMENT:
        global.spawned_monument = spawn_monuments(_room_index, CURRENT_ROOM.special_object_in_section, CURRENT_ROOM.unused_zone, ITEM_CLASS.KEY);
        _key_spawned = global.spawned_monument && global.spawned_monument_special_obj;
        break;

      case SPAWN_METHOD_KEY.ALTAR:
        global.spawned_altar = spawn_altar(_room_index, CURRENT_ROOM.special_object_in_section, CURRENT_ROOM.unused_zone, ITEM_CLASS.KEY);
        _key_spawned = global.spawned_altar;
        break;
    }

    ds_list_delete(_spawn_method_list_key, 0);
  }

  ds_list_destroy(_spawn_method_list_key);

  return _key_spawned;
}

/// @function special_objs_spawn_warp(_room_index)
/// @desc Spawns the crystal or warp of a room, using a random method that fits.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @return {Bool} True when it was spawned
function special_objs_spawn_warp(_room_index) {
  var _spawn_method_list_obj = ds_list_create();

  ds_list_add(_spawn_method_list_obj, SPAWN_METHOD_OBJ.NORMAL, SPAWN_METHOD_OBJ.NORMAL, SPAWN_METHOD_TREASURE.MONUMENT);

  // Add monument for spawn method

  ds_list_shuffle(_spawn_method_list_obj);

  var _obj_spawned = false;
  while (!_obj_spawned && ds_list_size(_spawn_method_list_obj) > 0) {
    var _obj_spawn_method = _spawn_method_list_obj[| 0];

    switch (_obj_spawn_method) {
      case SPAWN_METHOD_OBJ.NORMAL:
        switch (CURRENT_ROOM.special_object) {
          case SPECIAL_DUNGEON_OBJ.CRYSTAL:
            global.spawned_crystal = spawn_obj(_room_index, SPECIAL_OBJ.CRYSTAL, CURRENT_ROOM.special_object_in_section, -1, -1);
            _obj_spawned = global.spawned_crystal;
            break;

          case SPECIAL_DUNGEON_OBJ.WARP:
            global.spawned_warp = spawn_warp(_room_index);
            _obj_spawned = global.spawned_warp;
            break;
        }

        break;

      case SPAWN_METHOD_OBJ.SWITCH:
        var _obj_type;
        switch (CURRENT_ROOM.special_object) {
          case SPECIAL_DUNGEON_OBJ.CRYSTAL:
            _obj_type = SWITCH_HIDDEN_OBJ_TYPE.CRYSTAL;
            break;

          case SPECIAL_DUNGEON_OBJ.WARP:
            _obj_type = SWITCH_HIDDEN_OBJ_TYPE.WARP;
            break;
        }

        global.switch_spawned = spawn_switch(_room_index, SWITCH_ACTION.REVEAL_HIDDEN_OBJ, _obj_type, CURRENT_ROOM.special_object_in_section, -1);
        _obj_spawned = global.switch_spawned;
        break;

      case SPAWN_METHOD_TREASURE.MONUMENT:
        var _item_class = (CURRENT_ROOM.special_object == SPECIAL_DUNGEON_OBJ.CRYSTAL ? ITEM_CLASS.CRYSTAL : ITEM_CLASS.WISH_STONE); // Using these item classes for crystal and warp
        global.spawned_monument = spawn_monuments(_room_index, CURRENT_ROOM.special_object_in_section, CURRENT_ROOM.unused_zone, _item_class);
        _obj_spawned = global.spawned_monument && global.spawned_monument_special_obj;
        break;
    }

    ds_list_delete(_spawn_method_list_obj, 0);
  }

  ds_list_destroy(_spawn_method_list_obj);

  return _obj_spawned;
}

/// @function special_objs_spawn_bonus_treasure(_room_index)
/// @desc Spawns a bonus treasure in a room that has space for one.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function special_objs_spawn_bonus_treasure(_room_index) {
  if ((!global.spawned_treasure || ((CURRENT_ROOM.special_object == SPECIAL_DUNGEON_OBJ.KEY || CURRENT_ROOM.special_object == SPECIAL_DUNGEON_OBJ.JAIL_KEY) && CURRENT_ROOM.Section_ID != 0)) && !STARTING_ROOM && CURRENT_ROOM.bonus_treasure && global.level.bonus_treasure_count < global.level.max_bonus_treasures && !global.spawned_shop && !obstacle_class_check(_room_index, ROOM_OBSTACLE_CLASS.MOVING_FLOORS)) {
    global.spawned_treasure = false;

    // Pick a random section to spawn treasure, otherwise, pick oposite section from special item's section
    var _in_section = false;
    if (CURRENT_ROOM.Section_ID != 0)
      _in_section = (CURRENT_ROOM.special_object == SPECIAL_DUNGEON_OBJ.NONE ? flip_coin_bool() : !CURRENT_ROOM.special_object_in_section);

    var _spawn_method_count_treasure_list = ds_list_create();

    ds_list_add(_spawn_method_count_treasure_list, SPAWN_METHOD_TREASURE.NORMAL, SPAWN_METHOD_TREASURE.NORMAL);

    if (CURRENT_ROOM.Section_ID == 0) { // only add a switch if room section id = 0

      ds_list_add(_spawn_method_count_treasure_list, SPAWN_METHOD_TREASURE.SWITCH);

      if (global.spawned_blocks) {
        repeat (15) {
          ds_list_add(_spawn_method_count_treasure_list, SPAWN_METHOD_TREASURE.SWITCH);
        }
      }
    }

    if (!(CURRENT_ROOM.special_object == SPECIAL_DUNGEON_OBJ.ENEMY_TRAP && CURRENT_ROOM.SizeIndex == ROOM_SIZE._1X1 && CURRENT_ROOM.lower_doors)) {
      ds_list_add(_spawn_method_count_treasure_list, SPAWN_METHOD_TREASURE.ALTAR, SPAWN_METHOD_TREASURE.ALTAR, SPAWN_METHOD_TREASURE.MONUMENT, SPAWN_METHOD_TREASURE.MONUMENT);
    }

    ds_list_shuffle(_spawn_method_count_treasure_list);

    while (!global.spawned_treasure && ds_list_size(_spawn_method_count_treasure_list) > 0) {
      var _treasure_spawn_method = _spawn_method_count_treasure_list[| 0];

      switch (_treasure_spawn_method) {
        case SPAWN_METHOD_TREASURE.NORMAL:
          if (chance_roll(CHANCE_HEART_GUY) && global.level.Index >= DUNGEON_LEVEL.CATACOMBS) {
            global.spawned_treasure = spawn_obj(_room_index, SPECIAL_OBJ.HEART_GUY, _in_section, CURRENT_ROOM.unused_zone, -1);
          }

          if (!global.spawned_treasure && chance_roll(CHANCE_DEAD_GUY) && global.level.Index >= DUNGEON_LEVEL.CATACOMBS && global.level.Index != DUNGEON_LEVEL.VILLAGE) {
            global.spawned_treasure = spawn_obj(_room_index, SPECIAL_OBJ.DEAD_GUY, _in_section, CURRENT_ROOM.unused_zone, -1);
          }
          if (!global.spawned_treasure) {
            global.spawned_treasure = spawn_obj(_room_index, SPECIAL_OBJ.TREASURE, _in_section, CURRENT_ROOM.unused_zone, RANDOM_ITEM);
          }
          break;

        case SPAWN_METHOD_TREASURE.SWITCH:
          if (global.switch_spawned != SPAWN_SWITCH_RETURN_CODE.SUCCESS) {
            global.switch_spawned = spawn_switch(_room_index, SWITCH_ACTION.REVEAL_HIDDEN_OBJ, SWITCH_HIDDEN_OBJ_TYPE.TREASURE, false, RANDOM_ITEM);
            global.spawned_treasure = (global.switch_spawned == SPAWN_SWITCH_RETURN_CODE.SUCCESS);
          }
          break;

        case SPAWN_METHOD_TREASURE.MONUMENT:
          if (!global.spawned_monument) {
            global.spawned_monument = spawn_monuments(_room_index, _in_section, CURRENT_ROOM.unused_zone, RANDOM_ITEM);
            global.spawned_treasure = global.spawned_monument && global.spawned_monument_special_obj;
          }
          break;

        case SPAWN_METHOD_TREASURE.ALTAR:
          if (!global.spawned_altar) {
            global.spawned_altar = spawn_altar(_room_index, _in_section, CURRENT_ROOM.unused_zone, RANDOM_ITEM);
            global.spawned_treasure = global.spawned_altar;
          }
          break;
      }

      ds_list_delete(_spawn_method_count_treasure_list, 0);
    }

    if (global.spawned_treasure)
      global.level.bonus_treasure_count++;

    ds_list_destroy(_spawn_method_count_treasure_list);
  }
}

/// @function spawn_switch(_room_index, _switch_action, [_hidden_obj_type], [_hidden_obj_in_section], [_treasure_item])
/// @desc Adds an action to a room's switch, creating the switch and the object it reveals.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Enum.SWITCH_ACTION} _switch_action What the switch does
/// @param {Enum.SWITCH_HIDDEN_OBJ_TYPE} [_hidden_obj_type] Object to reveal
/// @param {Bool} [_hidden_obj_in_section] True to place that object inside the section
/// @param {Real} [_treasure_item] Contents if a treasure is revealed, or -1
/// @return {Enum.SPAWN_SWITCH_RETURN_CODE} The result
function spawn_switch(_room_index, _switch_action, _hidden_obj_type = SWITCH_HIDDEN_OBJ_TYPE.NONE, _hidden_obj_in_section = false, _treasure_item = -1) {
  if (CURRENT_ROOM.Section_ID != 0) {
    // Don't use switches if room section id != -1, complicates things
    return SPAWN_SWITCH_RETURN_CODE.ADD_SWITCH_FAIL;
  }

  global.switch_add = true;
  CURRENT_ROOM.switch_inst.action = _switch_action;

  if (CURRENT_ROOM.switch_inst.action == SWITCH_ACTION.REVEAL_HIDDEN_OBJ) {
    CURRENT_ROOM.switch_inst.hidden_obj_type = _hidden_obj_type;

    switch (CURRENT_ROOM.switch_inst.hidden_obj_type) {
      case SWITCH_HIDDEN_OBJ_TYPE.TREASURE:
        CURRENT_ROOM.switch_inst.treasure_item_class = _treasure_item;

        global.spawned_treasure = spawn_obj(_room_index, SPECIAL_OBJ.TREASURE, _hidden_obj_in_section, CURRENT_ROOM.unused_zone, CURRENT_ROOM.switch_inst.treasure_item_class);

        if (!global.spawned_treasure) {
          global.switch_add = false;
          return SPAWN_SWITCH_RETURN_CODE.SPAWN_HIDDEN_OBJ_FAIL;
        }

        break;

      case SWITCH_HIDDEN_OBJ_TYPE.CRYSTAL:
        global.spawned_crystal = spawn_obj(_room_index, SPECIAL_OBJ.CRYSTAL, _hidden_obj_in_section, CURRENT_ROOM.unused_zone, -1);

        if (!global.spawned_crystal) {
          global.switch_add = false;
          return SPAWN_SWITCH_RETURN_CODE.SPAWN_HIDDEN_OBJ_FAIL;
        }

        break;

      case SWITCH_HIDDEN_OBJ_TYPE.WARP:
        global.spawned_warp = spawn_warp(_room_index);

        if (!global.spawned_warp) {
          global.switch_add = false;
          return SPAWN_SWITCH_RETURN_CODE.SPAWN_HIDDEN_OBJ_FAIL;
        }

        break;
    }
  }

  // Add all the possible switch types in a list, shuffle list, then pick one by one until switch was added
  var _switch_type_list = ds_list_create();

  ds_list_add(_switch_type_list, SWITCH_TYPE.TORCHES,
    SWITCH_TYPE.FLOOR_SWITCH, SWITCH_TYPE.FLOOR_SWITCH, SWITCH_TYPE.FLOOR_SWITCH);

  if ((CURRENT_ROOM.switch_inst.action == SWITCH_ACTION.REVEAL_HIDDEN_OBJ && CURRENT_ROOM.switch_inst.hidden_obj_type == SWITCH_HIDDEN_OBJ_TYPE.TREASURE && _treasure_item == RANDOM_ITEM)) {
    if (global.spawned_blocks) {
      repeat (50) {
        ds_list_add(_switch_type_list, SWITCH_TYPE.BLOCK);
      }
    }
  }

  ds_list_shuffle(_switch_type_list);

  for (var _switch_type_index = 0; _switch_type_index < ds_list_size(_switch_type_list); _switch_type_index++) {
    CURRENT_ROOM.switch_inst.Type = _switch_type_list[| _switch_type_index];

    switch (CURRENT_ROOM.switch_inst.Type) {
      case SWITCH_TYPE.FLOOR_SWITCH:
        global.spawned_pots = spawn_pots(_room_index, _hidden_obj_in_section, -2); // Using -2 for item class since in spawn_pots, if there's no item class, it'll randomly choose a section. So -2 says to not choose a section, but use the room's section id

        if (global.spawned_pots && CURRENT_ROOM.switch_inst.inst != noone) {
          if (CURRENT_ROOM.switch_inst.action == SWITCH_ACTION.REVEAL_HIDDEN_OBJ)
            CURRENT_ROOM.switch_inst.inst.hidden_obj_inst = CURRENT_ROOM.switch_inst.hidden_obj_inst;
          global.switch_add = false;
        }

        break;

      // Not used monument floor switches for now:
      // Glitch where if floor switch was i monument pots, and if switch didn't spawn,
      // It would pop out the wrong used space entry causing the monument not to have any used space, and pots could generate over them

      case SWITCH_TYPE.TORCHES:
        if (!global.spawned_torches) {
          global.spawned_torches = spawn_torches(_room_index);
          if (global.spawned_torches)
            global.switch_add = false;
        }

        break;

      case SWITCH_TYPE.BLOCK:
        // Room.switch_inst.Inst is already set when drawing blocks in draw walls script
        if (CURRENT_ROOM.switch_inst.action == SWITCH_ACTION.REVEAL_HIDDEN_OBJ) {
          CURRENT_ROOM.switch_inst.inst.hidden_obj_inst = CURRENT_ROOM.switch_inst.hidden_obj_inst;
        }
        CURRENT_ROOM.switch_inst.inst.moved = false;
        CURRENT_ROOM.switch_inst.inst.action = CURRENT_ROOM.switch_inst.action;
        CURRENT_ROOM.switch_inst.inst.image_index = 1;

        global.switch_add = false;

        break;
    }

    // If the switchtype was generated, then global.switch_add would have been switched to false in their respective spawn functions, so break
    if (!global.switch_add)
      break;

    ds_list_find_delete_all(_switch_type_list, CURRENT_ROOM.switch_inst.Type);
    _switch_type_index = 0;
  }

  // If switch didn't spawn, and if HiddenObj is treasure, then destroy it
  if (global.switch_add) {
    if (CURRENT_ROOM.switch_inst.action == SWITCH_ACTION.REVEAL_HIDDEN_OBJ) {
      var _destroy_obj = true;
      var _delete_used_space = true;

      switch (CURRENT_ROOM.switch_inst.hidden_obj_type) {
        default:
          _destroy_obj = false;
          _delete_used_space = false;
          break;
        case SWITCH_HIDDEN_OBJ_TYPE.TREASURE:
          global.spawned_treasure = false;
          break;
        case SWITCH_HIDDEN_OBJ_TYPE.CRYSTAL:
          global.spawned_crystal = false;
          break;
        case SWITCH_HIDDEN_OBJ_TYPE.WARP:
          global.spawned_warp = false;
          break;
      }

      if (_destroy_obj)
        instance_destroy(CURRENT_ROOM.switch_inst.hidden_obj_inst);
      if (_delete_used_space) // Also destroy used space entry the obj added
        array_pop(CURRENT_ROOM.used_space);
    }

    instance_destroy(CURRENT_ROOM.switch_inst.inst);
  }

  ds_list_destroy(_switch_type_list);

  if (!global.switch_add) {
    return SPAWN_SWITCH_RETURN_CODE.SUCCESS;
  } else {
    global.switch_add = false;
    return SPAWN_SWITCH_RETURN_CODE.ADD_SWITCH_FAIL;
  }
}

/// @function spawn_warp(_room_index)
/// @desc Places the warp of a room if it needs one.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @return {Bool} True if it was placed
function spawn_warp(_room_index) {
  if (CURRENT_ROOM.Warp_DestRoomIndex == -1)
    return false;

  var _spawned_warp = spawn_obj(_room_index, SPECIAL_OBJ.WARP, CURRENT_ROOM.special_object_in_section, -1, -1);

  return _spawned_warp;
}

/// @function spawn_warp_dest(_room_index)
/// @desc Places the spot where a warp arrives.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @return {Bool} True if it was placed
function spawn_warp_dest(_room_index) {
  var _spawned_warp_dest = spawn_obj(_room_index, SPECIAL_OBJ.WARP_DEST, false, -1, -1);

  CURRENT_ROOM.warp_dest_created = _spawned_warp_dest;

  return _spawned_warp_dest;
}

/// @function spawn_spikes(_room_index)
/// @desc Places spikes in a room.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @return {Bool} True if any were placed
function spawn_spikes(_room_index) {
  var _obstacle_spikes = false;

  if (CURRENT_ROOM.template_class == ROOM_TEMPLATE_CLASS.OBSTACLES) {
    if (!obstacle_class_check(_room_index, ROOM_OBSTACLE_CLASS.SPIKES))
      return false;
    _obstacle_spikes = true;
  } else {
    if (!variable_struct_exists(CURRENT_ROOM.Template, "Spikes"))
      return false;

    // Skip these levels
    switch (global.level.Index) {
      case DUNGEON_LEVEL.CASTLE:
      case DUNGEON_LEVEL.CASTLE_BASEMENT:
      case DUNGEON_LEVEL.CASTLE_JAILS:
      case DUNGEON_LEVEL.SEWERS:
      case DUNGEON_LEVEL.WATER_TEMPLE:
        return false;
    }

    if (!chance_roll(CHANCE_SPAWN_SPIKES))
      return false;

    if (CURRENT_ROOM.Section_ID != 0 || CURRENT_ROOM.secret != -1 || template_check(_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.BOSS) || global.spawned_water || global.spawned_moving_floors)
      return false;

    if (CURRENT_ROOM.special_object == SPECIAL_DUNGEON_OBJ.KEY || CURRENT_ROOM.special_object == SPECIAL_DUNGEON_OBJ.DOOR_SWITCH)
      return false;

    if (CURRENT_ROOM.switch_inst.action == SWITCH_ACTION.REVEAL_HIDDEN_OBJ)
      return false;
  }

  var _spikes_in_template = array_length(CURRENT_ROOM.Template.Spikes);
  var _tmid;
  if (_spikes_in_template == 0)
    return false;

  for (var _spike_index = 0; _spike_index < _spikes_in_template; _spike_index++) {
    var _spike = CURRENT_ROOM.Template.Spikes[_spike_index];
    var _spike_x = CURRENT_ROOM.x + _spike.x;
    var _spike_y = CURRENT_ROOM.y + _spike.y;
    var _spike_x2 = _spike_x + _spike.width - 1;
    var _spike_y2 = _spike_y + _spike.height - 1;
    var _spike_tile_w = _spike.width / 8;
    var _spike_tile_h = _spike.height / 8;
    _tmid = get_floor_level_tmid("Tiles_Floor", _spike_x, _spike_y);
    var _spike_is_in_section = in_section_area(_room_index, _spike_x, _spike_y, CURRENT_ROOM.Section_ID, true);

    if (!_obstacle_spikes) {
      if (!chance_roll(CHANCE_SPIKE_SECTION))
        continue;

      // Check if on top of path carpets
      if (global.spawned_carpets) {
        _tmid = get_floor_level_tmid("Tiles_Floor", _spike_x, _spike_y);
        if (corners_on_carpet(_tmid, _spike_x, _spike_y, _spike_x2, _spike_y2) > 0)
          continue;
      }

      // Check for doors
      // Top
      if (collision_rectangle(_spike_x, _spike_y - 24, _spike_x2, _spike_y, obj_door, false, true) != noone)
        continue;
      // Bottom
      if (collision_rectangle(_spike_x, _spike_y2 + 1, _spike_x2, _spike_y2 + 24, obj_door, false, true) != noone)
        continue;
      // Left
      if (collision_rectangle(_spike_x - 24, _spike_y, _spike_x, _spike_y2, obj_door, false, true) != noone)
        continue;
      // Right
      if (collision_rectangle(_spike_x2 + 1, _spike_y, _spike_x2 + 24, _spike_y2, obj_door, false, true) != noone)
        continue;
    }

    if (used_space_conflict(_room_index, _spike_x, _spike_y, _spike_x2, _spike_y2, USED_SPACE_TYPE.IGNORE_ENEMY, _spike_is_in_section))
      continue;

    clear_tile_block(get_floor_level_tmid("Tiles_Water", _spike_x, _spike_y), _spike_x, _spike_y, _spike_tile_w, _spike_tile_h, 0); // Clear any decor that could be covering spikes

    for (var _tile_y = 0; _tile_y < _spike_tile_h; _tile_y++) {
      for (var _tile_x = 0; _tile_x < _spike_tile_w; _tile_x++) {
        var _pos_x = _spike_x + (_tile_x * 8);
        var _pos_y = _spike_y + (_tile_y * 8);

        var _id = global.spike_tile_id[((_pos_x / 8) mod 2) ^^ ((_pos_y / 8) mod 2)];

        tilemap_set_at_pixel(_tmid, _id, _pos_x, _pos_y);
      }
    }
  }

  return true;
}

/// @function spawn_monuments(_room_index, _in_section, _unused_zone, [_item_class], [_force_pots])
/// @desc Places monuments or pots in a room, one of which can hide an item.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Bool} _in_section True to stay inside the room's active section
/// @param {Real} _unused_zone Index of the zone the object must be placed in, or -1 for anywhere
/// @param {Enum.ITEM_CLASS} [_item_class] Class of the item
/// @param {Bool} [_force_pots] True to only place pots
/// @return {Bool} True if any were placed
function spawn_monuments(_room_index, _in_section, _unused_zone, _item_class = -1, _force_pots = false) {
  if (CURRENT_ROOM.special_object == SPECIAL_DUNGEON_OBJ.ENEMY_TRAP && CURRENT_ROOM.SizeIndex == ROOM_SIZE._1X1 && CURRENT_ROOM.lower_doors)
    return false; // Allow more space for trap enemies

  var _monuments_array = CURRENT_ROOM.Template[$ "Sections"][CURRENT_ROOM.Section_ID][$ "Monuments"];
  var _monuments = array_length(_monuments_array);

  if (_monuments == 0)
    return false;

  var _monuments_list = ds_list_create_sequence_shuffled(0, _monuments - 1);

  var _arrow_target_needed = (global.switch_add && CURRENT_ROOM.switch_inst.Type == SWITCH_TYPE.ARROW_TARGET);
  var _spawn_arrow_target = false;
  var _arrow_target_spawned = false;

  var _main_obj_added = false;
  var _bonus_pots = ((STARTING_ROOM ? false : chance_roll(CHANCE_DECOR_MONUMENTS_BONUS_POTS)) || _force_pots); // No pots in first entrance Room

  var _total_monuments = STARTING_ROOM ? min(_monuments, 4) : irandom_range(min(CURRENT_ROOM.GridW * CURRENT_ROOM.GridH, _monuments), _monuments);
  var _monuments_spawned = 0;

  // Keep track of centre positions of spawned monuments so we can check to make sure were not spawning them too close to others
  var _spawned_monument_positions_x = array_create(0);
  var _spawned_monument_positions_y = array_create(0);

  var _obj_allowed, _pot1_x, _pot2_x;
  for (var _monument_index = 0; _monument_index < _monuments; _monument_index++) {
    var _monument = _monuments_array[_monuments_list[| _monument_index]];

    var _monument_x = CURRENT_ROOM.x + _monument.x;
    var _monument_y = CURRENT_ROOM.y + _monument.y;
    var _monument_x2 = _monument_x + 31;
    var _monument_y2 = _monument_y + 31;

    var _floor_level = get_floor_level_id(_monument_x, _monument_y);
    var _floor_level_str = get_floor_level_string(_floor_level);

    var _tmid_floor = get_floor_level_tmid("Tiles_Floor", _monument_x, _monument_y);
    var _upper_stairs = (CURRENT_ROOM.template_class == ROOM_TEMPLATE_CLASS.STAIRS && _floor_level == UPPER);
    var _tmid_walls = (_upper_stairs ? global.tmid_stair_monuments : get_floor_level_tmid("Tiles_Walls", _monument_x, _monument_y));
    var _tmid_decor = (_upper_stairs ? global.tmid_stair_monuments_decor : get_floor_level_tmid("Tiles_Decor", _monument_x, _monument_y));

    var _monument_ok = true;

    // Check conditions

    // Check if on top of path carpets
    if (global.spawned_carpet_style == CARPET_STYLE.PATH) {
      if (corners_on_carpet(_tmid_floor, _monument_x, _monument_y, _monument_x2, _monument_y2) > 1) {
        _monument_ok = false;
        continue;
      }
    }

    // Check for doors
    // Top
    if (collision_rectangle(_monument_x, _monument_y - 24, _monument_x2, _monument_y, obj_door, false, true) != noone) {
      _monument_ok = false;
      continue;
    }
    // Bottom
    if (collision_rectangle(_monument_x, _monument_y2 + 1, _monument_x2, _monument_y2 + 24, obj_door, false, true) != noone) {
      _monument_ok = false;
      continue;
    }
    // Left
    if (collision_rectangle(_monument_x - 24, _monument_y, _monument_x, _monument_y2, obj_door, false, true) != noone) {
      _monument_ok = false;
      continue;
    }
    // Right
    if (collision_rectangle(_monument_x2 + 1, _monument_y, _monument_x2 + 24, _monument_y2, obj_door, false, true) != noone) {
      _monument_ok = false;
      continue;
    }

    var _monument_in_section = in_section_area(_room_index, _monument_x, _monument_y, CURRENT_ROOM.Section_ID, true);

    // Check if monument is arrow target. If so, make sure there's no walls underneath, or treasures underneath if a treasure switch
    _spawn_arrow_target = false;
    if (_arrow_target_needed) {
      if (collision_rectangle(_monument_x, _monument_y2 + 1, _monument_x2, _monument_y2 + 64, obj_wall, false, true) == noone &&
        collision_rectangle(_monument_x, _monument_y2 + 1, _monument_x2, CURRENT_ROOM.y + CURRENT_ROOM.height - 24, CURRENT_ROOM.switch_inst.hidden_obj_inst, false, true) == noone) {
        _spawn_arrow_target = true;
      }
    }

    // Check if object are allowed under monument.
    // If there's a wall below, or there's a door to the left or right of the obj area, then obj not allowed

    if (_spawn_arrow_target) {
      _obj_allowed = false;
    } else {
      // Bottom
      _obj_allowed = true;
      if (collision_rectangle(_monument_x, _monument_y2 + 1, _monument_x2, _monument_y2 + 32, obj_wall, false, true)) {
        _obj_allowed = false;
      }
      // Door Left of obj area
      if (collision_rectangle(_monument_x - 24, _monument_y2 + 1, _monument_x - 1, _monument_y2 + 24, obj_door, false, true)) {
        _obj_allowed = false;
      }
      // Door Right of obj area
      if (collision_rectangle(_monument_x2 + 1, _monument_y2 + 1, _monument_x2 + 24, _monument_y2 + 24, obj_door, false, true)) {
        _obj_allowed = false;
      }
    }

    for (var i = 0; i < _monuments_spawned; i++) {
      if (point_distance(_monument_x + 16, _monument_y + 16, _spawned_monument_positions_x[i] + 16, _spawned_monument_positions_y[i] + 16) < 128) {
        _monument_ok = false;
        break;
      }
    }

    if (!_monument_ok)
      continue;

    var _used_space_x1 = _monument_x;
    var _used_space_y1 = _monument_y;
    var _used_space_x2 = _monument_x2;
    var _used_space_y2 = _monument_y2;

    if (_obj_allowed && (_bonus_pots || (_item_class != -1 && !_main_obj_added))) {
      _used_space_x1 -= 16;
      _used_space_y1 -= 16;
      _used_space_x2 += 16;
      _used_space_y2 += 32;
    } else if (_spawn_arrow_target) {
      _used_space_y2 += 64;
    }

    if (used_space_conflict(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, USED_SPACE_TYPE.OBJ, _monument_in_section)) {
      _monument_ok = false;
      continue;
    }

    if (_monument_ok) {
      var _style = _spawn_arrow_target ? 1 : decor_monuments_allowed_style(_monument_x, _monument_y);

      // If an object has to be placed, make sure the style is not the grave
      if (global.level.Index == DUNGEON_LEVEL.CATACOMBS && _style == 2 && !global.level.catacomb_grave) {
        if (_item_class != -1 && _item_class != ITEM_CLASS.KEY && !_main_obj_added) { // Keys are fine since pots will be chosen if grave and key is needed
          _style = 3;
        }
      }

      var _tile_x = 116 + (_style * 4);

      // Half the time draw the monument mirrored, some of them aren't symetrical so it gives variety
      var _mirrored = flip_coin_bool();

      draw_tile_block(_tmid_walls, _monument_x, _monument_y, _tile_x, LEVEL_TILES_Y, 4, 4, _mirrored);

      // Extra items on top
      var _item_style = 0;
      if (global.level.Index == DUNGEON_LEVEL.CATACOMBS && _style == 1 && chance_roll(0.3)) {
        instance_create_layer(_monument_x + 16, _monument_y + 13, "ObjsFloor_" + _floor_level_str, obj_tomb_skeleton);
      } else {
        _item_style = decor_monument_items(_tmid_decor, _monument_x, _monument_y, _style, _mirrored);
      }

      var _grave = (global.level.Index == DUNGEON_LEVEL.CATACOMBS && _style == 2 && _item_style == 1);

      var _wall_inst1 = wall_obj_create("Objs_" + _floor_level_str, _monument_x, _monument_y, 4, 3);
      _wall_inst1.block_projectiles = true;
      var _wall_inst2 = wall_obj_create("Objs_" + _floor_level_str, _monument_x, _monument_y + 24, 4, 1);
      _wall_inst2.block_projectiles = false;

      array_push(_spawned_monument_positions_x, _monument_x);
      array_push(_spawned_monument_positions_y, _monument_y);

      if (_spawn_arrow_target) {
        CURRENT_ROOM.switch_inst.inst = instance_create_layer(_monument_x + 11, _monument_y + 10, "ObjsHigher_" + _floor_level_str, obj_arrow_switch);
        CURRENT_ROOM.switch_inst.action = SWITCH_ACTION.REVEAL_HIDDEN_OBJ;
        CURRENT_ROOM.switch_inst.inst.action = CURRENT_ROOM.switch_inst.action;
        CURRENT_ROOM.switch_inst.inst.hidden_obj_inst = CURRENT_ROOM.switch_inst.hidden_obj_inst;
        _arrow_target_spawned = true;
        _arrow_target_needed = false;
        _spawn_arrow_target = false;
      } else if (_obj_allowed) {
        if (_item_class != -1 && !_main_obj_added) {
          if (_in_section == _monument_in_section) {
            var _items_y = _monument_y2 + 1;
            var _items_x = _monument_x;

            global.spawned_monument_special_obj = true;
            _main_obj_added = true;

            monument_spawn_item(_monument_x, _monument_y, _floor_level, _floor_level_str, _room_index, _item_class, _grave, _in_section, _items_y, _items_x);
          }
        } else if (_bonus_pots) {
          if (chance_roll(0.5)) { // Switch up pot location since if switch, first one created will have the switch
            _pot1_x = _monument_x;
            _pot2_x = _monument_x + 16;
          } else {
            _pot1_x = _monument_x + 16;
            _pot2_x = _monument_x;
          }

          var _pots_y = _monument_y2 + 1;

          pot_create(_room_index, _pot1_x, _pots_y, probs_random_item_class_pot(false), _in_section);
          pot_create(_room_index, _pot2_x, _pots_y, probs_random_item_class_pot(false), _in_section);
        }
      }

      add_used_space(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, USED_SPACE_TYPE.OBJ, _monument_in_section);

      _monuments_spawned++;
      if (_monuments_spawned >= _total_monuments)
        break;
    }
  }

  ds_list_destroy(_monuments_list);

  return _monuments_spawned > 0;
}

/// @function monument_spawn_item(_monument_x, _monument_y, _floor_level, _floor_level_str, _room_index, _item_class, _grave, _in_section, _items_y, _items_x)
/// @desc Spawns the item, treasure or pots in front of a monument.
/// @self Id.Instance
/// @param {Real} _monument_x Left edge of the monument
/// @param {Real} _monument_y Top edge of the monument
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
/// @param {String} _floor_level_str Floor name used in layer names ("Upper" or "Lower")
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Bool} _grave True when the monument is a grave
/// @param {Bool} _in_section True to spawn inside the active section only
/// @param {Real} _items_y Y position of the item
/// @param {Real} _items_x X position of the item
function monument_spawn_item(_monument_x, _monument_y, _floor_level, _floor_level_str, _room_index, _item_class, _grave, _in_section, _items_y, _items_x) {
  // If key, then sometimes spawn only pots
  if (_item_class == ITEM_CLASS.KEY && (flip_coin_bool() || _grave)) { // If it's catacomb grave, make sure it's pots so you can read the heading
    var _other_item = probs_random_item_class(ITEM_FROM.POT);
    var _pot_item1 = choose(_item_class, _other_item);
    var _pot_item2 = (_pot_item1 == _item_class ? _other_item : _item_class);
    var _pot_inst = pot_create(_room_index, _items_x, _items_y, _pot_item1, _in_section);
    _pot_inst = pot_create(_room_index, _items_x + 16, _items_y, _pot_item2, _in_section);
  } else if (_item_class == ITEM_CLASS.CRYSTAL) { // Using crystal item for crystal switch
    crystal_create(_room_index, _items_x + 8, _items_y);
  } else if (_item_class == ITEM_CLASS.WISH_STONE) { // Using wishstone for warp
    warp_create(_room_index, _items_x + 8, _items_y, _floor_level);
  } else if (_item_class == ITEM_CLASS.STAR) {
    global.spawned_star_inst = instance_create_layer(_monument_x + 16, _monument_y + 48, "Objs_" + _floor_level_str, obj_item_star, { from: ITEM_FROM.ANYWHERE });
  } else {
    if (_item_class != ITEM_CLASS.KEY && !global.switch_add && global.level.Index >= DUNGEON_LEVEL.CATACOMBS && !_grave && global.level.Index != DUNGEON_LEVEL.VILLAGE && global.level.Index != DUNGEON_LEVEL.MINES && chance_roll(CHANCE_DECOR_MONUMENTS_DEADGUY_TREASURE)) {
      instance_create_layer(_items_x + 16, _items_y + 16, "ObjsDoors_" + _floor_level_str, obj_dead_guy);
    } else {
      var _items = (global.switch_add && CURRENT_ROOM.switch_inst.action == SWITCH_ACTION.REVEAL_HIDDEN_OBJ ? 1 : choose(1, 2));
      spawn_treasure_row(_room_index, _items_x + (_items == 1 ? 8 : 0), _items_y, _in_section, _item_class, _items);
    }
  }
}

/// @function spawn_torches(_room_index)
/// @desc Places the torches of a room.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @return {Bool} True if any were placed
function spawn_torches(_room_index) {
  if (global.challenge_options[CHALLENGE_OPTION.DARKNESS] == CHALLENGE_OPTION_DARKNESS.NO_LIGHTS)
    return false;

  var _torch_array = CURRENT_ROOM.Template[$ "Sections"][CURRENT_ROOM.Section_ID][$ "Torches"];

  var _torches_in_template = array_length(_torch_array);
  if (_torches_in_template == 0)
    return false;

  var _success = false;

  var _min_torches = global.switch_add ? min(_torches_in_template, 3) : 1;
  var _torches = irandom_range(_min_torches, 4);

  for (var _torch_index = 0; _torch_index < _torches; _torch_index++) {
    var _spawned_torch = spawn_obj(_room_index, SPECIAL_OBJ.TORCH, false, -1, -1);

    if (!_success && _spawned_torch)
      _success = true;
  }

  if (_success) {
    global.torch_group_index++;
  }

  return _success;
}

/// @function spawn_altar(_room_index, _in_section, _unused_zone, _treasure_contents)
/// @desc Places an altar with a treasure.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Bool} _in_section True to stay inside the room's active section
/// @param {Real} _unused_zone Index of the zone the object must be placed in, or -1 for anywhere
/// @param {Real} _treasure_contents Contents of the treasure
/// @return {Bool} True if it was placed
function spawn_altar(_room_index, _in_section, _unused_zone, _treasure_contents) {
  if (!platform_verify(_room_index, _in_section, _unused_zone))
    return false;

  var _altar_x = global.altar_data.x;
  var _altar_y = global.altar_data.y;
  var _altar_w = global.altar_data.w;
  var _altar_h = global.altar_data.h;
  //===draw Altar===

  var _floor_tmid = get_floor_level_tmid("Tiles_Floor", _altar_x, _altar_y);
  var _wall_tmid = get_floor_level_tmid("Tiles_Walls", _altar_x, _altar_y);
  var _floor_level_str = get_floor_level_string(_altar_x, _altar_y);

  var _altar_tile_w = _altar_w / 8;
  var _altar_tile_h = _altar_h / 8;

  // First clear any blood or bones that may have been drawn in floor draw function which would be on water layer above
  clear_tile_block(global.tmid_water_upper, _altar_x, _altar_y, _altar_tile_w, _altar_tile_h);
  clear_tile_block(global.tmid_water_lower, _altar_x, _altar_y, _altar_tile_w, _altar_tile_h);

  // Draw floor
  var _x, _y;
  for (_y = 0; _y < _altar_tile_h; _y++) {
    for (_x = 0; _x < _altar_tile_w; _x++) {
      var _floor_x = _altar_x + (_x * 8);
      var _floor_y = _altar_y + (_y * 8);
      draw_tile_block(_floor_tmid, _floor_x, _floor_y, 111, LEVEL_TILES_Y + 2, 1, 1);
    }
  }

  // Draw Corners
  draw_tile_block(_wall_tmid, _altar_x, _altar_y, 110, LEVEL_TILES_Y + 1, 1, 1); // TL
  draw_tile_block(_wall_tmid, _altar_x + _altar_w - 8, _altar_y, 112, LEVEL_TILES_Y + 1, 1, 1); // TR
  draw_tile_block(_wall_tmid, _altar_x, _altar_y + _altar_h - 8, 110, LEVEL_TILES_Y + 3, 1, 1); // BL
  draw_tile_block(_wall_tmid, _altar_x + _altar_w - 8, _altar_y + _altar_h - 8, 112, LEVEL_TILES_Y + 3, 1, 1); // BR

  // Draw Top
  for (_x = 0; _x < _altar_tile_w - 2; _x++) {
    var _side_x = _altar_x + 8 + (_x * 8);
    draw_tile_block(_wall_tmid, _side_x, _altar_y, 111, LEVEL_TILES_Y + 1, 1, 1);
  }
  var _wall_inst = wall_obj_create("Objs_" + _floor_level_str, _altar_x, _altar_y, _altar_tile_w, 1);
  _wall_inst.block_projectiles = false;
  _wall_inst.block_items = false;

  // Draw L/R sides
  var _side_xr;
  for (_y = 0; _y < _altar_tile_h - 2; _y++) {
    _side_xr = _altar_x + _altar_w - 8;
    var _side_y = _altar_y + 8 + (_y * 8);

    draw_tile_block(_wall_tmid, _altar_x, _side_y, 110, LEVEL_TILES_Y + 2, 1, 1);
    draw_tile_block(_wall_tmid, _side_xr, _side_y, 112, LEVEL_TILES_Y + 2, 1, 1);
  }
  _wall_inst = wall_obj_create("Objs_" + _floor_level_str, _altar_x, _altar_y, 1, _altar_tile_h);
  _wall_inst.block_projectiles = false;
  _wall_inst.block_items = false;
  _wall_inst = wall_obj_create("Objs_" + _floor_level_str, _side_xr, _altar_y, 1, _altar_tile_h);
  _wall_inst.block_projectiles = false;
  _wall_inst.block_items = false;

  // Draw Stairs
  var _stairs_w = _altar_tile_w - 6;
  var _stairs_x = _altar_x + (4 * (_altar_tile_w - _stairs_w));
  var _stairs_y = _altar_y + _altar_h - 16;
  for (_y = 0; _y < 2; _y++) {
    for (_x = 0; _x < _stairs_w; _x++) {
      var _sx = _stairs_x + (_x * 8);
      var _sy = _stairs_y + (_y * 8);
      draw_tile_block(_floor_tmid, _sx, _sy, 111, LEVEL_TILES_Y, 1, 1);
    }
  }

  // Place an EnemyWall on stairs to prevent enemies from going through them
  //**Replace with wall_obj_create
  var _inst = wall_obj_create("Objs_" + _floor_level_str, _stairs_x, _stairs_y, _stairs_w, 2);
  _inst.floor_level = get_floor_level_id(_floor_level_str);
  _inst.block_link = false;
  _inst.block_link_carry = false;
  _inst.block_projectiles = false;
  _inst.block_items = false;

  // Draw Stair Edges
  draw_tile_block(_wall_tmid, _stairs_x - 8, _stairs_y, 112, LEVEL_TILES_Y, 1, 1); // TL
  draw_tile_block(_wall_tmid, _stairs_x + (_stairs_w * 8), _stairs_y, 110, LEVEL_TILES_Y, 1, 1); // TR
  draw_tile_block(_wall_tmid, _stairs_x - 8, _stairs_y + 8, 112, LEVEL_TILES_Y + 3, 1, 1); // BL
  draw_tile_block(_wall_tmid, _stairs_x + (_stairs_w * 8), _stairs_y + 8, 110, LEVEL_TILES_Y + 3, 1, 1); // TR
  _wall_inst = wall_obj_create("Objs_" + _floor_level_str, _stairs_x - 8, _stairs_y, 1, 2);
  _wall_inst.block_projectiles = false;
  _wall_inst.block_items = false;
  _wall_inst = wall_obj_create("Objs_" + _floor_level_str, _stairs_x + (_stairs_w * 8), _stairs_y, 1, 2);
  _wall_inst.block_projectiles = false;
  _wall_inst.block_items = false;

  // Draw Bottom Sides
  var _side_len = (_altar_tile_w - _stairs_w - 4) / 2;

  for (_x = 0; _x < _side_len; _x++) {
    draw_tile_block(_wall_tmid, _altar_x + 8 + (_x * 8), _stairs_y + 8, 111, LEVEL_TILES_Y + 3, 1, 1);
    draw_tile_block(_wall_tmid, _stairs_x + (_stairs_w * 8) + 8 + (_x * 8), _stairs_y + 8, 111, LEVEL_TILES_Y + 3, 1, 1);
  }
  _wall_inst = wall_obj_create("Objs_" + _floor_level_str, _stairs_x - 16, _stairs_y + 8, 2, 1);
  _wall_inst.block_projectiles = false;
  _wall_inst.block_items = false;
  _wall_inst = wall_obj_create("Objs_" + _floor_level_str, _stairs_x + (_stairs_w * 8), _stairs_y + 8, 2, 1);
  _wall_inst.block_projectiles = false;
  _wall_inst.block_items = false;

  var _items = min(1 + floor((_altar_tile_w - 8) / 2), 5);
  var _items_w = _items * 16;
  var _items_x = _altar_x + ((_altar_w - _items_w) / 2);
  var _items_y = _altar_y + 8 + (_altar_tile_h > 8 ? (_altar_tile_h > 10 ? 16 : 8) : 0);

  spawn_treasure_row(_room_index, _items_x, _items_y, _in_section, _treasure_contents, _items);

  if (_unused_zone != -1)
    CURRENT_ROOM.unused_zone = -1;

  return true;
}

/// @function spawn_shop(_room_index, _in_section, _unused_zone)
/// @desc Places a shop.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Bool} _in_section True to stay inside the room's active section
/// @param {Real} _unused_zone Index of the zone the object must be placed in, or -1 for anywhere
/// @return {Bool} True if it was placed
function spawn_shop(_room_index, _in_section, _unused_zone) {
  if (!platform_verify(_room_index, _in_section, _unused_zone, 20))
    return false;

  var _shop_x = global.altar_data.x;
  var _shop_y = global.altar_data.y;
  var _shop_w = global.altar_data.w;
  var _shop_h = 64;
  var _shop_tile_w = _shop_w / 8;
  var _shop_tile_h = _shop_h / 8;

  var _floor_tmid = get_floor_level_tmid("Tiles_Floor", _shop_x, _shop_y);
  var _floor_level_str = get_floor_level_string(_shop_x, _shop_y);

  // First clear any blood or bones that may have been drawn in floor draw function which would be on water layer above
  clear_tile_block(global.tmid_water_upper, _shop_x, _shop_y, _shop_tile_w, _shop_tile_h);
  clear_tile_block(global.tmid_water_lower, _shop_x, _shop_y, _shop_tile_w, _shop_tile_h);

  // Draw floor
  var _far_edge_x = _shop_x + ((_shop_tile_w - 1) * 8);
  var _far_edge_y = _shop_y + ((_shop_tile_h - 1) * 8);
  // TL Corner
  draw_tile_block(_floor_tmid, _shop_x, _shop_y, 15, 0, 1, 1);
  // TR Corner
  draw_tile_block(_floor_tmid, _far_edge_x, _shop_y, 17, 0, 1, 1);
  // BL Corner
  draw_tile_block(_floor_tmid, _shop_x, _far_edge_y, 15, 2, 1, 1);
  // BR Corner
  draw_tile_block(_floor_tmid, _far_edge_x, _far_edge_y, 17, 2, 1, 1);

  // Top & Bottom Edges
  for (var _x = 1; _x < _shop_tile_w - 1; _x++) {
    var _floor_x = _shop_x + (_x * 8);
    draw_tile_block(_floor_tmid, _floor_x, _shop_y, 16, 0, 1, 1);
    draw_tile_block(_floor_tmid, _floor_x, _far_edge_y, 16, 2, 1, 1);
  }

  // Top & Bottom Edges
  for (var _y = 1; _y < _shop_tile_h - 1; _y++) {
    var _floor_y = _shop_y + (_y * 8);
    draw_tile_block(_floor_tmid, _shop_x, _floor_y, 15, 1, 1, 1);
    draw_tile_block(_floor_tmid, _far_edge_x, _floor_y, 17, 1, 1, 1);
  }

  // Main floor
  for (var _y = 1; _y < _shop_tile_h - 1; _y++) {
    for (var _x = 1; _x < _shop_tile_w - 1; _x++) {
      var _floor_x = _shop_x + (_x * 8);
      var _floor_y = _shop_y + (_y * 8);
      draw_tile_block(_floor_tmid, _floor_x, _floor_y, 16, 1, 1, 1);
    }
  }

  var _shop_inst = instance_create_layer(_shop_x, _shop_y, "ObjsFloor_" + _floor_level_str, obj_shop, { room_index: _room_index, shop_w: _shop_w, shop_h: _shop_h, shop_type: SHOP_TYPES.VARIOUS });

  // Add shop to large map items so we can draw the icon if Link has a compass
  ds_list_add(global.large_map_items, _shop_inst);

  // Create wall obj
  var _wall_inst = wall_obj_create("Objs_" + _floor_level_str, _shop_x + 8, _shop_y + 8, _shop_tile_w - 2, _shop_tile_h - 2,,, obj_shop_wall);
  _wall_inst.shop_inst = _shop_inst;
  _wall_inst.block_projectiles = false;

  if (_unused_zone != -1)
    CURRENT_ROOM.unused_zone = -1;

  return true;
}

/// @function spawn_switch_blocks(_room_index)
/// @desc Places the raised and lowered blocks that crystal switches control around the section of a room.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function spawn_switch_blocks(_room_index) {
  if (CURRENT_ROOM.Section_ID == 0)
    exit;

  if (CURRENT_ROOM.Section_WallType != SECTION_WALL_TYPE.SWITCH_BLOCK)
    exit;

  var _section_walls_array = CURRENT_ROOM.Template[$ "Sections"][CURRENT_ROOM.Section_ID][$ "SectionWalls"];

  var _walls = array_length(_section_walls_array);
  if (_walls == 0)
    exit;

  // Set the boundaries of the entire SB in X1/Y1/X2/Y2.

  var _x1 = 100000;
  var _y1 = 100000;
  var _x2 = -100000;
  var _y2 = -100000;

  var _sb_segments_list = ds_list_create(); // Keep track of all the SB segments so we can figure out the corners after

  for (var _section_wall_index = 0; _section_wall_index < _walls; _section_wall_index++) {
    var _sb = _section_walls_array[_section_wall_index];

    var _switch_box_shift_string = get_property_value(_sb[$ "properties"], "SB");
    if (_switch_box_shift_string == -1)
      continue; // Wall can't be used as a switchbox, go to the next one

    ds_list_add(_sb_segments_list, _sb);

    var _sb_x1 = CURRENT_ROOM.x + _sb.x;
    var _sb_y1 = CURRENT_ROOM.y + _sb.y;
    var _sb_x2 = _sb_x1 + _sb.width - 1;
    var _sb_y2 = _sb_y1 + _sb.height - 1;

    // Shift the Switch blocks based on the shift codes found
    if (string_pos("L", _switch_box_shift_string) != 0) {
      _sb_x1 -= 8;
    }
    if (string_pos("R", _switch_box_shift_string) != 0) {
      _sb_x2 += 8;
    }
    if (string_pos("U", _switch_box_shift_string) != 0) {
      _sb_y1 -= 8;
    }
    if (string_pos("D", _switch_box_shift_string) != 0) {
      _sb_y2 += 8;
    }

    if (_sb_x1 < _x1)
      _x1 = _sb_x1;
    if (_sb_y1 < _y1)
      _y1 = _sb_y1;
    if (_sb_x2 > _x2)
      _x2 = _sb_x2;
    if (_sb_y2 > _y2)
      _y2 = _sb_y2;
  }

  // Keep track if we need corner blocks
  var _tl_corner = false;
  var _tr_corner = false;
  var _bl_corner = false;
  var _br_corner = false;

  // Check each combination of 2 segments for corner overlaps, thene set those corners to true
  var _segments = ds_list_size(_sb_segments_list);
  for (var i = 0; i < _segments - 1; i++) {
    var _sb1 = _sb_segments_list[| i];
    var _segment1_x1 = _sb1.x;
    var _segment1_y1 = _sb1.y;
    var _segment1_x2 = _sb1.x + _sb1.width - 1;
    var _segment1_y2 = _sb1.y + _sb1.height - 1;
    for (var j = i + 1; j < _segments; j++) {
      var _sb2 = _sb_segments_list[| j];
      var _segment2_x1 = _sb2.x;
      var _segment2_y1 = _sb2.y;
      var _segment2_x2 = _sb2.x + _sb2.width - 1;
      var _segment2_y2 = _sb2.y + _sb2.height - 1;

      if (_segment1_x1 == _segment2_x1 && _segment1_y1 == _segment2_y1)
        _tl_corner = true;
      if (_segment1_x2 == _segment2_x2 && _segment1_y1 == _segment2_y1)
        _tr_corner = true;
      if (_segment1_x1 == _segment2_x1 && _segment1_y2 == _segment2_y2)
        _bl_corner = true;
      if (_segment1_x2 == _segment2_x2 && _segment1_y2 == _segment2_y2)
        _br_corner = true;
    }
  }

  ds_list_destroy(_sb_segments_list);

  var _inst = instance_create_layer(_x1, _y1, "ObjsDoors_Upper", obj_switch_block);

  _inst.X1 = _x1;
  _inst.Y1 = _y1;
  _inst.X2 = _x2;
  _inst.Y2 = _y2;
  _inst.corner_tl = _tl_corner;
  _inst.corner_tr = _tr_corner;
  _inst.corner_bl = _bl_corner;
  _inst.corner_br = _br_corner;

  if (_segments == 1) {
    if (_x2 - _x1 == 15)
      _inst.segment_l = true;
    if (_y2 - _y1 == 15)
      _inst.segment_t = true;
  } else {
    // We can determine the segment edges based on the corners present
    _inst.segment_l = _tl_corner || _bl_corner;
    _inst.segment_r = _tr_corner || _br_corner;
    _inst.segment_t = _tl_corner || _tr_corner;
    _inst.segment_b = _bl_corner || _br_corner;
  }

  if (_inst.segment_l) {
    _inst.segment_l_y = _y1 + (_inst.corner_tl ? 16 : 0);
    var _segment_end_y = _y2 - (_inst.corner_bl ? 16 : 0);
    _inst.segment_l_h = _segment_end_y - _inst.segment_l_y + 1;
    _inst.segment_l_wall = wall_obj_create("Objs_Upper", _x1, _y1, 2, (_y2 - _y1 + 1) / 8);
    _inst.segment_l_wall.switch_block_inst = _inst;
    _inst.segment_l_wall.is_switch_block = true;
    _inst.segment_l_wall.block_projectiles = false;
    _inst.segment_l_wall.block_items = false;
  }
  if (_inst.segment_r) {
    _inst.segment_r_y = _y1 + (_inst.corner_tr ? 16 : 0);
    var _segment_end_y = _y2 - (_inst.corner_br ? 16 : 0);
    _inst.segment_r_h = _segment_end_y - _inst.segment_r_y + 1;
    _inst.segment_r_wall = wall_obj_create("Objs_Upper", _x2 - 15, _y1, 2, (_y2 - _y1 + 1) / 8);
    _inst.segment_r_wall.switch_block_inst = _inst;
    _inst.segment_r_wall.is_switch_block = true;
    _inst.segment_r_wall.block_projectiles = false;
    _inst.segment_r_wall.block_items = false;
  }
  if (_inst.segment_t) {
    _inst.segment_t_x = _x1 + (_inst.corner_tl ? 16 : 0);
    var _segment_end_x = _x2 - (_inst.corner_tr ? 16 : 0);
    _inst.segment_t_w = _segment_end_x - _inst.segment_t_x + 1;
    _inst.segment_t_wall = wall_obj_create("Objs_Upper", _x1, _y1, (_x2 - _x1 + 1) / 8, 2);
    _inst.segment_t_wall.switch_block_inst = _inst;
    _inst.segment_t_wall.is_switch_block = true;
    _inst.segment_t_wall.block_projectiles = false;
    _inst.segment_t_wall.block_items = false;
  }
  if (_inst.segment_b) {
    _inst.segment_b_x = _inst.X1 + (_inst.corner_bl ? 16 : 0);
    var _segment_end_x = _inst.X2 - (_inst.corner_br ? 16 : 0);
    _inst.segment_b_w = _segment_end_x - _inst.segment_b_x + 1;
    _inst.segment_b_wall = wall_obj_create("Objs_Upper", _x1, _y2 - 15, (_x2 - _x1 + 1) / 8, 2);
    _inst.segment_b_wall.switch_block_inst = _inst;
    _inst.segment_b_wall.is_switch_block = true;
    _inst.segment_b_wall.block_projectiles = false;
    _inst.segment_b_wall.block_items = false;
  }

  _inst.color = DUNGEON_ROOM.Section_Color;

  if (_inst.color == global.level.switch_block_active_color) {
    _inst.img_index = 0;
    _inst.raised = false;
    switch_block_set_walls(_inst);
  }
}

/// @function spawn_enemies(_room_index, [_special_item])
/// @desc Places enemies in a room.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} [_special_item] Item that one enemy must carry, or -1
/// @return {Bool} True if any were placed
function spawn_enemies(_room_index, _special_item = -1) {
  if (DEBUG) {
    if (global.test_game)
      return false;
  }

  var _enemy_area_array = CURRENT_ROOM.Template[$ "Sections"][CURRENT_ROOM.Section_ID][$ "Enemies"];

  var _enemy_areas_in_template = array_length(_enemy_area_array);

  if (_enemy_areas_in_template == 0)
    return false;

  var _room_area = (CURRENT_ROOM.GridW * CURRENT_ROOM.GridH); // Larger Rooms should have more enemies, so multiply amount by a factor of RoomArea

  var _pack_points_min = floor((4 + (global.level.Index / 4)) * _room_area); // Pack points are used up when an enemy is generated. Larger enemies use up more pack points that smaller ones.
  var _pack_points_max = floor((8 + global.level.Index) * _room_area);

  // Give smaller rooms less points
  var _room_size_factor = 1;
  switch (CURRENT_ROOM.template_class) {
    case ROOM_TEMPLATE_CLASS.MAIN_LOWER:
      _room_size_factor = 0.7;
      break;

    case ROOM_TEMPLATE_CLASS.STAIRS:
      _room_size_factor = 0.5;
      break;
  }

  var _more_enemy_factor = global.challenge_options[CHALLENGE_OPTION.ENEMIES] + 1;

  _pack_points_min = (_pack_points_min * _room_size_factor * _more_enemy_factor);
  _pack_points_max = (_pack_points_max * _room_size_factor * _more_enemy_factor);

  var _total_pack_points = ceil(min(irandom_range(_pack_points_min, _pack_points_max), 30 * _more_enemy_factor));

  var _enemy_trap = false;
  var _enemy_trap_ok = false;
  if (CURRENT_ROOM.special_object == SPECIAL_DUNGEON_OBJ.ENEMY_TRAP) {
    var _enemy_trap_doors_ok = true;

    for (var _door_index = 0; _door_index < array_length(CURRENT_ROOM.Doors); _door_index++) {
      var _door = CURRENT_ROOM.Doors[_door_index];
      if (_door.Status != DOOR_STATUS.OPEN) {
        _enemy_trap_doors_ok = false;
        break;
      }
    }

    _enemy_trap = _enemy_trap_doors_ok;
  }

  // List of all possible enemies
  var _enemy_list = ds_list_create();

  var _enemy_types;
  for (var _pass = 0; _pass < 2; _pass++) {
    _enemy_types = 0;

    for (var _obj_index = 0; _obj_index < array_length(global.enemy_data); _obj_index++) {
      // Don't add wall-type enemies to list
      if (enemy_is_wall(_obj_index) || enemy_is_obstacle(_obj_index))
        continue;

      if (global.level.Index == DUNGEON_LEVEL.LANMOLAS_LAIR) {
        // If room doesn't have sand, or room has a crystal which they can get stuck in, don't use enemies that emerge from sand
        if (enemy_is_underground(_obj_index)) {
          if (!CURRENT_ROOM.sand || CURRENT_ROOM.special_object == SPECIAL_DUNGEON_OBJ.CRYSTAL) {
            continue;
          }
        }
      }

      if (CURRENT_ROOM.template_class == ROOM_TEMPLATE_CLASS.STAIRS || CURRENT_ROOM.Section_ID >= 25) {
        // Don't spawn ennemies that are lit up/or can shoot projectiles when there's stairs or walkway, their lights appear on upper level if on lower level, too difficult to change the lighting system to accomodate.

        if (_obj_index == obj_enemy_bubble || _obj_index == obj_enemy_goriya || _obj_index == obj_enemy_kodongo || _obj_index == obj_enemy_wizzrobe || _obj_index == obj_enemy_bari)
          continue;

        if (_obj_index == obj_enemy_soldier_mace)
          continue; // His mace shows above walkways when below it.

        // Don't spawn jumping or flying enemies if template has no jumping property since they switch floor levels when jumping causing them to go through upper level platforms, or appear under door beams.
        // Also Link can hit them when he's under a platform
        if (enemy_can_jump(_obj_index)) {
          if (get_property_value(CURRENT_ROOM.Template.properties, "NoJumpingEnemies") != -1)
            continue;
        }

        if (enemy_can_fly(_obj_index)) {
          if (get_property_value(CURRENT_ROOM.Template.properties, "NoFlyingEnemies") != -1)
            continue;
        }
      }

      if (CURRENT_ROOM.template_class == ROOM_TEMPLATE_CLASS.STAIRS) {
        // They follow you around so they can easilly get to the stairs before you
        if (_obj_index == obj_enemy_helmasaur || _obj_index == obj_enemy_hardhat_beetle || _obj_index == obj_enemy_ropa || _obj_index == obj_enemy_hoarder)
          continue;
        if (_obj_index == obj_enemy_leever)
          continue; // Leevers can go from top floor to bottom, watch glitchy and didn't look good
      }

      if (_enemy_trap && !enemy_good_for_trap(_obj_index))
        continue;

      var _data = global.enemy_data[_obj_index];
      if (!is_struct(_data))
        continue;

      var _enemy_multiple = _data.levels[global.level.Index];
      repeat (_enemy_multiple) { // Add this amount to the list, higher values mean more likely it will get picked
        ds_list_add(_enemy_list, _obj_index);
      }
      if (_enemy_multiple > 0)
        _enemy_types++;
    }
    // Check to see if list is empty, if it is:
    //	If we want an enemy trap but there's none in the list for this level, then set the trap to false and redo the list count for all enemies
    //	If normal list is empty, return false
    if (ds_list_size(_enemy_list) == 0) {
      if (_enemy_trap) {
        _enemy_trap = false;
        continue;
      } else {
        ds_list_destroy(_enemy_list);
        return false;
      }
    }
    break;
  }

  var _enemy_trap_inst = _enemy_trap ? instance_create_layer(CURRENT_ROOM.x + 16, CURRENT_ROOM.y + 16, "System", obj_enemy_trap, { room_index: _room_index, X2: CURRENT_ROOM.x + CURRENT_ROOM.width - 17, Y2: CURRENT_ROOM.y + CURRENT_ROOM.height - 17 }) : noone;

  var _enemy_types_selected = irandom_range(CURRENT_ROOM.SizeIndex == ROOM_SIZE._1X1 ? 1 : 2, min(_enemy_types, 3));

  ds_list_shuffle(_enemy_list);

  enemy_list_move_key_holders(_enemy_list, _special_item);

  var _enemy_choice_list = ds_list_create();
  for (var i = 0; i < _enemy_types_selected; i++) {
    ds_list_add(_enemy_choice_list, _enemy_list[| i]);
  }
  ds_list_destroy(_enemy_list);

  var _wall_type_enemy = enemy_pick_wall_type(_room_index);

  var _spawned = false;

  if (_enemy_trap)
    _total_pack_points = ceil(_total_pack_points * 1.2);

  var _enemy_index, _wall_collision_inst, _dist_to_wall, _dist_to_door, _item_holding;
  while (_total_pack_points > 0 && ds_list_size(_enemy_choice_list) > 0) {
    var _pack_points = 0;
    if (_wall_type_enemy != -1) {
      _enemy_index = _wall_type_enemy;
    } else {
      ds_list_shuffle(_enemy_choice_list);
      _enemy_index = _enemy_choice_list[| 0];
      _pack_points = global.enemy_data[_enemy_index].pack_points;

      switch (_enemy_index) {
        case obj_enemy_rat:
          if (global.level.Index == DUNGEON_LEVEL.SEWERS)
            _pack_points = 1; // Make sewers infested with rats, normally it's 2
          break;

        case obj_enemy_buzz:
          if (global.level.Index == DUNGEON_LEVEL.SEWERS)
            _pack_points = 2; // Spawn less in earlier levels, normally it's 1
          break;

        case obj_enemy_bari:
          if (global.level.Index == DUNGEON_LEVEL.AGHANIM1)
            _pack_points = 1.75; // Spawn more for Aghanim level, normally it's 3
          break;
      }

      if (_pack_points > _total_pack_points) {
        ds_list_find_delete_all(_enemy_choice_list, _enemy_index);
        continue;
      }
    }

    var _spawned_try = false;
    for (var _tries = 0; _tries < 75; _tries++) { // Try random positions until enemy is at a safe distance

      var _enemy_area = _enemy_area_array[irandom(_enemy_areas_in_template - 1)];
      var _enemy_area_x = CURRENT_ROOM.x + _enemy_area.x;
      var _enemy_area_y = CURRENT_ROOM.y + _enemy_area.y;
      var _floor_level = get_floor_level_id(_enemy_area_x, _enemy_area_y);
      var _floor_level_str = get_floor_level_string(_floor_level);

      var _enemy_x = _enemy_area_x + irandom(_enemy_area.width);
      var _enemy_y = _enemy_area_y + irandom(_enemy_area.height);

      var _min_dist_from_wall = 8;

      var _check_for_objs = true;

      var _used_space_type = USED_SPACE_TYPE.ENEMY;
      var _used_space_buffer = 0;

      switch (_enemy_index) {
        case obj_enemy_beamos:
        case obj_enemy_medusa:
        case obj_enemy_cannon:
          _enemy_x = floor(_enemy_x / 8) * 8; // Allign wall-type enemies to grid
          _enemy_y = floor(_enemy_y / 8) * 8;
          _min_dist_from_wall = 24;
          _used_space_type = USED_SPACE_TYPE.OBJ;
          _used_space_buffer = 16;
          break;

        case obj_enemy_keese:
        case obj_enemy_zirro:
          _floor_level = UPPER_LOWER;
          break;

        case obj_enemy_poe:
          _enemy_x = CURRENT_ROOM.x + (128 * CURRENT_ROOM.GridW);
          _enemy_y = CURRENT_ROOM.y + 64;
          _floor_level = UPPER_LOWER;
          _check_for_objs = false;
          break;

        case obj_enemy_eyegore:
        case obj_enemy_hinox:
        case obj_enemy_wizzrobe:
          _used_space_buffer = 8;
          break;

        case obj_enemy_kyameron_emitter:
        case obj_enemy_hover:
          if (!on_water_tile(_floor_level == UPPER ? global.tmid_water_upper : global.tmid_water_lower, _enemy_x, _enemy_y))
            continue;
          break;

        case obj_enemy_geldman:
          _min_dist_from_wall = 24;
        case obj_enemy_delavant:
        case obj_enemy_leever:
          if (!on_sand_tile(_floor_level == UPPER ? global.tmid_floor_upper : global.tmid_floor_lower, _enemy_x, _enemy_y))
            continue;
          break;
      }

      var _enemy_sprite = object_get_sprite(_enemy_index);
      var _sprite_offset_x = sprite_get_xoffset(_enemy_sprite);
      var _sprite_offset_y = sprite_get_yoffset(_enemy_sprite);

      var _used_space_x1 = _enemy_x + sprite_get_bbox_left(_enemy_sprite) - _sprite_offset_x - _used_space_buffer;
      var _used_space_y1 = _enemy_y + sprite_get_bbox_top(_enemy_sprite) - _sprite_offset_y - _used_space_buffer;
      var _used_space_x2 = _enemy_x + sprite_get_bbox_right(_enemy_sprite) - _sprite_offset_x + _used_space_buffer;
      var _used_space_y2 = _enemy_y + sprite_get_bbox_bottom(_enemy_sprite) - _sprite_offset_y + _used_space_buffer;

      var _enemy_is_in_section = in_section_area(_room_index, _enemy_x, _enemy_y, CURRENT_ROOM.Section_ID, true);

      if (_check_for_objs) {
        if (used_space_conflict(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, _used_space_type, _enemy_is_in_section))
          continue;
      }

      _item_holding = -1;
      var _can_hold_special_item = global.enemy_data[_enemy_index].special_item == 0 ? false : true;
      var _can_hold_bonus_item = global.enemy_data[_enemy_index].item == 0 ? false : true;

      if (_special_item != -1 && _can_hold_special_item && !global.enemy_has_special_item) {
        _item_holding = _special_item;
      }

      if (_item_holding == -1 && _can_hold_bonus_item) {
        if (chance_roll(CHANCE_ENEMY_BONUS_ITEM)) {
          _item_holding = probs_random_item_class_pot(true, false);
          if (_item_holding == ITEM_CLASS.FAIRY)
            _item_holding = probs_random_item_class_pot(true, true);
        }
      }

      var _enemy_inst = instance_create_layer(_enemy_x, _enemy_y, "Objs_" + _floor_level_str, _enemy_index, { floor_level: _floor_level,
        item_holding: _item_holding,
        section_id: CURRENT_ROOM.Section_ID,
        room_index: _room_index });

      if (_check_for_objs) {
        with (_enemy_inst) {
          _wall_collision_inst = obj_collision(x, y, obj_wall, floor_level);
          _dist_to_wall = distance_to_object(obj_wall);
          _dist_to_door = distance_to_object(obj_door);
        }

        if (_wall_collision_inst == noone && _dist_to_wall >= _min_dist_from_wall && _dist_to_door >= 32) {
          add_used_space(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, _used_space_type, _enemy_is_in_section);
          _spawned = true;
          _spawned_try = true;
          break;
        } else {
          instance_destroy(_enemy_inst);
        }
      } else {
        _spawned = true;
        _spawned_try = true;
        break;
      }
    }

    if (_spawned && _item_holding == _special_item)
      global.enemy_has_special_item = true;

    if (_spawned_try) {
      _total_pack_points -= _pack_points;

      if (enemy_good_for_special_attack(_enemy_index)) {
        CURRENT_ROOM.star_enemy_count++;
      }

      if (_enemy_trap && enemy_good_for_trap(_enemy_index)) {
        _enemy_trap_ok = true;
      }

      if (_enemy_index == obj_enemy_soldier_mace) {
        // Only allow 1 mace soldier per room
        ds_list_find_delete_all(_enemy_choice_list, obj_enemy_soldier_mace);
      }
    } else {
      ds_list_find_delete_all(_enemy_choice_list, _enemy_index);
    }

    _wall_type_enemy = -1;
  }

  ds_list_destroy(_enemy_choice_list);

  if (_spawned && _enemy_trap_inst != noone && _enemy_trap && _enemy_trap_ok) {
    for (var _door_index = 0; _door_index < array_length(CURRENT_ROOM.Doors); _door_index++) {
      var _door = CURRENT_ROOM.Doors[_door_index];
      _door.Status = DOOR_STATUS.CLOSED;
    }
    with (obj_door) {
      if (room_index == _room_index)
        Status = DOOR_STATUS.CLOSED;
    }
  } else {
    if (_enemy_trap_inst != noone)
      instance_destroy(_enemy_trap_inst);
  }

  return _spawned;
}

/// @function enemy_list_move_key_holders(_enemy_list, _special_item)
/// @desc Moves the enemies that can hold a key to the front of the list.
/// @param {Id.DsList} _enemy_list Enemies that can appear in the room
/// @param {Enum.ITEM_CLASS} _special_item Item an enemy has to hold, or -1
function enemy_list_move_key_holders(_enemy_list, _special_item) {
  // If enemy needs a key, then move all enemies that can hold special item to front of list so they are sure to get picked
  if (_special_item == ITEM_CLASS.KEY) {
    for (var _obj_index = 0; _obj_index < array_length(global.enemy_data); _obj_index++) {
      var _data = global.enemy_data[_obj_index];
      if (!is_struct(_data))
        continue;
      if (_data.special_item != 0) {
        var _key_enemy_index = ds_list_find_index(_enemy_list, _obj_index);
        if (_key_enemy_index != -1) {
          ds_list_delete(_enemy_list, _key_enemy_index);
          ds_list_insert(_enemy_list, 0, _obj_index);
        }
      }
    }
  }
}

/// @function enemy_pick_wall_type(_room_index)
/// @desc Picks the kind of wall enemy the room may have.
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @return {Asset.GMObject} Object of the wall enemy, or -1
function enemy_pick_wall_type(_room_index) {
  var _wall_type_enemy = -1;

  // Pick the type of wall enemy the room may have
  var _wall_enemies_list = ds_list_create();
  if (!global.spawned_rolling_spikes && chance_roll(CHANCE_SPAWN_WALL_ENEMIES)) {
    if (!((CURRENT_ROOM.template_class == ROOM_TEMPLATE_CLASS.MAIN_LOWER && CURRENT_ROOM.SizeIndex == ROOM_SIZE._1X1) || CURRENT_ROOM.template_class == ROOM_TEMPLATE_CLASS.STAIRS)) {
      repeat (global.enemy_data[obj_enemy_beamos].levels[global.level.Index]) {
        ds_list_add(_wall_enemies_list, obj_enemy_beamos);
      }
      repeat (global.enemy_data[obj_enemy_cannon].levels[global.level.Index]) {
        ds_list_add(_wall_enemies_list, obj_enemy_cannon);
      }
    }
    repeat (global.enemy_data[obj_enemy_medusa].levels[global.level.Index]) {
      ds_list_add(_wall_enemies_list, obj_enemy_medusa);
    }
  }

  if (ds_list_size(_wall_enemies_list) > 0) {
    ds_list_shuffle(_wall_enemies_list);
    _wall_type_enemy = _wall_enemies_list[| 0];
  }
  ds_list_destroy(_wall_enemies_list);

  return _wall_type_enemy;
}

/// @function spawn_rolling_spikes(_room_index)
/// @desc Places rolling spikes in a room.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @return {Bool} True if any were placed
function spawn_rolling_spikes(_room_index) {
  if (_room_index == global.level.room_index_entrance)
    return false;

  if (CURRENT_ROOM.Section_ID != 0)
    return false;

  if (global.enemy_data[obj_enemy_rolling_spike][$ "levels"][global.level.Index] == 0)
    return false;

  if (global.level.max_rolling_spikes == 0)
    return false;

  if (!chance_roll(CHANCE_SPAWN_ROLLING_SPIKES))
    return false;

  var _rolling_spike_array = CURRENT_ROOM.Template[$ "Sections"][CURRENT_ROOM.Section_ID][$ "RollingSpikes"];

  var _rolling_spikes_in_template = array_length(_rolling_spike_array);

  if (_rolling_spikes_in_template == 0)
    return false;

  var _rolling_spike_list = ds_list_create_sequence_shuffled(0, _rolling_spikes_in_template - 1);

  var _spawn_rolling_spike = false;

  var _path_wall_list = ds_list_create();

  var _tries, _path_area_x1, _path_area_y1, _path_area_x2, _path_area_y2, _rolling_spike_x, _rolling_spike_y, _rolling_spike, _rolling_spike_is_in_section;
  for (var _rolling_spike_index = 0; _rolling_spike_index < _rolling_spikes_in_template; _rolling_spike_index++) {
    _rolling_spike = _rolling_spike_array[_rolling_spike_list[| _rolling_spike_index]];

    _rolling_spike_x = CURRENT_ROOM.x + _rolling_spike.x;
    _rolling_spike_y = CURRENT_ROOM.y + _rolling_spike.y;

    _rolling_spike_is_in_section = in_section_area(_room_index, _rolling_spike_x, _rolling_spike_y, CURRENT_ROOM.Section_ID, true);

    // Determine path area
    switch (_rolling_spike.gid) {
      case TEMPLATE_OBJ_GID.ROLLING_SPIKES_H:
        // Determine full path and add that space to UsedSpaceArea
        _path_area_x1 = _rolling_spike_x;
        _path_area_y1 = _rolling_spike_y;
        _path_area_x2 = _path_area_x1 + 15;
        _path_area_y2 = _path_area_y1 + _rolling_spike.height - 1;

        _tries = 60;
        while (--_tries > 0) {
          if (collision_rectangle_list(_path_area_x1 - 8, _path_area_y1, _path_area_x1, _path_area_y2, obj_wall, false, true, _path_wall_list, false) > 0)
            break;
          _path_area_x1 -= 8;
        }
        _tries = 60;
        while (--_tries > 0) {
          if (collision_rectangle_list(_path_area_x2, _path_area_y1, _path_area_x2 + 8, _path_area_y2, obj_wall, false, true, _path_wall_list, false) > 0)
            break;
          _path_area_x2 += 8;
        }

        break;
      case TEMPLATE_OBJ_GID.ROLLING_SPIKES_V:
        // Determine full path and add that space to UsedSpaceArea
        _path_area_x1 = _rolling_spike_x;
        _path_area_y1 = _rolling_spike_y;
        _path_area_x2 = _path_area_x1 + _rolling_spike.width - 1;
        _path_area_y2 = _path_area_y1 + 15;

        _tries = 60;
        while (--_tries > 0) {
          if (collision_rectangle_list(_path_area_x1, _path_area_y1 - 8, _path_area_x2, _path_area_y1, obj_wall, false, true, _path_wall_list, false) > 0)
            break;
          _path_area_y1 -= 8;
        }
        _tries = 60;
        while (--_tries > 0) {
          if (collision_rectangle_list(_path_area_x1, _path_area_y2, _path_area_x2, _path_area_y2 + 8, obj_wall, false, true, _path_wall_list, false) > 0)
            break;
          _path_area_y2 += 8;
        }

        break;
    }

    if (used_space_conflict(_room_index, _path_area_x1, _path_area_y1, _path_area_x2, _path_area_y2, USED_SPACE_TYPE.ENEMY, _rolling_spike_is_in_section)) {
      continue;
    } else {
      _spawn_rolling_spike = true;
      break;
    }
  }

  ds_list_destroy(_path_wall_list);
  ds_list_destroy(_rolling_spike_list);

  if (!_spawn_rolling_spike)
    return false;

  var _floor_level = get_floor_level_id(_rolling_spike_x, _rolling_spike_y);
  var _floor_level_str = get_floor_level_string(_floor_level);
  var _rolling_spike_inst = instance_create_layer(_rolling_spike_x, _rolling_spike_y, "Objs_" + _floor_level_str, obj_enemy_rolling_spike, { floor_level: _floor_level,
    item_holding: noone,
    section_id: CURRENT_ROOM.Section_ID,
    room_index: _room_index });

  switch (_rolling_spike.gid) {
    case TEMPLATE_OBJ_GID.ROLLING_SPIKES_H:
      _rolling_spike_inst.sprite_index = spr_enemy_rolling_spikes_h;
      _rolling_spike_inst.vx = _rolling_spike_inst.travel_speed;
      _rolling_spike_inst.initial_vx = _rolling_spike_inst.vx;
      _rolling_spike_inst.H = _rolling_spike.height;
      _rolling_spike_inst.dir = HORIZONTAL;

      break;
    case TEMPLATE_OBJ_GID.ROLLING_SPIKES_V:
      _rolling_spike_inst.sprite_index = spr_enemy_rolling_spikes_v;
      _rolling_spike_inst.vy = _rolling_spike_inst.travel_speed;
      _rolling_spike_inst.initial_vy = _rolling_spike_inst.vy;
      _rolling_spike_inst.W = _rolling_spike.width;
      _rolling_spike_inst.dir = VERTICAL;

      break;
  }

  with (_rolling_spike_inst) {
    rolling_spikes_set_mask_sprite();
  }

  add_used_space(_room_index, _path_area_x1, _path_area_y1, _path_area_x2, _path_area_y2, USED_SPACE_TYPE.ENEMY, _rolling_spike_is_in_section, _rolling_spike_inst);

  global.level.max_rolling_spikes--;

  return true;
}

/// @function spawn_guru_bars(_room_index)
/// @desc Places Guru bars in a room.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @return {Bool} True if any were placed
function spawn_guru_bars(_room_index) {
  if (_room_index == global.level.room_index_entrance)
    return false;

  if (global.level.max_guru_bars == 0)
    return false;

  if (global.enemy_data[obj_enemy_guru_bar][$ "levels"][global.level.Index] == 0)
    return false;

  if (CURRENT_ROOM.Section_ID != 0)
    return false;

  if (global.spawned_shop || global.spawned_kinstone || obstacle_class_check(_room_index, ROOM_OBSTACLE_CLASS.MOVING_FLOORS))
    return false;

  if (global.spawned_rolling_spikes || global.spawned_moving_spike_blocks)
    return false;

  if (CURRENT_ROOM.special_object == SPECIAL_DUNGEON_OBJ.ENEMY_TRAP && CURRENT_ROOM.SizeIndex == ROOM_SIZE._1X1 && CURRENT_ROOM.lower_doors)
    return false; // No space to avoid guru bar in trapped room

  if (!chance_roll(CHANCE_SPAWN_GURU_BARS))
    return false;

  var _guru_bar_array = CURRENT_ROOM.Template[$ "Sections"][CURRENT_ROOM.Section_ID][$ "GuruBars"];

  var _guru_bars_in_template = array_length(_guru_bar_array);

  if (_guru_bars_in_template == 0)
    return false;

  var _guru_bar_list = ds_list_create_sequence_shuffled(0, _guru_bars_in_template - 1);
  for (var _guru_bar_index = 0; _guru_bar_index < _guru_bars_in_template; _guru_bar_index++) {
    var _guru_bar = _guru_bar_array[_guru_bar_list[| _guru_bar_index]];

    var _angle = _guru_bar.height == 16 ? 0 : 90;
    var _guru_bar_x = CURRENT_ROOM.x + _guru_bar.x + (_angle == 0 ? 56 : 0);
    var _guru_bar_y = CURRENT_ROOM.y + _guru_bar.y + (_angle == 90 ? 56 : 0);

    var _guru_bar_is_in_section = in_section_area(_room_index, _guru_bar_x, _guru_bar_y, CURRENT_ROOM.Section_ID, true);

    _angle = (_angle + irandom(360)) mod 360;

    var _floor_level = get_floor_level_id(_guru_bar_x, _guru_bar_y);
    var _floor_level_str = get_floor_level_string(_floor_level);

    var _guru_bar_inst = instance_create_layer(_guru_bar_x, _guru_bar_y, "Objs_" + _floor_level_str, obj_enemy_guru_bar, { floor_level: _floor_level,
      item_holding: noone,
      section_id: CURRENT_ROOM.Section_ID,
      room_index: _room_index,
      angle: _angle,
      gurus_destroyed: false });

    var _used_space_x1 = _guru_bar_x - 16;
    var _used_space_y1 = _guru_bar_y - 16;
    var _used_space_x2 = _guru_bar_x + 31;
    var _used_space_y2 = _guru_bar_y + 31;

    if (!used_space_conflict(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, USED_SPACE_TYPE.OBJ, _guru_bar_is_in_section)) {
      add_used_space(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, USED_SPACE_TYPE.OBJ, _guru_bar_is_in_section, _guru_bar_inst);
      break;
    } else {
      instance_destroy(_guru_bar_inst);
    }
  }

  ds_list_destroy(_guru_bar_list);

  global.level.max_guru_bars--;

  return true;
}

/// @function spawn_moving_spike_blocks(_room_index)
/// @desc Places moving spike blocks in a room.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @return {Bool} True if any were placed
function spawn_moving_spike_blocks(_room_index) {
  if (global.enemy_data[obj_enemy_moving_spike_block][$ "levels"][global.level.Index] == 0)
    return false;

  if (_room_index == global.level.room_index_entrance)
    return false;

  if (!chance_roll(CHANCE_SPAWN_MOVING_SPIKE_BLOCKS))
    return false;

  var _spike_array = CURRENT_ROOM.Template[$ "Sections"][CURRENT_ROOM.Section_ID][$ "MovingSpikeBlocks"];

  var _spikes_in_template = array_length(_spike_array);

  if (_spikes_in_template == 0)
    return false;

  var _spikes = irandom_range(1, _spikes_in_template);
  var _spike_list = ds_list_create_sequence_shuffled(0, _spikes_in_template - 1);

  for (var _spike_index = 0; _spike_index < _spikes; _spike_index++) {
    var _spike = _spike_array[_spike_list[| _spike_index]];

    var _spike_x = CURRENT_ROOM.x + _spike.x;
    var _spike_y = CURRENT_ROOM.y + _spike.y;
    var _spike_x2 = _spike_x + _spike.width - 1;
    var _spike_y2 = _spike_y + _spike.height - 1;

    var _spike_block_in_section = in_section_area(_room_index, _spike_x, _spike_y, CURRENT_ROOM.Section_ID, true);

    if (used_space_conflict(_room_index, _spike_x, _spike_y, _spike_x2, _spike_y2, USED_SPACE_TYPE.ENEMY, _spike_block_in_section))
      continue;

    var _floor_level = get_floor_level_id(_spike_x, _spike_y);
    var _floor_level_str = get_floor_level_string(_floor_level);

    var _spike_inst = instance_create_layer(_spike_x + 8, _spike_y + 8, "Objs_" + _floor_level_str, obj_enemy_moving_spike_block, { floor_level: _floor_level,
      item_holding: noone,
      section_id: CURRENT_ROOM.Section_ID,
      room_index: _room_index,
      W: _spike.width,
      H: _spike.height });

    add_used_space(_room_index, _spike_x, _spike_y, _spike_x2, _spike_y2, USED_SPACE_TYPE.ENEMY, _spike_block_in_section, _spike_inst);
  }

  ds_list_destroy(_spike_list);

  return true;
}

/// @function spawn_pots(_room_index, _in_section, _item_class)
/// @desc Places a group of pots in a room.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Bool} _in_section True to stay inside the room's active section
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @return {Bool} True if it was placed
function spawn_pots(_room_index, _in_section, _item_class) {
  var _pots_array = CURRENT_ROOM.Template[$ "Sections"][CURRENT_ROOM.Section_ID][$ "Pots"];

  var _pots_in_template = array_length(_pots_array);
  if (_pots_in_template == 0)
    return false;

  // Determine largest pot obj group width/height.
  global.pot_group_amount = irandom_range(2, 4);
  global.pot_spawned_group = false;

  var _success = false;

  var _pots_min = (CURRENT_ROOM.SizeIndex == ROOM_SIZE._1X1 ? 1 : 2);
  var _pots_max = (CURRENT_ROOM.SizeIndex == ROOM_SIZE._1X1 ? 3 : 4);

  var _spawned_pot;
  for (var _list_index = 0; _list_index < irandom_range(_pots_min, _pots_max); _list_index++) {
    switch (_item_class) {
      case ITEM_CLASS.KEY:
        _spawned_pot = spawn_obj(_room_index, SPECIAL_OBJ.POT, _in_section, -1, _item_class);
        if (_spawned_pot) {
          _item_class = -1;
        }
        break;

      case -1: // Any item
        var _group_in_section = flip_coin_bool();
        _spawned_pot = spawn_obj(_room_index, SPECIAL_OBJ.POT, _group_in_section, -1, RANDOM_ITEM);
        if (!_spawned_pot) { // If pot wasn't spawned, try other section
          _spawned_pot = spawn_obj(_room_index, SPECIAL_OBJ.POT, !_group_in_section, -1, RANDOM_ITEM);
        }
        break;

      case -2: // Floor switch, so make sure pot is spawned in section without an item
        _spawned_pot = spawn_obj(_room_index, SPECIAL_OBJ.POT, _in_section, -1, -1);
        break;
    }

    if (!_success && _spawned_pot)
      _success = true;
  }

  return _success;
}

/// @function spawn_obj(_room_index, _special_obj_type, _in_section, _unused_zone, _obj_contents, [_ignore_used_spaces])
/// @desc Places a special object at a free spot of the room's template.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Enum.SPECIAL_OBJ} _special_obj_type Object to place
/// @param {Bool} _in_section True to stay inside the room's active section
/// @param {Real} _unused_zone Index of the zone the object must be placed in, or -1 for anywhere
/// @param {Real} _obj_contents Contents of the object, or -1
/// @param {Bool} [_ignore_used_spaces] True to allow overlapping other objects
/// @return {Bool} True if it was placed
function spawn_obj(_room_index, _special_obj_type, _in_section, _unused_zone, _obj_contents, _ignore_used_spaces = false) {
  if (CURRENT_ROOM.Section_ID == 0)
    _in_section = false;

  var _success = false;

  var _template_types = array_length(global.special_obj_template_type[_special_obj_type]);
  var _template_type_order = ds_list_create_sequence(0, _template_types - 1);

  if (_special_obj_type != SPECIAL_OBJ.WARP && _special_obj_type != SPECIAL_OBJ.WARP_DEST) {
    // Warps should always try the warp template objs first before trying the crystal template objs. Everything else can try in a random order
    ds_list_shuffle(_template_type_order);
  }

  var _hidden_inst_point_x, _hidden_inst_point_y, _spawn_item, _obj_x, _pos_x, _pos_y, _treasure_items, _floor_level_str, _torch_lit, _obj_inst;
  for (var _template_type_index = 0; _template_type_index < _template_types; _template_type_index++) {
    var _template_type = global.special_obj_template_type[_special_obj_type][_template_type_order[| _template_type_index]];

    var _template_obj_array = CURRENT_ROOM.Template[$ "Sections"][CURRENT_ROOM.Section_ID][$ _template_type];

    var _template_obj_can_rotate = (ds_list_find_index(global.template_objs_that_can_rotate, _template_type) != -1);

    var _obj_count = array_length(_template_obj_array);

    var _obj_order = ds_list_create_sequence_shuffled(0, _obj_count - 1);

    for (var _obj_index = 0; _obj_index < _obj_count; _obj_index++) {
      var _obj = _template_obj_array[_obj_order[| _obj_index]];

      if (_template_obj_can_rotate && _obj[$ "rotation"] != 0)
        continue;

      var _obj_in_section = false;
      if (CURRENT_ROOM.Section_ID != 0) {
        _obj_in_section = in_section_area(_room_index, _obj.x, _obj.y, CURRENT_ROOM.Section_ID, false);
        if (_in_section && !_obj_in_section)
          continue;
        if (!_in_section && _obj_in_section)
          continue;
      }

      if (in_unused_zone(_room_index, _unused_zone, _obj) == OBJ_IN_UNUSED_ZONE.OUTSIDE)
        continue;

      var _obj_used = check_used_obj(_obj);
      if (_obj_used)
        continue;

      var _obj_x1 = CURRENT_ROOM.x + _obj.x;
      var _obj_y1 = CURRENT_ROOM.y + _obj.y;
      var _obj_w = _obj.width;
      var _obj_h = _obj.height;
      var _obj_tiles_w = _obj_w / 8;
      var _obj_tiles_h = _obj_h / 8;
      var _obj_properties = _obj[$ "properties"];

      // Perform obj transformation (SBShifts, rotations, etc)
      var _xywh_list = ds_list_create();
      ds_list_add(_xywh_list, _obj_x1, _obj_y1, _obj_w, _obj_h);
      transform_obj(_room_index, _obj, _xywh_list);
      _obj_x1 = _xywh_list[| 0];
      _obj_y1 = _xywh_list[| 1];
      _obj_w = _xywh_list[| 2];
      _obj_h = _xywh_list[| 3];
      ds_list_destroy(_xywh_list);

      _obj_x = _obj_x1;
      var _obj_y = _obj_y1;
      var _obj_x2 = _obj_x1 + _obj_w - 1;
      var _obj_y2 = _obj_y1 + _obj_h - 1;

      // If dest warp is touching a wall above, link will get stuck
      if (_special_obj_type == SPECIAL_OBJ.WARP_DEST) {
        if (collision_rectangle(_obj_x1, _obj_y1 - 8, _obj_x2, _obj_y1 - 1, obj_wall, false, true))
          continue;
      }

      var _door_dist = 16; // (SpecialObjType == SPECIAL_OBJ.WARP || SpecialObjType == SPECIAL_OBJ.WARP_DEST) ? 48 : 16; //keep warps away from doors

      var _check_doors_left = collision_rectangle(_obj_x1 - _door_dist, _obj_y1, _obj_x1, _obj_y2, obj_door, false, true);
      var _check_doors_right = collision_rectangle(_obj_x2, _obj_y1, _obj_x2 + _door_dist, _obj_y2, obj_door, false, true);
      var _check_doors_up = collision_rectangle(_obj_x1, _obj_y1 - _door_dist, _obj_x2, _obj_y1, obj_door, false, true);
      var _check_doors_down = collision_rectangle(_obj_x1, _obj_y2, _obj_x2, _obj_y2 + _door_dist, obj_door, false, true);

      if (_check_doors_left || _check_doors_right || _check_doors_up || _check_doors_down)
        continue;

      _spawn_item = false;

      var _used_space_x1 = _obj_x1;
      var _used_space_y1 = _obj_y1;
      var _used_space_x2 = _obj_x2;
      var _used_space_y2 = _obj_y2;

      var _loose_key = false;

      switch (_special_obj_type) {
        case SPECIAL_OBJ.POT:
          // Make sure hidden switch inst close to pot, otherwise it might reveal under Link and cause Link to glitch out with collision
          if (global.switch_add && CURRENT_ROOM.switch_inst.action == SWITCH_ACTION.REVEAL_HIDDEN_OBJ) {
            // Set the centre point for distance check, different obj indexes have different mask coordinates
            switch (CURRENT_ROOM.switch_inst.hidden_obj_inst.object_index) {
              default:
                _hidden_inst_point_x = CURRENT_ROOM.switch_inst.hidden_obj_inst.x;
                _hidden_inst_point_y = CURRENT_ROOM.switch_inst.hidden_obj_inst.y - 8;
                break;
              case obj_warp:
                _hidden_inst_point_x = CURRENT_ROOM.switch_inst.hidden_obj_inst.x + 8;
                _hidden_inst_point_y = CURRENT_ROOM.switch_inst.hidden_obj_inst.y + 8;
                break;
            }
            if (point_distance(_obj_x + (_obj_w / 2), _obj_y + (_obj_h / 2), _hidden_inst_point_x, _hidden_inst_point_y) < 48) {
              break;
            }
          }

          _spawn_item = !used_space_conflict(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, USED_SPACE_TYPE.OBJ, _obj_in_section);

          break;

        case SPECIAL_OBJ.TREASURE:
          _used_space_y2 += 16;

          _treasure_items = 1;
          if (_template_type == "PotTreasures") {
            // If there's a switch being added, this is the treasure being created.
            // So limit the PotTreasure obj to only 1 treasure, no extra treasures or pots should be created, otherwise button might appear under one of those extra pots.
            if (!global.switch_add || CURRENT_ROOM.switch_inst.action != SWITCH_ACTION.REVEAL_HIDDEN_OBJ)
              _treasure_items = irandom_range(1, _obj_tiles_w / 2);

            while (_treasure_items > 0) {
              var _items_w = _treasure_items * 16;
              _obj_x = _obj_x1 + ((_obj_w - _items_w) / 2);
              _used_space_x1 = _obj_x - 16;
              _used_space_x2 = _obj_x + _items_w + 15;

              _spawn_item = !used_space_conflict(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, USED_SPACE_TYPE.OBJ, _obj_in_section);
              if (_spawn_item)
                break;
              else
                _treasure_items--;
            }
          } else {
            if (_obj_contents == ITEM_CLASS.KEY && chance_roll(CHANCE_LOOSE_KEY) && !global.switch_add && CURRENT_ROOM.Section_ID == 0 && CURRENT_ROOM.template_class != ROOM_TEMPLATE_CLASS.STAIRS) {
              _loose_key = true;
              _used_space_x1 = _obj_x1 - 16;
              _used_space_y1 = _obj_y1 - 16;
              _used_space_x2 = _obj_x2 + 16;
              _used_space_y2 = _obj_y2 + 16;
              _spawn_item = !used_space_conflict(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, USED_SPACE_TYPE.OBJ, _obj_in_section);
            } else {
              _used_space_x1 -= 16;
              _used_space_x2 += 16;
              _spawn_item = !used_space_conflict(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, USED_SPACE_TYPE.OBJ, _obj_in_section) && !collision_rectangle(_used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, obj_wall, false, true);
            }
          }
          break;

        case SPECIAL_OBJ.TORCH:
          _torch_lit = false;

          // Make sure torches aren't too close to other torches
          var _torch_ok = true;
          with (obj_torch) {
            if (room_index == _room_index) {
              if (point_distance(x + 8, y + 8, _obj_x1 + 8, _obj_y2 + 8) < 88) {
                _torch_ok = false;
                break;
              }
            }
          }
          if (_torch_ok) {
            // If no switch is needed, and lighting in Room is true, then some torches are lit

            if (!global.switch_add) {
              _torch_lit = CURRENT_ROOM.Lighting == 1.0 ? chance_roll(CHANCE_TORCHES_LIT) : true;
            }

            if (!_torch_lit) {
              _used_space_x1 = _obj_x1 - 16;
              _used_space_y1 = _obj_y1 - 16;
              _used_space_x2 = _obj_x2 + 16;
              _used_space_y2 = _obj_y2 + 16;
            }

            _spawn_item = !used_space_conflict(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, USED_SPACE_TYPE.OBJ, _obj_in_section);
          }
          break;

        case SPECIAL_OBJ.CRYSTAL:
        case SPECIAL_OBJ.WARP:
          _used_space_x1 = _obj_x1 - 16;
          _used_space_y1 = _obj_y1 - 16;
          _used_space_x2 = _obj_x2 + 16;
          _used_space_y2 = _obj_y2 + 16;
          _spawn_item = !used_space_conflict(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, USED_SPACE_TYPE.OBJ, _obj_in_section);
          break;

        case SPECIAL_OBJ.STAR:
          _used_space_x1 = _obj_x1 - 16;
          _used_space_y1 = _obj_y1 - 16;
          _used_space_x2 = _obj_x2 + 16;
          _used_space_y2 = _obj_y2 + 16;
          _spawn_item = !used_space_conflict(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, USED_SPACE_TYPE.IGNORE_ENEMY, _obj_in_section);
          break;

        case SPECIAL_OBJ.WARP_DEST:
          _used_space_x1 = _obj_x1 - 24;
          _used_space_y1 = _obj_y1 - 24;
          _used_space_x2 = _obj_x2 + 24;
          _used_space_y2 = _obj_y2 + 24;
          _spawn_item = !used_space_conflict(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, USED_SPACE_TYPE.OBJ, _obj_in_section);
          break;

        case SPECIAL_OBJ.DEAD_GUY:
          // If Deadguy is leaning against a hole or SB, then don't spawn. The PotTreasures in the templates should have these properties set
          if (get_property_value(_obj_properties, "NoDeadGuy") != -1 || CURRENT_ROOM.Section_ID > 0) {
            break;
          }

          if (collision_rectangle(_obj_x1, _obj_y2, _obj_x2, _obj_y2 + 32, obj_wall, false, true))
            break;

          // HeartGuy would be sitting in the middle of the PotTreasure Combo
          _obj_x = _obj_x1 + (_obj_w / 2) - 8; // ObjW is the width of the PotTreasure
          _obj_w = 26;

          _used_space_x1 = _obj_x;
          _used_space_y1 = _obj_y;
          _used_space_x2 = _obj_x + _obj_w - 1;
          _used_space_y2 = _obj_y2 + 16;

          _spawn_item = !used_space_conflict(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, USED_SPACE_TYPE.OBJ, _obj_in_section);

          break;

        case SPECIAL_OBJ.HEART_GUY:
          if (collision_rectangle(_obj_x1, _obj_y2, _obj_x2, _obj_y2 + 32, obj_wall, false, true))
            break;

          // HeartGuy would be sitting in the middle of the PotTreasure Combo
          _obj_x = _obj_x1 + (_obj_w / 2) - 8; // ObjW is the width of the PotTreasure
          _obj_w = 16; // Set it to the new ObjW of 16, width of HeartGuy

          _used_space_x1 = _obj_x;
          _used_space_y1 = _obj_y;
          _used_space_x2 = _obj_x + _obj_w - 1;
          _used_space_y2 = _obj_y2 + 16;

          _spawn_item = !used_space_conflict(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, USED_SPACE_TYPE.OBJ, _obj_in_section);
          break;
      }

      if (_spawn_item) {
        var _floor_level = get_floor_level_id(_obj_x, _obj_y);
        _floor_level_str = get_floor_level_string(_floor_level);

        var _used_space_type = USED_SPACE_TYPE.OBJ;

        ds_list_add(global.used_objs, _obj);

        switch (_special_obj_type) {
          case SPECIAL_OBJ.POT:
            _obj_tiles_w = min(_obj_tiles_w / 2, global.pot_group_amount);
            _obj_tiles_h = min(_obj_tiles_h / 2, global.pot_group_amount);

            // Starting corner determines which pot is the starting pot which expands away from as more pots are added
            var _spawn_dir = get_property_value(_obj_properties, "SpawnDir");

            if (_spawn_dir == -1 || _spawn_dir == "") {
              _spawn_dir = "R";
              _obj_tiles_w = 1;
              _obj_tiles_h = 1;
            } else if (_spawn_dir == "Any") {
              if (_obj_tiles_w > _obj_tiles_h) {
                _spawn_dir = choose("R", "L");
              } else if (_obj_tiles_h > _obj_tiles_w) {
                _spawn_dir = choose("U", "D");
              } else {}
            } else if (_spawn_dir == "Full") {
              if (global.pot_spawned_group) {
                continue;
              } else {
                _obj_tiles_w = _obj_w / 16;
                _obj_tiles_h = _obj_h / 16;
              }
            }

            if (global.pot_spawned_group || (chance_roll(CHANCE_POT_IS_SINGLE) && _spawn_dir != "Full")) {
              _obj_tiles_w = 1;
              _obj_tiles_h = 1;
            }

            if (!global.pot_spawned_group && (_obj_tiles_w > 1 || _obj_tiles_h > 1) && !chance_roll(CHANCE_POT_ALLOW_ANOTHER_GROUP)) {
              global.pot_spawned_group = true;
            }

            var _pot_contents = _obj_contents;

            var _fill_with_simple_items = chance_roll(CHANCE_POT_FILL_WITH_SIMPLE_ITEMS);
            var _fill_item = probs_random_item_class_pot(true, true);

            for (var _pot_y = 0; _pot_y < _obj_tiles_h; _pot_y++) {
              for (var _pot_x = 0; _pot_x < _obj_tiles_w; _pot_x++) {
                if (_obj_contents == RANDOM_ITEM)
                  _pot_contents = _fill_with_simple_items ? _fill_item : probs_random_item_class_pot(false, false);

                switch (_spawn_dir) {
                  case "R":
                  case "D":
                  case "Full":
                    _pos_x = _obj_x + (_pot_x * 16);
                    _pos_y = _obj_y + (_pot_y * 16);
                    break;

                  case "L":
                  case "U":
                    _pos_x = _obj_x + _obj_w - 16 - (_pot_x * 16);
                    _pos_y = _obj_y + _obj_h - 16 - (_pot_y * 16);
                    break;
                }

                _obj_inst = pot_create(_room_index, _pos_x, _pos_y, _pot_contents, _in_section);

                _obj_contents = RANDOM_ITEM;
              }
            }

            switch (_spawn_dir) {
              case "R":
              case "D":
              case "Full":
                _used_space_x1 = _obj_x;
                _used_space_y1 = _obj_y;
                _used_space_x2 = _obj_x + (_obj_tiles_w * 16) - 1;
                _used_space_y2 = _obj_y + (_obj_tiles_h * 16) - 1;
                break;

              case "L":
              case "U":
                _used_space_x1 = _obj_x + _obj_w - (_obj_tiles_w * 16);
                _used_space_y1 = _obj_y + _obj_h - (_obj_tiles_h * 16);
                _used_space_x2 = _used_space_x1 + (_obj_tiles_w * 16) - 1;
                _used_space_y2 = _used_space_y1 + (_obj_tiles_h * 16) - 1;
                break;
            }

            break;

          case SPECIAL_OBJ.TREASURE:
            if (_treasure_items > 1) {
              spawn_treasure_row(_room_index, _obj_x, _obj_y, _in_section, _obj_contents, _treasure_items);
            } else {
              if (_loose_key) {
                _floor_level_str = get_floor_level_string(_obj_x, _obj_y);
                instance_create_layer(_obj_x + 8, _obj_y + 16, "Objs_" + _floor_level_str, obj_item_key);
              } else {
                _obj_inst = treasure_create(_room_index, _obj_x, _obj_y, _obj_contents, true,, _in_section);
              }
            }
            break;

          case SPECIAL_OBJ.CRYSTAL:
            _obj_inst = crystal_create(_room_index, _obj_x, _obj_y);
            break;

          case SPECIAL_OBJ.HEART_GUY:
            instance_create_layer(_obj_x + (_obj_w / 2), _obj_y + 16, "Objs_" + _floor_level_str, obj_heart_guy, { Type: choose(1, 2) });
            break;

          case SPECIAL_OBJ.DEAD_GUY:
            if (chance_roll(CHANCE_DEAD_GUY_IS_HUNGRY_GUY) && !global.challenges[CHALLENGES.NO_FOOD]) {
              instance_create_layer(_obj_x + (_obj_w / 2), _obj_y + 16, "ObjsDoors_" + _floor_level_str, obj_hungry_guy);
            } else {
              instance_create_layer(_obj_x + (_obj_w / 2), _obj_y + 16, "ObjsDoors_" + _floor_level_str, obj_dead_guy);
            }
            break;

          case SPECIAL_OBJ.TORCH:
            var _inst = instance_create_layer(_obj_x, _obj_y, "ObjsDoors_" + _floor_level_str, obj_torch, { room_index: _room_index, lit: _torch_lit });
            _inst.group_index = global.torch_group_index;

            if (global.switch_add) {
              _inst.action = CURRENT_ROOM.switch_inst.action;
              _inst.hidden_obj_inst = CURRENT_ROOM.switch_inst.hidden_obj_inst;
              _inst.is_switch = true;
            }
            break;

          case SPECIAL_OBJ.WARP:
            _obj_inst = warp_create(_room_index, _obj_x, _obj_y, _floor_level);
            break;

          case SPECIAL_OBJ.WARP_DEST:
            draw_tile_block(get_floor_level_tmid("Tiles_Water", _obj_x, _obj_y), _obj_x, _obj_y, 9, 0, 2, 2);
            CURRENT_ROOM.warp_dest_x = _obj_x + 8;
            CURRENT_ROOM.warp_dest_y = _obj_y + 8;
            break;

          case SPECIAL_OBJ.STAR:
            global.spawned_star_inst = instance_create_layer(_obj_x + (_obj_w / 2), _obj_y + 16, "Objs_" + _floor_level_str, obj_item_star, { from: ITEM_FROM.ANYWHERE });
            break;
        }

        add_used_space(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, _used_space_type, _obj_in_section);

        _success = true;
        break;
      }

      if (_success)
        break;
    }
    ds_list_destroy(_obj_order);
    if (_success)
      break;
  }

  if (_success && _unused_zone != -1)
    CURRENT_ROOM.unused_zone = -1;

  ds_list_destroy(_template_type_order);

  return _success;
}

/// @function spawn_treasure_row(_room_index, _x, _y, _in_section, _main_item_class, _items)
/// @desc Places a row of treasures and pots around a main treasure.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Bool} _in_section True to stay inside the room's active section
/// @param {Enum.ITEM_CLASS} _main_item_class Contents of the main treasure
/// @param {Real} _items Number of objects in the row
/// @return {Bool} True if it was placed
function spawn_treasure_row(_room_index, _x, _y, _in_section, _main_item_class, _items) {
  // Spawns a row of treasure/pots Items-wide

  // p = pot item 1, P = pot item 2, t = bonus treasure, * = main treasure
  var _patterns = ds_list_create();
  switch (_items) {
    case 1:
      ds_list_add(_patterns, "*");
      break;

    case 2:
      ds_list_add(_patterns, "*p", "*p", "p*", "p*", "*t", "t*");
      break;
    case 3:
      ds_list_add(_patterns, "p*p", "p*p", "p*p", "p*P", "p*P", "*pt", "tp*", "t*t");
      break;

    case 4:
      ds_list_add(_patterns, "p*tp", "p*tP", "pt*p", "pt*P", "*ppt", "tpp*", "tpP*", "*pPt", "t*tt", "tt*t");
      break;

    case 5:
      ds_list_add(_patterns, "pp*pp", "pp*pp", "pp*PP", "pP*Pp", "ptp*p", "P*ptP", "tp*pt", "pt*tp", "tp*pt", "pt*tp", "tt*tt");
      break;

    default:
      return false;
  }

  var _pattern = _patterns[| irandom(ds_list_size(_patterns) - 1)];

  pot_contents1 = probs_random_item_class_pot(true);
  pot_contents2 = probs_random_item_class_pot(true);

  var _treasure_inst;
  for (var _str_index = 0; _str_index < _items; _str_index++) {
    var _item_code = string_copy(_pattern, _str_index + 1, 1);
    var _item_x = _x + (_str_index * 16);

    // If there's no main obj, replace the T with t or P
    if (_item_code == "*" && _main_item_class == -1)
      _item_code = choose("p", "P", "t");

    switch (_item_code) {
      case "*": // Main treasure
        _treasure_inst = treasure_create(_room_index, _item_x, _y, _main_item_class, true,, _in_section);
        break;

      case "t": // Bonus treasure
        _treasure_inst = treasure_create(_room_index, _item_x, _y, RANDOM_ITEM, true,, _in_section);
        break;

      case "p": // Pot 1
        pot_create(_room_index, _item_x, _y, pot_contents1, _in_section);
        break;

      case "P": // Pot 2
        pot_create(_room_index, _item_x, _y, pot_contents2, _in_section);
        break;
    }
  }

  add_used_space(_room_index, _x - 16, _y, _x + (_items * 16) + 15, _y + 31, USED_SPACE_TYPE.OBJ, _in_section);

  ds_list_destroy(_patterns);

  return true;
}

/// @function spawn_kinstone(_room_index, _unused_zone)
/// @desc Places a kinstone and hides its piece in a room.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _unused_zone Index of the zone the object must be placed in, or -1 for anywhere
/// @return {Bool} True if it was placed
function spawn_kinstone(_room_index, _unused_zone) {
  if (global.level.Index == DUNGEON_LEVEL.CASTLE)
    return false;

  if (obstacle_class_check(_room_index, ROOM_OBSTACLE_CLASS.MOVING_FLOORS) || global.spawned_rolling_spikes || global.spawned_moving_spike_blocks)
    return false;

  if (CURRENT_ROOM.special_object == SPECIAL_DUNGEON_OBJ.ENEMY_TRAP && CURRENT_ROOM.SizeIndex == ROOM_SIZE._1X1 && CURRENT_ROOM.lower_doors)
    return false; // Allow more space for trap enemies

  if (!chance_roll(CHANCE_SPAWN_KINSTONE_MONUMENT))
    return false;

  var _kinstone_array = CURRENT_ROOM.Template[$ "Sections"][CURRENT_ROOM.Section_ID][$ "Kinstones"];
  var _kinstones = array_length(_kinstone_array);

  if (_kinstones == 0)
    return false;

  // Make a list of all monument indexes (0-n), then shuffle that list so we can pick them at random
  var _kinstone_index_list = ds_list_create();
  for (var _kinstone_index = 0; _kinstone_index < _kinstones; _kinstone_index++) {
    ds_list_add(_kinstone_index_list, _kinstone_index);
  }
  ds_list_shuffle(_kinstone_index_list);

  var _rod_charger = !global.level.rod_charger ? chance_roll(CHANCE_SPAWN_ROD_CHARGER) : false;

  var _kinstone_ok, _kinstone_x, _kinstone_y, _kinstone, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, _kinstone_in_section;
  for (var _kinstone_index = 0; _kinstone_index < ds_list_size(_kinstone_index_list); _kinstone_index++) {
    _kinstone_ok = true;

    _kinstone = _kinstone_array[_kinstone_index_list[| _kinstone_index]];

    _kinstone_x = CURRENT_ROOM.x + _kinstone.x;
    _kinstone_y = CURRENT_ROOM.y + _kinstone.y;
    var _kinstone_x2 = _kinstone_x + 31;
    var _kinstone_y2 = _kinstone_y + 31;

    _kinstone_in_section = in_section_area(_room_index, _kinstone_x, _kinstone_y, CURRENT_ROOM.Section_ID, true);

    // Apply transformations if any
    var _xywh_list = ds_list_create();
    ds_list_add(_xywh_list, _kinstone_x, _kinstone_y, 32, 32);
    transform_obj(_room_index, _kinstone, _xywh_list);
    _kinstone_x = _xywh_list[| 0];
    _kinstone_y = _xywh_list[| 1];
    ds_list_destroy(_xywh_list);

    if (in_unused_zone(_room_index, _unused_zone, _kinstone) == OBJ_IN_UNUSED_ZONE.OUTSIDE) {
      _kinstone_ok = false;
      continue;
    }

    // Check if on top of path carpets
    if (global.spawned_carpet_style == CARPET_STYLE.PATH) {
      var _tmid = get_floor_level_tmid("Tiles_Floor", _kinstone_x, _kinstone_y);
      if (corners_on_carpet(_tmid, _kinstone_x, _kinstone_y, _kinstone_x2, _kinstone_y2) > 1) {
        _kinstone_ok = false;
        continue;
      }
    }

    // Check for walls above and below the kinstone. There should be enough space at the bottom to put the treasure and for Link above it
    if (collision_rectangle(_kinstone_x - 16, _kinstone_y - 16, _kinstone_x + 47, _kinstone_y + 63, obj_wall, false, true)) {
      _kinstone_ok = false;
      continue;
    }

    // Check for doors
    // Top
    if (collision_rectangle(_kinstone_x, _kinstone_y - 32, _kinstone_x2, _kinstone_y, obj_door, false, true)) {
      _kinstone_ok = false;
      continue;
    }
    // Bottom
    if (collision_rectangle(_kinstone_x, _kinstone_y2 + 1, _kinstone_x2, _kinstone_y2 + 32, obj_door, false, true)) {
      _kinstone_ok = false;
      continue;
    }
    // Left
    if (collision_rectangle(_kinstone_x - 32, _kinstone_y, _kinstone_x, _kinstone_y2, obj_door, false, true)) {
      _kinstone_ok = false;
      continue;
    }
    // Right
    if (collision_rectangle(_kinstone_x2 + 1, _kinstone_y, _kinstone_x2 + 32, _kinstone_y2, obj_door, false, true)) {
      _kinstone_ok = false;
      continue;
    }

    _used_space_x1 = _kinstone_x - 16;
    _used_space_y1 = _kinstone_y - 16;
    _used_space_x2 = _kinstone_x2 + 16;
    _used_space_y2 = _kinstone_y2 + (_rod_charger ? 16 : 32); // Extra space for the treasures below, no need ofr that space if it's a rod charger

    if (used_space_conflict(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, USED_SPACE_TYPE.OBJ, _kinstone_in_section)) {
      _kinstone_ok = false;
      continue;
    }

    if (_kinstone_ok)
      break;
  }

  var _inst;
  if (_kinstone_ok) {
    // Apply transformations if any
    var _xywh_list = ds_list_create();
    ds_list_add(_xywh_list, _kinstone_x, _kinstone_y, 32, 32);
    transform_obj(_room_index, _kinstone, _xywh_list);
    _kinstone_x = _xywh_list[| 0];
    _kinstone_y = _xywh_list[| 1];
    ds_list_destroy(_xywh_list);

    var _floor_level = get_floor_level_id(_kinstone_x, _kinstone_y);
    var _floor_level_str = get_floor_level_string(_floor_level);
    var _tmid_walls = layer_tilemap_get_id(layer_get_id("Tiles_Walls_" + _floor_level_str));
    var _tmid_water = layer_tilemap_get_id(layer_get_id("Tiles_Water_" + _floor_level_str));

    draw_tile_block(_tmid_walls, _kinstone_x, _kinstone_y, 32 + (_rod_charger ? 4 : 0), 0, 4, 4);

    // Clear any water tiles on the platform area
    clear_tile_block(_tmid_water, _kinstone_x + 8, _kinstone_y, 2, 1);

    wall_obj_create("Objs_" + _floor_level_str, _kinstone_x, _kinstone_y, 1, 4);
    wall_obj_create("Objs_" + _floor_level_str, _kinstone_x + 8, _kinstone_y + 8, 2, 3);
    wall_obj_create("Objs_" + _floor_level_str, _kinstone_x + 24, _kinstone_y, 1, 4);
    var _wall_inst = wall_obj_create("Objs_" + _floor_level_str, _kinstone_x + 8, _kinstone_y, 2, 1);
    _wall_inst.block_link = false;

    if (_rod_charger) {
      _inst = instance_create_layer(_kinstone_x + 16, _kinstone_y + 14, "ObjsHigher_" + _floor_level_str, obj_rod_charger, { room_index: _room_index });
      sign_create(_kinstone_x + 16, _kinstone_y + 32, text_get(global.rod_charger_sign_text), true);
      global.level.rod_charger = true;
    } else {
      _inst = instance_create_layer(_kinstone_x + 16, _kinstone_y + 14, "ObjsHigher_" + _floor_level_str, obj_item_kinstone_main, { Index: kinstone_pick_index(), room_index: _room_index });
      sign_create(_kinstone_x + 16, _kinstone_y + 32, text_get(global.kinstone_sign_text), true);
    }

    add_used_space(_room_index, _used_space_x1, _used_space_y1, _used_space_x2, _used_space_y2, USED_SPACE_TYPE.OBJ, _kinstone_in_section);

    // Add kinstone to large map items so we can draw the icon if Link has a compass
    ds_list_add(global.large_map_items, _inst);

    if (_unused_zone != -1)
      CURRENT_ROOM.unused_zone = -1;
  }

  ds_list_destroy(_kinstone_index_list);

  return _kinstone_ok;
}

/// @function spawn_jail(_room_index, _unused_zone_index)
/// @desc Places a jail cell in a room.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _unused_zone_index Index of the zone the jail must be in, or -1 for anywhere
/// @return {Bool} True if it was placed
function spawn_jail(_room_index, _unused_zone_index) {
  var _jail_array = CURRENT_ROOM.Template[$ "Sections"][CURRENT_ROOM.Section_ID][$ "Jails"];
  var _jails = array_length(_jail_array);

  if (_jails == 0)
    return false;

  // Make a list of all jail indexes (0-n), then shuffle that list so we can pick them at random

  //************************************************************
  // to-do: in_zone not being checked
  //************************************************************
  var _jail_index_list = ds_list_create_sequence_shuffled(0, _jails - 1);

  var _jail_ok = false;
  var _door_count;
  for (var _jail_index = 0; _jail_index < _jails; _jail_index++) {
    var _jail = _jail_array[_jail_index_list[| _jail_index]];

    if (_jail[$ "rotation"] != 0)
      continue;

    var _jail_x = CURRENT_ROOM.x + _jail.x;
    var _jail_y = CURRENT_ROOM.y + _jail.y;
    var _jail_x2 = _jail_x + _jail.width - 1;
    var _jail_y2 = _jail_y + _jail.height - 1;
    var _jail_tile_w = _jail.width / 8;
    var _jail_tile_h = _jail.height / 8;

    var _properties = _jail[$ "properties"];
    var _prisoner_allowed = get_property_value(_properties, "NoPrisoner") == -1;

    // Tile widths for each side of entrance including half of entrance width
    var _tiles_w_left_side = floor(_jail_tile_w / 2);
    var _right_side_x = _jail_x + (_tiles_w_left_side * 8);

    // Check for doors on the side
    if (collision_rectangle(_jail_x, _jail_y, _jail_x2, _jail_y2, obj_door, false, true))
      continue;

    _jail_ok = true;

    // Check if there's a door above. If so, and if it's locked, make door unlocked and add lock to jail.
    // If there's no doors, make jail a full jail with prisoner

    var _found_locked_door = false;

    var _door_list = ds_list_create();
    var _door_check_wide = get_property_value(_properties, "DoorCheckWide") != -1;

    if (_door_check_wide) {
      // If this property is set, check the width of the room instead the width of the jail
      var _x1 = CURRENT_ROOM.x + 16;
      var _y1 = CURRENT_ROOM.y + 16;
      var _x2 = _x1 + CURRENT_ROOM.width - 17;
      _door_count = collision_rectangle_list(_x1, _y1, _x2, _jail_y, obj_door, false, true, _door_list, false);
    } else {
      _door_count = collision_rectangle_list(_jail_x, CURRENT_ROOM.y + 16, _jail_x2, _jail_y, obj_door, false, true, _door_list, false);
    }

    if (_door_count == 1 && CURRENT_ROOM.Section_ID == 0) { // Only allow locked jails with key block that have only 1 door above. Otherwise it might block the path to other doors
      var _door_inst = _door_list[| 0];
      if (_door_inst.Status == DOOR_STATUS.LOCKED) {
        // Found a door above the jail that is locked, make it unlocked
        _door_inst.Status = DOOR_STATUS.OPEN;
        // If the locked door exists in the map items list, then delete it
        var i = ds_list_find_index(global.large_map_items, _door_inst);
        if (i != -1)
          ds_list_delete(global.large_map_items, i);

        _found_locked_door = true;
      }
    }

    var _jail_type = (_door_count == 0 && _prisoner_allowed ? JAIL_TYPE.PRISONER : (_found_locked_door ? JAIL_TYPE.LOCKED : JAIL_TYPE.OPEN));

    dungeon_draw_jail(_room_index, _jail_x, _jail_y, _jail_tile_w, _jail_tile_h, _jail_type);

    ds_list_destroy(_door_list);

    // fix: *********************************************
    // Zone isn't being checked. Should be if in same zone as UnusedZoneIndex, then Room.unused_zone = -1;
    if (_unused_zone_index != -1)
      CURRENT_ROOM.unused_zone = -1;
  }

  ds_list_destroy(_jail_index_list);

  return _jail_ok;
}

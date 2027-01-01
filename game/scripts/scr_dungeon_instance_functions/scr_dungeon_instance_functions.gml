// Feather disable GM2064

/// @function dungeon_clear()
/// @desc Clears the tilemaps and destroys everything from the previous level.
/// @self Id.Instance
function dungeon_clear() {
  for (var i = 0; i < array_length(global.tmid); i++) {
    tilemap_clear(global.tmid[i], 0);
  }

  // Destroy items from previous dungeon.
  with (obj_enemy)
    instance_destroy(id);
  with (obj_item)
    instance_destroy(id);
  with (obj_projectile)
    instance_destroy(id);
  with (obj_pickup_obj)
    instance_destroy(id);
  with (obj_switch)
    instance_destroy(id);
  with (obj_switch_block)
    instance_destroy(id);
  with (obj_wall_light)
    instance_destroy(id);
  with (obj_lamp_flame)
    instance_destroy(id);
  with (obj_door)
    instance_destroy(id);
  with (obj_sign)
    instance_destroy(id);
  with (obj_effects)
    instance_destroy(id);
  with (obj_moving_floor)
    instance_destroy(id);
  with (obj_wall)
    instance_destroy(id);
  with (obj_curtain)
    instance_destroy(id);
  with (obj_shop)
    instance_destroy(id);
  with (obj_heart_guy)
    instance_destroy(id);
  with (obj_arcades)
    instance_destroy(id);
  with (obj_pool_table)
    instance_destroy(id);
  with (obj_pop_machine)
    instance_destroy(id);
  with (obj_claw_machine)
    instance_destroy(id);
  with (obj_boss_armos_c)
    instance_destroy(id);
  with (obj_boss_lanmola_c)
    instance_destroy(id);
  with (obj_boss_lanmola_dirt1)
    instance_destroy(id);
  with (obj_boss_lanmola_dirt2)
    instance_destroy(id);
  with (obj_boss_lanmola_dirt_splash)
    instance_destroy(id);
  with (obj_boss_heart_crystal)
    instance_destroy(id);
  with (obj_final_boss_gate)
    instance_destroy(id);
  with (obj_starfield)
    instance_destroy(id);
  with (obj_aghanim_end)
    instance_destroy(id);
  with (obj_crystal_end)
    instance_destroy(id);
  with (obj_item_kinstone_main)
    instance_destroy(id);
  with (obj_rod_charger)
    instance_destroy(id);
  with (obj_warp)
    instance_destroy(id);
  with (obj_cursed)
    instance_destroy(id);
  with (obj_dead_hungry_guy)
    instance_destroy(id);
  with (obj_map)
    instance_destroy(id);
  with (obj_cape)
    instance_destroy(id);
  with (obj_inventory)
    instance_destroy(id);
  with (obj_prisoner)
    instance_destroy(id);
  with (obj_treasure_large)
    instance_destroy(id);
  with (obj_fairy_health)
    instance_destroy(id);
  with (obj_fairy_queen)
    instance_destroy(id);
  with (obj_house_door)
    instance_destroy(id);
  with (obj_castle_wall_door)
    instance_destroy(id);
  with (obj_waterfall)
    instance_destroy(id);
  with (obj_npc)
    instance_destroy(id);
  with (obj_npc_old_lady)
    instance_destroy(id);
  with (obj_chess_board)
    instance_destroy(id);
  with (obj_book)
    instance_destroy(id);
  with (obj_enemy_guru_bar)
    instance_destroy(id);
  with (obj_enemy_guru)
    instance_destroy(id);
  with (obj_link_death)
    instance_destroy(id);
  with (obj_link_revive)
    instance_destroy(id);
  with (obj_enemy_trap)
    instance_destroy(id);
  with (obj_gem_pond_water)
    instance_destroy(id);
  with (obj_zora)
    instance_destroy(id);
  with (obj_mine_cart)
    instance_destroy(id);
  with (obj_mine_cart_dir_switch)
    instance_destroy(id);
  with (obj_mine_cart_action)
    instance_destroy(id);
  with (obj_coal)
    instance_destroy(id);
  with (obj_coal_light)
    instance_destroy(id);
  with (obj_dwarf_worker)
    instance_destroy(id);
  with (obj_gem_rock)
    instance_destroy(id);
  with (obj_draw_bridge_area)
    instance_destroy(id);
  with (obj_store_sign)
    instance_destroy(id);
  with (obj_save_tent)
    instance_destroy(id);
  with (obj_save_tent_fire)
    instance_destroy(id);
  with (obj_tomb_skeleton)
    instance_destroy(id);
  with (obj_leaf_inside)
    instance_destroy(id);
  with (obj_simon_frogs)
    instance_destroy(id);

  inventory_delete_item_class(ITEM_CLASS.MAP);
  inventory_delete_item_class(ITEM_CLASS.COMPASS);
  obj_hud.draw_map = false;
  obj_hud.draw_compass = false;

  ds_grid_resize(global.non_duplicatable_items_that_exist, 2, 0);

  map_clear();

  reset_unused_prisoner_list();
  reset_unused_shop_keeper_list();

  global.torch_group_index = 0; // When adding torches to Rooms, set them all to the same group index, and increment this index for each Room. This way when checking to see if all torches are lit in the same Room, we can check only those that have the same group index
  global.link_dead = false;
  dungeon_destroy_level();

  gc_collect();
}

/// @function dungeon_init_level(_level_index)
/// @desc Builds a whole level: rooms, doors, tiles, objects and enemies.
/// @self Id.Instance
/// @param {Enum.DUNGEON_LEVEL} _level_index Dungeon level to use
function dungeon_init_level(_level_index) {
  dungeon_clear();

  global.level = new dungeon_create_struct_level(_level_index);

  // Init Room data

  // Keep track of which boss room is highest, that's the room to use
  var _lowest_boss_room_grid_y = 7;

  dungeon_init_rooms(_lowest_boss_room_grid_y);

  dungeon_init_secret_rooms();

  global.carpet_tile_base = get_tile_id(111, LEVEL_TILES_Y + 2);
  global.carpet_tile_trim = get_tile_id(110, LEVEL_TILES_Y + 4);

  // Add 0 to Rooms-1 to list, then shuffle. Pick Rooms from the list instead of doing them sequencially.
  // This prevents things like shops to be bunched up in Rooms by the entrance, it spreads them out

  var _shuffled_room_indexes_list = ds_list_create_sequence_shuffled(0, global.level.room_count - 1);

  for (var _room_list_index = 0; _room_list_index < global.level.room_count; _room_list_index++) {
    var _room_index = _shuffled_room_indexes_list[| _room_list_index];

    // Check if this room's template is a boss room. There may be  up to 3 possible boss rooms, any that don't have the door at pos 6 or 12 should be ignored since those should not be used based on dungeon rotation
    if (template_check(_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.BOSS)) {
      if (!global.level.is_boss_level)
        continue;

      if (_room_index != global.level.room_index_boss)
        continue;
    }

    global.spawned_blocks = false;

    CURRENT_ROOM.Template = room_templates_pick(_room_index);

    if (CURRENT_ROOM.Template == -1) {
      if (DEBUG) {
        error_report("Room index " + string(_room_index) + " doesn't have a suitable template for dungeon index " + string(global.level.dungeon_template_index) + "  with transformation " + transformation_str(global.level.transformation), true);
      } else {
        error_report(text_get("message.level_error"), true);
      }
      exit;
    }

    map_generate_room_sprite(_room_index);

    CURRENT_ROOM.template_name = CURRENT_ROOM.Template[$ "name"];
    CURRENT_ROOM.Lighting = lighting_get_room_status(_room_index);
    lighting_set_min_brightness(CURRENT_ROOM);

    var _room_template_properties = CURRENT_ROOM.Template[$ "properties"];

    dungeon_set_room_song(_room_index, _room_template_properties);

    dungeon_draw_floors(_room_index);

    dungeon_draw_walls(_room_index);

    if (global.level.Index != DUNGEON_LEVEL.START && !template_check(_room_index, ROOM_TEMPLATE_CLASS.VILLAGE, ROOM_TEMPLATE_CLASS_VILLAGE.MAIN) && global.level.Index != DUNGEON_LEVEL.AGHANIM2) {
      dungeon_draw_ceiling(get_tile_id(8, LEVEL_TILES_Y + 2), CURRENT_ROOM.tile_x, CURRENT_ROOM.tile_y, CURRENT_ROOM.tile_x, CURRENT_ROOM.tile_y, CURRENT_ROOM.tile_x + CURRENT_ROOM.tile_w, CURRENT_ROOM.tile_y + CURRENT_ROOM.tile_h);
    }

    dungeon_draw_extra_ceilings(_room_index);

    dungeon_create_doors(_room_index);

    dungeon_draw_carpets(_room_index);
    dungeon_draw_carpets_full(_room_index);

    dungeon_draw_pit(_room_index);

    dungeon_draw_holes(_room_index);

    global.spawned_water = false;
    dungeon_draw_water(_room_index);

    dungeon_draw_stairs(_room_index);

    global.spawned_moving_floors = false;
    dungeon_draw_floor_objs(_room_index);

    global.switch_add = false;
    global.switch_spawned = false;

    dungeon_draw_special_objs_forced(_room_index);

    if (DEBUG) {
      spawn_boss(_room_index);
    } else {
      spawn_boss(_room_index);
    }

    var _spawned_special_obs = dungeon_draw_special_objs(_room_index);

    if (!DEBUG && !_spawned_special_obs) {
      // Important special objects couldn't spawn, so clear room and try another template

      _room_list_index = dungeon_clear_room(_room_index, _room_list_index);

      CURRENT_ROOM.used_space = [];
      delete CURRENT_ROOM.room_template;

      continue;
    }

    if (DEBUG) {
      if (!_spawned_special_obs) {
        error_report("No suitable room template for special objs for dungeon index " + string(global.level.dungeon_template_index) + ", Room index " + string(_room_index) + ", template id " + string(CURRENT_ROOM.Template[$ "id"]), true);
        exit;
      }
    }

    dungeon_draw_wall_decor(_room_index);

    dungeon_init_final_level(_room_index);
  }

  map_init();

  dungeon_init_doors();

  ds_list_destroy(_shuffled_room_indexes_list);

  link_set_starting_pos();

  switch (global.level.Index) {
    case DUNGEON_LEVEL.START:
      var _inst = instance_create_layer(-100, -100, "System", obj_intro);
      break;

    case DUNGEON_LEVEL.CASTLE:
      global.rain_is_cut = false;
      if (sound_is_playing(global.rain_sound)) {
        sound_set_gain(global.rain_sound, RAIN_GAIN_INSIDE, 200);
      }
      global.stats_to_add[STAT.GAMES_PLAYED]++;
      obj_render.fade_in();
      break;
  }

  input_clear_momentary(true);

  if (DEBUG)
    init_preview_cam();

  if (DEBUG) {
    if (global.level.Index == DUNGEON_LEVEL.VILLAGE) {
      music_play(SONG_INDEX.VILLAGE);
    } else {
      if (global.level.Index > DUNGEON_LEVEL.START)
        music_play(global.music_level_song_index[global.level.Index]);
    }
  } else {
    if (global.level.Index > DUNGEON_LEVEL.START)
      music_play(global.music_level_song_index[global.level.Index]);
  }
}

/// @function dungeon_init_rooms(_lowest_boss_room_grid_y)
/// @desc Creates the data of every room, and picks the boss room.
/// @param {Real} _lowest_boss_room_grid_y Highest grid row a boss room was found on so far
function dungeon_init_rooms(_lowest_boss_room_grid_y) {
  for (var _room_index = 0; _room_index < global.level.room_count; _room_index++) {
    // pre-set all Room indexes in global.DungeonGrid_RoomIndex
    global.level.map_room_index[DUNGEON_ROOM.GridY][DUNGEON_ROOM.GridX] = _room_index;
    if (DUNGEON_ROOM.GridW == 2)
      global.level.map_room_index[DUNGEON_ROOM.GridY][DUNGEON_ROOM.GridX + 1] = _room_index;
    if (DUNGEON_ROOM.GridH == 2)
      global.level.map_room_index[DUNGEON_ROOM.GridY + 1][DUNGEON_ROOM.GridX] = _room_index;
    if (DUNGEON_ROOM.GridW == 2 && DUNGEON_ROOM.GridH == 2)
      global.level.map_room_index[DUNGEON_ROOM.GridY + 1][DUNGEON_ROOM.GridX + 1] = _room_index;

    CURRENT_ROOM = new dungeon_create_struct_room(_room_index);

    for (var _door_index = 0; _door_index < CURRENT_ROOM.door_count; _door_index++) {
      var _door = CURRENT_ROOM.Doors[_door_index];

      // Set any doors to unsed that are entrances and exits that are not needed for this dungeon transformation

      switch (_door.Status) {
        case DOOR_STATUS.ENTRANCE:
          if ((global.level.start_dir == DIR_UP && _door.Location != "Bottom") || (global.level.start_dir == DIR_DOWN && _door.Location != "Top")) {
            _door.Status = DOOR_STATUS.UNUSED;
          }
          break;

        case DOOR_STATUS.EXIT:
          if (global.level.is_boss_level && _door.Location == "Top") {
            _door.Status = DOOR_STATUS.OPEN;
          } else if ((global.level.start_dir == DIR_UP && _door.Location != "Top") || (global.level.start_dir == DIR_DOWN && _door.Location != "Bottom")) {
            _door.Status = DOOR_STATUS.UNUSED;
          }
          break;
      }

      if (_door.Status == DOOR_STATUS.UNUSED)
        continue;

      CURRENT_ROOM.DoorCode = CURRENT_ROOM.DoorCode | power(2, _door.Position - 1);
    }

    if (DUNGEON_ROOM.SpecialObj == SPECIAL_DUNGEON_OBJ.BOSS) {
      if (DUNGEON_ROOM.GridY <= _lowest_boss_room_grid_y) {
        _lowest_boss_room_grid_y = DUNGEON_ROOM.GridY;
        // Set the boss Room index
        global.level.room_index_boss = _room_index;
      }
    }

    // Special case for Aghanim's lair
    if (global.level.Index == DUNGEON_LEVEL.AGHANIM2 && DUNGEON_ROOM.GridW == 1 && DUNGEON_ROOM.GridH == 1) {
      global.level.room_index_boss = _room_index;
    }
  }
}

/// @function dungeon_init_secret_rooms()
/// @desc Sets up the secret rooms, once all other rooms exist.
function dungeon_init_secret_rooms() {
  // Set up secret room. This has to be done in a seperate loop after all the rooms have been initialised
  for (var _room_index = 0; _room_index < global.level.room_count; _room_index++) {
    if (CURRENT_ROOM.secret != -1)
      continue; // continue if this CURRENT_ROOM has already been flagged as secret

    if (CURRENT_ROOM.template_class == ROOM_TEMPLATE_CLASS.SPECIAL) { // Secret Rooms will only have 1 door

      var _door_pos = DUNGEON_ROOM.Doors[0].Position;

      if (global.level.Index == DUNGEON_LEVEL.SEWERS && _door_pos == 18 && chance_roll(CHANCE_TMNT)) {
        CURRENT_ROOM.template_class = ROOM_TEMPLATE_CLASS.OTHER;
        CURRENT_ROOM.template_sub_class = ROOM_TEMPLATE_CLASS_OTHER.UNIQUE;
        CURRENT_ROOM.template_name = "TMNT";
        global.level.tmnt_room = true;
      } else if (global.level.Index == DUNGEON_LEVEL.VILLAGE && CURRENT_ROOM.GridX == 6 && CURRENT_ROOM.GridY == 1) {
        CURRENT_ROOM.template_class = ROOM_TEMPLATE_CLASS.OTHER;
        CURRENT_ROOM.template_sub_class = ROOM_TEMPLATE_CLASS_OTHER.UNIQUE;
        CURRENT_ROOM.template_name = "Zora";
        continue;
      } else if (global.level.Index == DUNGEON_LEVEL.MINES && CURRENT_ROOM.GridX == 7 && CURRENT_ROOM.GridY == 1) {
        CURRENT_ROOM.template_class = ROOM_TEMPLATE_CLASS.OTHER;
        CURRENT_ROOM.template_sub_class = ROOM_TEMPLATE_CLASS_OTHER.UNIQUE;
        CURRENT_ROOM.template_name = "Zora";
        continue;
      } else if ((!global.level.fairy_room || !global.level.gem_pond_room) && global.level.Index != DUNGEON_LEVEL.CASTLE && global.level.Index != DUNGEON_LEVEL.VILLAGE && global.level.Index != DUNGEON_LEVEL.MINES && (_door_pos == 6 || _door_pos == 18)) {
        if (chance_roll(CHANCE_SPECIAL_ROOM_FAIRY_OR_GEM_POND)) {
          CURRENT_ROOM.fairy_or_gem_pond = true;
          continue;
        }
      }

      // This is the prob that a Special Room will be hidden with secret doors. Otherwise the special Room will have regular doors
      // Use only secret_closed doors for village

      if (chance_roll(CHANCE_SECRET_DOOR) || global.level.Index == DUNGEON_LEVEL.VILLAGE || global.level.Index == DUNGEON_LEVEL.MINES || CURRENT_ROOM.template_name == "TMNT") {
        CURRENT_ROOM.secret = 1;

        if (global.level.Index == DUNGEON_LEVEL.VILLAGE && CURRENT_ROOM.GridX == 3 && CURRENT_ROOM.GridY == 0)
          continue; // Special locked door with special Room, so don't make door secret

        CURRENT_ROOM.Doors[0].Status = DOOR_STATUS.SECRET_CLOSED; // Special Rooms should always only have 1 door into them, so we can index at 0

        var _connected_room_template_index = CURRENT_ROOM.Doors[0].ConnectedRoomIndex;
        var _connected_room_template = global.level.dungeon_template.Rooms[_connected_room_template_index];
        var _connected_room_template_rsi = global.room_size_index[_connected_room_template.GridW][_connected_room_template.GridH];
        var _connected_door_pos = door_get_connected_pos(CURRENT_ROOM.GridX, CURRENT_ROOM.GridY, CURRENT_ROOM.SizeIndex, _connected_room_template.GridX, _connected_room_template.GridY, _connected_room_template_rsi, CURRENT_ROOM.Doors[0].Position);

        var _connected_room = global.level.Rooms[_connected_room_template_index];

        var _connected_room_template_doors_array = _connected_room_template.Doors;
        var _connected_room_template_doors = array_length(_connected_room_template_doors_array);
        for (var i = 0; i < _connected_room_template_doors; i++) {
          var _connected_door = _connected_room_template_doors_array[i];
          if (_connected_door.Position == _connected_door_pos) {
            _connected_room.Doors[i].Status = DOOR_STATUS.SECRET_CLOSED;
            break;
          }
        }
      }
    }
  }
}

/// @function dungeon_set_room_song(_room_index, _room_template_properties)
/// @desc Picks the song of a room from its template.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Array} _room_template_properties Custom properties of the room template
function dungeon_set_room_song(_room_index, _room_template_properties) {
  CURRENT_ROOM.forced_theme = get_property_value(_room_template_properties, "ForceWallTheme");
  CURRENT_ROOM.forced_theme_floor = get_property_value(_room_template_properties, "ForceFloorTheme");
  CURRENT_ROOM.forced_theme_floor_upper = get_property_value(_room_template_properties, "ForceFloorTheme_Upper");
  CURRENT_ROOM.forced_theme_floor_lower = get_property_value(_room_template_properties, "ForceFloorTheme_Lower");

  if (template_check(_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.BOSS))
    CURRENT_ROOM.room_song_index = SONG_INDEX.BOSS;
  if (template_check(_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.UNIQUE, "FinalBoss"))
    CURRENT_ROOM.room_song_index = SONG_INDEX.BOSS_FINAL;
  if (template_check(_room_index, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.FAIRY))
    CURRENT_ROOM.room_song_index = SONG_INDEX.FAIRY;
  if (template_check(_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.UNIQUE, "WishRoom"))
    CURRENT_ROOM.room_song_index = SONG_INDEX.WISH_ROOM;
  if (template_check(_room_index, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.GEM_POND) || template_check(_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.UNIQUE, "Zora"))
    CURRENT_ROOM.room_song_index = SONG_INDEX.GEM_POND;
  if (template_check(_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.UNIQUE, "TMNT"))
    CURRENT_ROOM.room_song_index = SONG_INDEX.TMNT;

  switch (global.level.Index) {
    case DUNGEON_LEVEL.VILLAGE:
      if (template_check(_room_index, ROOM_TEMPLATE_CLASS.VILLAGE, ROOM_TEMPLATE_CLASS_VILLAGE.MAIN) || template_check(_room_index, ROOM_TEMPLATE_CLASS.VILLAGE, ROOM_TEMPLATE_CLASS_VILLAGE.HOUSE))
        CURRENT_ROOM.room_song_index = SONG_INDEX.VILLAGE;
      if (template_check(_room_index, ROOM_TEMPLATE_CLASS.VILLAGE, ROOM_TEMPLATE_CLASS_VILLAGE.EXIT, "Exit"))
        CURRENT_ROOM.room_song_index = SONG_INDEX.VILLAGE_CAVE;
      if (template_check(_room_index, ROOM_TEMPLATE_CLASS.VILLAGE, ROOM_TEMPLATE_CLASS_VILLAGE.HOUSE, "Arcade"))
        CURRENT_ROOM.room_song_index = SONG_INDEX.VILLAGE_ARCADE;
      if (template_check(_room_index, ROOM_TEMPLATE_CLASS.VILLAGE, ROOM_TEMPLATE_CLASS_VILLAGE.HOUSE, "Store"))
        CURRENT_ROOM.room_song_index = SONG_INDEX.VILLAGE_STORE;
      if (template_check(_room_index, ROOM_TEMPLATE_CLASS.VILLAGE, ROOM_TEMPLATE_CLASS_VILLAGE.HOUSE, "Pub"))
        CURRENT_ROOM.room_song_index = SONG_INDEX.VILLAGE_PUB;
      break;

    case DUNGEON_LEVEL.MINES:
      if (template_check(_room_index, ROOM_TEMPLATE_CLASS.MINES, ROOM_TEMPLATE_CLASS_MINES.HOUSE, "Store"))
        CURRENT_ROOM.room_song_index = SONG_INDEX.VILLAGE_STORE;
      if (global.main_templates_mine[CURRENT_ROOM.GridY][CURRENT_ROOM.GridX] == 1 || global.main_templates_mine[CURRENT_ROOM.GridY][CURRENT_ROOM.GridX] == 5 || global.main_templates_mine[CURRENT_ROOM.GridY][CURRENT_ROOM.GridX] >= 8)
        CURRENT_ROOM.room_song_index = SONG_INDEX.VILLAGE_CAVE;
      break;
  }
}

/// @function dungeon_clear_room(_room_index, _room_list_index)
/// @desc Removes everything drawn and spawned in a room, so another template can be tried.
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _room_list_index Position in the shuffled list of rooms
/// @return {Real} Position in the shuffled list of rooms
function dungeon_clear_room(_room_index, _room_list_index) {
  // Items that may have spawned in dungeon_draw_special_objs before exiting
  var _objs_to_destroy_list = ds_list_create();
  ds_list_add(_objs_to_destroy_list, obj_wall, obj_door, obj_switch, obj_switch_block, obj_moving_floor, obj_warp, obj_shop, obj_prisoner, obj_item, obj_pickup_obj, obj_enemy, obj_dead_hungry_guy, obj_heart_guy, obj_tomb_skeleton);
  var _objs_to_destroy = ds_list_size(_objs_to_destroy_list);

  var _obj_collision_list = ds_list_create();
  for (var i = 0; i < _objs_to_destroy; i++) {
    ds_list_clear(_obj_collision_list);
    var _obj = _objs_to_destroy_list[| i];
    var _objs = collision_rectangle_list(CURRENT_ROOM.x + 0.5, CURRENT_ROOM.y + 0.5, CURRENT_ROOM.x + (CURRENT_ROOM.GridW * 256) - 1, CURRENT_ROOM.y + (CURRENT_ROOM.GridH * 256) - 1, _obj, false, true, _obj_collision_list, false);
    for (var j = 0; j < _objs; j++) {
      var _inst = _obj_collision_list[| j];

      // The large map reads every instance in this list, so none of them may be destroyed
      var _map_item_index = ds_list_find_index(global.large_map_items, _inst);
      if (_map_item_index != -1)
        ds_list_delete(global.large_map_items, _map_item_index);

      instance_destroy(_inst);
    }
  }

  ds_list_destroy(_obj_collision_list);
  ds_list_destroy(_objs_to_destroy_list);

  for (var i = 0; i < array_length(global.tmid); i++) {
    clear_tile_block(global.tmid[i], CURRENT_ROOM.x, CURRENT_ROOM.y, CURRENT_ROOM.tile_w, CURRENT_ROOM.tile_h);
  }

  _room_list_index--;

  return _room_list_index;
}

/// @function dungeon_init_final_level(_room_index)
/// @desc Creates the gate, crystal, boss and starfield of the final level.
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_init_final_level(_room_index) {
  if (global.level.Index == DUNGEON_LEVEL.AGHANIM2) {
    switch (_room_index) {
      case 0:
        if (DEBUG) {
          instance_create_layer(CURRENT_ROOM.x + 93, CURRENT_ROOM.y + 60, "Objs_Upper", obj_final_boss_gate);
          instance_create_layer(CURRENT_ROOM.x, CURRENT_ROOM.y, "ObjsFloor_Upper", obj_crystal_end);
          draw_tile_block(global.tmid_decor_upper, CURRENT_ROOM.x + 88, CURRENT_ROOM.y + 16, 74, 0, 3, 4);
          draw_tile_block(global.tmid_decor_upper, CURRENT_ROOM.x + 144, CURRENT_ROOM.y + 16, 77, 0, 3, 4);
        } else {
          instance_create_layer(CURRENT_ROOM.x + 93, CURRENT_ROOM.y + 60, "Objs_Upper", obj_final_boss_gate);
          instance_create_layer(CURRENT_ROOM.x, CURRENT_ROOM.y, "ObjsFloor_Upper", obj_crystal_end);
          draw_tile_block(global.tmid_decor_upper, CURRENT_ROOM.x + 88, CURRENT_ROOM.y + 16, 74, 0, 3, 4);
          draw_tile_block(global.tmid_decor_upper, CURRENT_ROOM.x + 144, CURRENT_ROOM.y + 16, 77, 0, 3, 4);
        }

        break;

      case 1:
        draw_tile_block(global.tmid_decor_upper, CURRENT_ROOM.x + 88, CURRENT_ROOM.y + 208, 80, 0, 3, 4);
        draw_tile_block(global.tmid_decor_upper, CURRENT_ROOM.x + 144, CURRENT_ROOM.y + 208, 83, 0, 3, 4);

        var _var_struct = { floor_level: UPPER, item_holding: -1, section_id: 0, room_index: _room_index };
        instance_create_layer(CURRENT_ROOM.x + 128, CURRENT_ROOM.y + 74, "ObjsHigher_Upper", obj_boss_aghanim, _var_struct);
        break;
    }

    instance_create_layer(CURRENT_ROOM.x, CURRENT_ROOM.y, "Starfield", obj_starfield, { room_h: CURRENT_ROOM.height });
    layer_set_visible(global.layer_id_starfield, true);
  }
}

/// @function dungeon_init_save_level(_level_index)
/// @desc Builds the small level with the save tent.
/// @self Id.Instance
/// @param {Enum.DUNGEON_LEVEL} _level_index Dungeon level to use
function dungeon_init_save_level(_level_index) {
  dungeon_clear();

  global.level = new dungeon_create_struct_level(_level_index);

  var _room_index = 0;

  var _dungeon_room = global.level.dungeon_template[$ "Rooms"][_room_index];
  global.level.map_room_index[_dungeon_room.GridY][_dungeon_room.GridX] = 0;

  CURRENT_ROOM = new dungeon_create_struct_room(_room_index);

  CURRENT_ROOM.Template = room_templates_pick(_room_index);

  CURRENT_ROOM.template_name = CURRENT_ROOM.Template[$ "name"];
  CURRENT_ROOM.Lighting = lighting_get_room_status(_room_index);

  map_generate_room_sprite(_room_index);

  dungeon_draw_floors(_room_index);

  dungeon_draw_walls(_room_index);

  dungeon_draw_ceiling(get_tile_id(8, LEVEL_TILES_Y + 2), CURRENT_ROOM.tile_x, CURRENT_ROOM.tile_y, CURRENT_ROOM.tile_x, CURRENT_ROOM.tile_y, CURRENT_ROOM.tile_x + CURRENT_ROOM.tile_w, CURRENT_ROOM.tile_y + CURRENT_ROOM.tile_h);

  dungeon_draw_extra_ceilings(_room_index);

  dungeon_create_doors(_room_index);

  dungeon_draw_special_objs_forced(_room_index);

  map_init();

  dungeon_init_doors();

  link_set_starting_pos();

  input_clear_momentary(true);

  if (DEBUG)
    init_preview_cam();
}

/// @function dungeon_room_activate(_room_index)
/// @desc Activates the instances of a room. Debug builds only.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_room_activate(_room_index) {
  if (DEBUG) {
    if (!global.deactivate_objs)
      exit;
  }

  instance_activate_region(CURRENT_ROOM.x + 0.25, CURRENT_ROOM.y + 0.25, CURRENT_ROOM.width - 0.5, CURRENT_ROOM.height - 0.5, true);
  alttp_enemies_update_visuals(); // The options may have changed since Link was here
}

/// @function dungeon_room_deactivate(_room_index)
/// @desc Deactivates the instances of a room, except the ones other rooms need. Debug builds only.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_room_deactivate(_room_index) {
  if (DEBUG) {
    if (!global.deactivate_objs)
      exit;
  }

  dungeon_destroy_unimportant_objs();

  instance_deactivate_region(CURRENT_ROOM.x + 0.25, CURRENT_ROOM.y + 0.25, CURRENT_ROOM.width - 0.5, CURRENT_ROOM.height - 0.5, true, true);

  // Make sure important objects are kept activated

  instance_activate_object(obj_switch_block); // These should remain active in the entire dungeon so they can still toggle even in a deactivated Room
  instance_activate_object(obj_starfield);
  instance_activate_object(obj_enemy_wallmaster);
  instance_activate_object(obj_spc_player); // Without it, SPC music and sound effects break off

  if (instance_exists(obj_link)) {
    if (obj_link.item_holding != noone)
      instance_activate_object(obj_link.item_holding);
  }
}

/// @function dungeon_init_layers()
/// @desc Stores the IDs of the room's layers and tilemaps in global variables.
/// @self Id.Instance
function dungeon_init_layers() {
  global.layer_id_system = layer_get_id("System");
  global.layer_id_objs_highest = layer_get_id("ObjsHighest");
  global.layer_id_tiles_ceiling = layer_get_id("Tiles_Ceiling");
  global.layer_id_tiles_highest = layer_get_id("Tiles_Highest");
  global.layer_id_objs_higher_upper = layer_get_id("ObjsHigher_Upper");
  global.layer_id_tiles_higher = layer_get_id("Tiles_Higher");
  global.layer_id_objs_upper = layer_get_id("Objs_Upper");
  global.layer_id_objs_floor_upper = layer_get_id("ObjsFloor_Upper");
  global.layer_id_objs_doors_upper = layer_get_id("ObjsDoors_Upper");
  global.layer_id_tiles_decor_upper = layer_get_id("Tiles_Decor_Upper");
  global.layer_id_tiles_walls_upper = layer_get_id("Tiles_Walls_Upper");

  // Special layers only used to placing monuments and monument decor on upper floor stair templates because there's no other layer that could work to illuminate them correctly when room is dark and Link is on lower floor
  // We can't put them on floor or water layers in case water is below the monument, and walls and decor layers are always illuminated, causing the monuments to be seen
  global.layer_id_tiles_stair_monuments_decor = layer_get_id("Tiles_StairMonumentsDecor");
  global.layer_id_tiles_stair_monuments = layer_get_id("Tiles_StairMonuments");

  global.layer_id_tiles_water_upper = layer_get_id("Tiles_Water_Upper");
  global.layer_id_tiles_floor_upper = layer_get_id("Tiles_Floor_Upper");
  global.layer_id_objs_higher_lower = layer_get_id("ObjsHigher_Lower");
  global.layer_id_objs_lower = layer_get_id("Objs_Lower");
  global.layer_id_objs_floor_lower = layer_get_id("ObjsFloor_Lower");
  global.layer_id_objs_doors_lower = layer_get_id("ObjsDoors_Lower");
  global.layer_id_tiles_decor_lower = layer_get_id("Tiles_Decor_Lower");
  global.layer_id_tiles_walls_lower = layer_get_id("Tiles_Walls_Lower");
  global.layer_id_tiles_water_lower = layer_get_id("Tiles_Water_Lower");
  global.layer_id_tiles_floor_lower = layer_get_id("Tiles_Floor_Lower");
  global.layer_id_tiles_pit = layer_get_id("Tiles_Pit");
  global.layer_id_tiles_lava = layer_get_id("Tiles_Lava");
  global.layer_id_starfield = layer_get_id("Starfield");

  global.tmid_tiles_ceiling = layer_tilemap_get_id(global.layer_id_tiles_ceiling);
  global.tmid_tiles_highest = layer_tilemap_get_id(global.layer_id_tiles_highest);
  global.tmid_tiles_higher = layer_tilemap_get_id(global.layer_id_tiles_higher);
  global.tmid_decor_upper = layer_tilemap_get_id(global.layer_id_tiles_decor_upper);
  global.tmid_walls_upper = layer_tilemap_get_id(global.layer_id_tiles_walls_upper);
  global.tmid_stair_monuments_decor = layer_tilemap_get_id(global.layer_id_tiles_stair_monuments_decor);
  global.tmid_stair_monuments = layer_tilemap_get_id(global.layer_id_tiles_stair_monuments);
  global.tmid_water_upper = layer_tilemap_get_id(global.layer_id_tiles_water_upper);
  global.tmid_floor_upper = layer_tilemap_get_id(global.layer_id_tiles_floor_upper);

  global.tmid_decor_lower = layer_tilemap_get_id(global.layer_id_tiles_decor_lower);
  global.tmid_walls_lower = layer_tilemap_get_id(global.layer_id_tiles_walls_lower);
  global.tmid_water_lower = layer_tilemap_get_id(global.layer_id_tiles_water_lower);
  global.tmid_floor_lower = layer_tilemap_get_id(global.layer_id_tiles_floor_lower);

  global.tmid_pit = layer_tilemap_get_id(global.layer_id_tiles_pit);
  global.tmid_lava = layer_tilemap_get_id(global.layer_id_tiles_lava);

  global.tmid[TILE_LAYER.LAVA] = global.tmid_lava;
  global.tmid[TILE_LAYER.PIT] = global.tmid_pit;
  global.tmid[TILE_LAYER.FLOOR_LOWER] = global.tmid_floor_lower;
  global.tmid[TILE_LAYER.WATER_LOWER] = global.tmid_water_lower;
  global.tmid[TILE_LAYER.WALLS_LOWER] = global.tmid_walls_lower;
  global.tmid[TILE_LAYER.DECOR_LOWER] = global.tmid_decor_lower;
  global.tmid[TILE_LAYER.FLOOR_UPPER] = global.tmid_floor_upper;
  global.tmid[TILE_LAYER.WATER_UPPER] = global.tmid_water_upper;
  global.tmid[TILE_LAYER.STAIR_MONUMENTS] = global.tmid_stair_monuments;
  global.tmid[TILE_LAYER.STAIR_MONUMENTS_DECOR] = global.tmid_stair_monuments_decor;
  global.tmid[TILE_LAYER.WALLS_UPPER] = global.tmid_walls_upper;
  global.tmid[TILE_LAYER.DECOR_UPPER] = global.tmid_decor_upper;
  global.tmid[TILE_LAYER.HIGHER] = global.tmid_tiles_higher;
  global.tmid[TILE_LAYER.HIGHEST] = global.tmid_tiles_highest;
  global.tmid[TILE_LAYER.CEILING] = global.tmid_tiles_ceiling;

  // The highest layer of the level, so that the darkness covers all of it but not the HUD and menus
  layer_script_end(global.layer_id_objs_highest, lighting_draw_darkness);

  layer_script_begin(global.layer_id_tiles_ceiling, pixel_render_tiles_ceiling);
  layer_script_end(global.layer_id_tiles_ceiling, pixel_render_tiles_end);

  layer_script_begin(global.layer_id_tiles_highest, pixel_render_tiles_simple);
  layer_script_end(global.layer_id_tiles_highest, pixel_render_tiles_end);

  layer_script_begin(global.layer_id_tiles_higher, pixel_render_tiles_simple);
  layer_script_end(global.layer_id_tiles_higher, pixel_render_tiles_end);

  layer_script_begin(global.layer_id_tiles_decor_upper, pixel_render_tiles_simple);
  layer_script_end(global.layer_id_tiles_decor_upper, pixel_render_tiles_end);

  layer_script_begin(global.layer_id_tiles_walls_upper, pixel_render_tiles_simple);
  layer_script_end(global.layer_id_tiles_walls_upper, pixel_render_tiles_end);

  layer_script_begin(global.layer_id_tiles_stair_monuments, pixel_render_tiles_floor_upper);
  layer_script_end(global.layer_id_tiles_stair_monuments, pixel_render_tiles_end);

  layer_script_begin(global.layer_id_tiles_stair_monuments_decor, pixel_render_tiles_floor_upper);
  layer_script_end(global.layer_id_tiles_stair_monuments_decor, pixel_render_tiles_end);

  layer_script_begin(global.layer_id_tiles_water_upper, pixel_render_tiles_floor_upper);
  layer_script_end(global.layer_id_tiles_water_upper, pixel_render_tiles_end);

  layer_script_begin(global.layer_id_tiles_floor_upper, pixel_render_tiles_floor_upper);
  layer_script_end(global.layer_id_tiles_floor_upper, pixel_render_tiles_end);

  layer_script_begin(global.layer_id_tiles_decor_lower, pixel_render_tiles_simple);
  layer_script_end(global.layer_id_tiles_decor_lower, pixel_render_tiles_end);

  layer_script_begin(global.layer_id_tiles_walls_lower, pixel_render_tiles_simple);
  layer_script_end(global.layer_id_tiles_walls_lower, pixel_render_tiles_end);

  layer_script_begin(global.layer_id_tiles_water_lower, pixel_render_tiles_floor_lower);
  layer_script_end(global.layer_id_tiles_water_lower, pixel_render_tiles_end);

  layer_script_begin(global.layer_id_tiles_floor_lower, pixel_render_tiles_floor_lower);
  layer_script_end(global.layer_id_tiles_floor_lower, pixel_render_tiles_end);

  layer_script_begin(global.layer_id_tiles_pit, pixel_render_tiles_simple);
  layer_script_end(global.layer_id_tiles_pit, pixel_render_tiles_end);
}

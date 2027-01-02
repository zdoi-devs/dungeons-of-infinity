// Feather disable GM2064

/// @function dungeon_create_struct_level(_level_index)
/// @desc A dungeon level: its template, transformation, rooms and progress.
/// @constructor
/// @param {Enum.DUNGEON_LEVEL} _level_index Dungeon level to use
function dungeon_create_struct_level(_level_index) constructor {
  Index = _level_index;

  class = dungeon_pick_class(_level_index);

  if (DEBUG) {
    transformation = dungeon_pick_template_transformation(Index);
    dungeon_template_index = dungeon_pick_template_index(Index, class, transformation);
  } else {
    transformation = dungeon_pick_template_transformation(Index);
    dungeon_template_index = dungeon_pick_template_index(Index, class, transformation);
  }

  dungeon_template = global.templates_dungeon[class][transformation][dungeon_template_index];

  room_count = array_length(dungeon_template.Rooms);

  Rooms = array_create(room_count);
  rooms_visted = 0;
  rooms_visted_percent = 0;

  room_index_entrance = 0;
  room_index_boss = -1;
  room_index_boss_adjacent = -1;

  map_room_index = array_create_2d(DUNGEON_GRID_W, DUNGEON_GRID_W, -1);

  // Created by map_init and map_update_explored_rooms. -1 is no sprite, because 0 is the ID of a real one.
  map_sprite_all = -1; // all Rooms(grey versions)
  map_sprite_explored = -1; // Only explored Rooms  (blue versions)
  map_sprite_doors_all = -1; // All Doors
  map_sprite_doors_explored = -1; // Only explored Doors

  start_dir = dungeon_start_dir(Index);
  is_boss_level = dungeon_is_boss_level(Index);

  switch_block_colors = 2;
  switch_block_active_color = SWITCH_BLOCK_COLOR.RED; // Color that the crystal is showing, SBs with this color are lowered/active

  if (DEBUG) { // Change these values for testing, and leave the ones of the real game alone
    max_bonus_treasures = 99;
    max_shops = ceil(room_count / 14);
  } else {
    max_bonus_treasures = ceil(room_count / 14);
    max_shops = ceil(room_count / 14);
  }

  bonus_treasure_count = 0;
  shop_count = 0;

  max_no_enemy_rooms = max(2, ceil(room_count / 8));
  no_enemy_room_count = 0;

  altar_count = 0;

  rod_charger = false; // Only allow 1 per level

  jail_monument_item_dead_male = false; // Only allow 1 of each for the level
  jail_monument_item_dead_female = false;

  catacomb_grave = false; // Only allow 1 grave per catacomb level, those are the ones with the headings you can read. The headings cycle and I want only 1 per game to be read

  // Keep track if certain rooms were generated that only allow 1 per level
  fairy_room = false;
  gem_pond_room = false;
  tmnt_room = false;
  large_treasure_room = false;

  stars = chance_roll(CHANCE_LEVEL_HAS_STAR) && Index > DUNGEON_LEVEL.CASTLE;
  min_enemies_for_stars = 6 + floor(Index / 3);

  max_rolling_spikes = irandom_range(1 + floor(Index / 6), 2 + floor(Index / 4));
  max_guru_bars = irandom_range(1 + floor(Index / 6), 2 + floor(Index / 4));

  // Keep track of items that should only be created once on a level for shops
  shop_bag_slots_created = 0;
  shop_heart_pieces_created = 0;
  shop_keys_created = 0;
  shop_large_magic_created = 0;
  shop_arrows_created = 0;
  shop_bombs_created = 0;
  shop_orbs_created = 0;
  shop_pops_created = 0;

  pot_style = (Index == DUNGEON_LEVEL.CATACOMBS || Index == DUNGEON_LEVEL.LANMOLAS_LAIR || Index == DUNGEON_LEVEL.MOLDORMS_LAIR || Index == DUNGEON_LEVEL.AGHANIM1) ? 1 : 0;
}

/// @function dungeon_create_struct_room(_room_index)
/// @desc A room of the current level: its position, size, template, doors and contents.
/// @constructor
/// @param {Real} _room_index Index of the room in the dungeon template
function dungeon_create_struct_room(_room_index) constructor {
  x = DUNGEON_ROOM.x;
  y = DUNGEON_ROOM.y;
  width = DUNGEON_ROOM.width;
  height = DUNGEON_ROOM.height;
  x2 = x + width - 1;
  y2 = y + height - 1;
  tile_x = x / 8;
  tile_y = y / 8;
  tile_w = width / 8;
  tile_h = height / 8;
  GridX = DUNGEON_ROOM.GridX;
  GridY = DUNGEON_ROOM.GridY;
  GridW = DUNGEON_ROOM.GridW;
  GridH = DUNGEON_ROOM.GridH;

  // Create all tile layers for each Room
  tiles = array_create(TILE_LAYERS);
  for (var _tile_layer_index = 0; _tile_layer_index < TILE_LAYERS; _tile_layer_index++) {
    tiles[_tile_layer_index] = array_create_2d(DUNGEON_ROOM.GridW * 32, DUNGEON_ROOM.GridH * 32);
  }

  visited = false;
  secret = -1;

  fairy_or_gem_pond = false;
  Water = false;
  sand = false;
  heat = false;

  forced_theme = -1;
  forced_theme_floor = -1;
  forced_theme_floor_upper = -1;
  forced_theme_floor_lower = -1;

  Section_ID = DUNGEON_ROOM.Section_ID;
  Section_WallType = DUNGEON_ROOM.Section_WallType;

  SizeIndex = global.room_size_index[GridW][GridH];

  unused_zone = -1;

  used_space = [];

  special_object = DUNGEON_ROOM.SpecialObj;
  special_object_in_section = (DUNGEON_ROOM.SpecialObjSection > 0);
  special_object_section_type = (special_object_in_section ? SECTION.OTHER : SECTION.MAIN);

  star_enemy_count = 0; // Keep track of enemy count for star, only place star if count is > a certain number

  bonus_treasure = chance_roll(CHANCE_BONUS_TREASURE);

  shop_price_multiplier = random_range(1, min(1.4 + (global.level.Index * 0.1), 2)); // For each room, pick a multiplier for the base prices

  wet_bandits = false;

  switch_inst = { inst: noone, action: SWITCH_ACTION.NONE, hidden_obj_type: SWITCH_HIDDEN_OBJ_TYPE.NONE, hidden_obj_inst: noone, treasure_item_class: -1 };

  Warp_DestGridPosition = DUNGEON_ROOM.Warp_DestGridPosition;
  Warp_DestRoomIndex = DUNGEON_ROOM.Warp_DestRoomIndex;

  WarpDest_WarpRoomIndex = DUNGEON_ROOM.WarpDest_WarpRoomIndex;
  warp_dest = WarpDest_WarpRoomIndex != -1;
  warp_dest_created = false;
  warp_dest_x = 0;
  warp_dest_y = 0;

  room_song_index = global.music_level_song_index[global.level.Index];

  DoorCode = 0;

  door_count = array_length(DUNGEON_ROOM[$ "Doors"]);
  Doors = array_create(door_count);
  upper_doors = false;
  lower_doors = false;
  room_struct_init_doors(_room_index);

  Lighting = false;
  lights_pos = array_create(MAX_ROOM_LIGHTS * 3);
  lights_rgb = array_create(MAX_ROOM_LIGHTS * 3);
  lights_rgb_old = array_create(MAX_ROOM_LIGHTS * 3);
  lights_unused_indexes = [];
  lights_last_index = -1;
  burning_torches = []; // Torches that will go out with the ALttP Lighting option, as { inst, frames }, in the order lit
  lasting_torch_count = 0; // Lit torches that never go out with that option: those of a puzzle or in the rooms below
  min_lit_torches = 0; // With the ALttP Lighting option, the room is as bright as if this many more torches were lit
  is_always_lit = false; // True if the torches never go out with that option, and its brightness stays the same
  lights_changed = true; // True if the lists for the shader below are out of date
  lights_shader_frame = -1; // Value of global.lighting_frame when they were made
  lights_shader_count = 0;
  lights_shader_pos = [];
  lights_shader_rgb = [];
  lights_shader_ambient = [0, 0, 0];

  obstacle = -1;

  Template = -1;
  template_class = -1;
  template_sub_class = -1;
  template_index = 0;
  template_name = "";

  map_spr = -1;
  map_spr_visited = -1;
  map_spr_doors = -1;
  map_x = GridX * 32;
  map_y = GridY * 32;
  map_w = GridW * 32;
  map_h = GridH * 32;

  template_obj_grid = {}; // Filled by room_templates_parse_generate_obj_grids

  room_struct_pick_special_object(_room_index);

  if (global.save_level) {
    template_class = ROOM_TEMPLATE_CLASS.OTHER;
    template_sub_class = ROOM_TEMPLATE_CLASS_OTHER.SAVE;
  }

  switch (special_object) {
    case SPECIAL_DUNGEON_OBJ.SPECIAL_ROOM:
      if (global.level.Index == DUNGEON_LEVEL.VILLAGE && GridX == 3 && GridY == 0) {
        template_class = ROOM_TEMPLATE_CLASS.OTHER;
        template_sub_class = ROOM_TEMPLATE_CLASS_OTHER.UNIQUE;
        template_name = "TreasureRoom";
        break;
      }

      if (global.level.Index == DUNGEON_LEVEL.MINES && GridX == 3 && GridY == 0) {
        template_class = ROOM_TEMPLATE_CLASS.OTHER;
        template_sub_class = ROOM_TEMPLATE_CLASS_OTHER.UNIQUE;
        template_name = "WishRoom";
        break;
      }

      template_class = ROOM_TEMPLATE_CLASS.SPECIAL;

      break;

    case SPECIAL_DUNGEON_OBJ.JAIL:
    case SPECIAL_DUNGEON_OBJ.JAIL_KEY:
      template_class = ROOM_TEMPLATE_CLASS.JAILS;
      template_sub_class = global.room_size_index[GridW][GridH];
      break;

    case SPECIAL_DUNGEON_OBJ.HOUSE:
      switch (global.level.Index) {
        case DUNGEON_LEVEL.VILLAGE:
          template_class = ROOM_TEMPLATE_CLASS.VILLAGE;
          template_sub_class = ROOM_TEMPLATE_CLASS_VILLAGE.HOUSE;
          break;

        case DUNGEON_LEVEL.MINES:
          template_class = ROOM_TEMPLATE_CLASS.MINES;
          template_sub_class = ROOM_TEMPLATE_CLASS_MINES.HOUSE;
          break;
      }

      break;

    case SPECIAL_DUNGEON_OBJ.BOSS:
      template_class = ROOM_TEMPLATE_CLASS.OTHER;
      template_sub_class = ROOM_TEMPLATE_CLASS_OTHER.BOSS;
      break;
  }

  if (template_class != -1)
    exit;

  if (SizeIndex == ROOM_SIZE._1X1 && (Section_ID > 20 || (Section_ID > 0 && Section_ID <= 20 && Section_WallType == SECTION_WALL_TYPE.RAIL && chance_roll(CHANCE_SECTION_TEMPLATE)))) {
    template_class = ROOM_TEMPLATE_CLASS.SECTIONS;
  } else if (upper_doors && !lower_doors) {
    // eventually remove the SizeIndex == ROOM_SIZE._1X1 condition and make sure there are 1x2 and 2x1 obstacle templates
    template_class = (Section_ID == 0 && SizeIndex == ROOM_SIZE._1X1 && _room_index != global.level.room_index_boss_adjacent && _room_index != global.level.room_index_entrance && chance_roll(CHANCE_OBSTACLE_TEMPLATE) ? ROOM_TEMPLATE_CLASS.OBSTACLES : ROOM_TEMPLATE_CLASS.MAIN_UPPER);
  } else if (!upper_doors && lower_doors) {
    template_class = ROOM_TEMPLATE_CLASS.MAIN_LOWER;
  } else if (upper_doors && lower_doors) {
    template_class = ROOM_TEMPLATE_CLASS.STAIRS;
  }

  switch (template_class) {
    case ROOM_TEMPLATE_CLASS.MAIN_UPPER:
    case ROOM_TEMPLATE_CLASS.MAIN_LOWER:
      if (GridW == 1 && GridH == 1)
        template_sub_class = ROOM_SIZE._1X1;
      else // Even if room is 2x1, use 1x2 since templates only exist in either 1x1 or 1x2, which will be rotated if needed for 2x1
        template_sub_class = ROOM_SIZE._1X2;
      break;

    case ROOM_TEMPLATE_CLASS.OBSTACLES:
      room_struct_pick_obstacle();
      break;

    default:
      template_sub_class = global.room_size_index[GridW][GridH];
      break;
  }
}

/// @function room_struct_init_doors(_room_index)
/// @desc Sets up the doors of a new room.
/// @self Struct.dungeon_create_struct_room
/// @param {Real} _room_index Index of the room in global.level.Rooms
function room_struct_init_doors(_room_index) {
  for (var _door_index = 0; _door_index < door_count; _door_index++) {
    Doors[_door_index] = new dungeon_create_struct_door();
    Doors[_door_index].Position = DUNGEON_ROOM.Doors[_door_index].Position;
    Doors[_door_index].Location = DUNGEON_ROOM.Doors[_door_index].Location;
    Doors[_door_index].ConnectedRoomIndex = DUNGEON_ROOM.Doors[_door_index].ConnectedRoomIndex;

    // The dungeon editor also connects the exit of the boss room to other rooms that it touches, which would keep the
    // boss room from being generated. Only the room before the boss may be connected to it
    if (special_object == SPECIAL_DUNGEON_OBJ.BOSS && Doors[_door_index].ConnectedRoomIndex != global.level.room_index_boss_adjacent)
      Doors[_door_index].ConnectedRoomIndex = -1;

    Doors[_door_index].x = DUNGEON_ROOM.Doors[_door_index].x;
    Doors[_door_index].y = DUNGEON_ROOM.Doors[_door_index].y;

    Doors[_door_index].Level = room_templates_get_door_level(Doors[_door_index].x, Doors[_door_index].y);
    if (Doors[_door_index].Level == UPPER)
      upper_doors = true;
    if (Doors[_door_index].Level == LOWER)
      lower_doors = true;

    Doors[_door_index].Status = DUNGEON_ROOM.Doors[_door_index].Status;
    switch (Doors[_door_index].Status) {
      case DOOR_STATUS.ENTRANCE:
        global.level.room_index_entrance = _room_index;
        break;

      case DOOR_STATUS.EXIT:
        global.level.room_index_boss_adjacent = _room_index;
        break;
    }
  }
}

/// @function room_struct_pick_special_object(_room_index)
/// @desc Picks the special object of a room for this level.
/// @self Struct.dungeon_create_struct_room
/// @param {Real} _room_index Index of the room in global.level.Rooms
function room_struct_pick_special_object(_room_index) {
  switch (global.level.Index) {
    case DUNGEON_LEVEL.START:
      template_class = ROOM_TEMPLATE_CLASS.OTHER;
      template_sub_class = ROOM_TEMPLATE_CLASS_OTHER.START;
      break;
    case DUNGEON_LEVEL.VILLAGE:
      if (_room_index >= 0 && _room_index <= 5) {
        template_class = ROOM_TEMPLATE_CLASS.VILLAGE;
        template_sub_class = ROOM_TEMPLATE_CLASS_VILLAGE.MAIN;
      }

      if (GridX == 0 && GridY == 0) {
        template_class = ROOM_TEMPLATE_CLASS.VILLAGE;
        template_sub_class = ROOM_TEMPLATE_CLASS_VILLAGE.MAZE;
        template_name = "0";
      }
      if (GridX == 2 && GridY == 0) {
        template_class = ROOM_TEMPLATE_CLASS.VILLAGE;
        template_sub_class = ROOM_TEMPLATE_CLASS_VILLAGE.MAZE;
        template_name = "1";
      }
      if (GridX == 2 && GridY == 1) {
        template_class = ROOM_TEMPLATE_CLASS.VILLAGE;
        template_sub_class = ROOM_TEMPLATE_CLASS_VILLAGE.MAZE;
        template_name = "2";
      }
      if (GridX == 0 && GridY == 2) {
        template_class = ROOM_TEMPLATE_CLASS.VILLAGE;
        template_sub_class = ROOM_TEMPLATE_CLASS_VILLAGE.MAZE;
        template_name = "3";
      }
      if (GridX == 0 && GridY == 4) {
        template_class = ROOM_TEMPLATE_CLASS.VILLAGE;
        template_sub_class = ROOM_TEMPLATE_CLASS_VILLAGE.MAZE;
        template_name = "4";
      }
      if (GridX == 7 && GridY == 2) {
        template_class = ROOM_TEMPLATE_CLASS.VILLAGE;
        template_sub_class = ROOM_TEMPLATE_CLASS_VILLAGE.EXIT;
        template_name = "Exit";
      }
      break;

    case DUNGEON_LEVEL.MINES:
      if (global.main_templates_mine[GridY][GridX] != -1) {
        template_class = ROOM_TEMPLATE_CLASS.MINES;
        template_sub_class = ROOM_TEMPLATE_CLASS_MINES.MAIN;
      }
      break;

    case DUNGEON_LEVEL.AGHANIM2:
      template_class = ROOM_TEMPLATE_CLASS.OTHER;
      template_sub_class = ROOM_TEMPLATE_CLASS_OTHER.UNIQUE;
      if (GridX == 3 && GridY == 4)
        template_name = "FinalBossHall";
      if (GridX == 3 && GridY == 3)
        template_name = "FinalBoss";
      break;
  }
}

/// @function room_struct_pick_obstacle()
/// @desc Picks the obstacle template of a room.
/// @self Struct.dungeon_create_struct_room
function room_struct_pick_obstacle() {
  var _obstacle_list = ds_list_create();

  var _allow_moving_floors = (special_object == SPECIAL_DUNGEON_OBJ.NONE && !warp_dest);
  switch (global.level.Index) {
    default:
      ds_list_add(_obstacle_list, ROOM_OBSTACLE.HOLES);
      break;

    case DUNGEON_LEVEL.CASTLE_JAILS:
      ds_list_add(_obstacle_list, ROOM_OBSTACLE.BLOCKS);
      break;

    case DUNGEON_LEVEL.CATACOMBS:
      ds_list_add(_obstacle_list, ROOM_OBSTACLE.BLOCKS, ROOM_OBSTACLE.HOLES, ROOM_OBSTACLE.SPIKES);
      break;

    case DUNGEON_LEVEL.SEWERS:
      ds_list_add(_obstacle_list, ROOM_OBSTACLE.BLOCKS, ROOM_OBSTACLE.BLOCKS, ROOM_OBSTACLE.HOLES, ROOM_OBSTACLE.HOLES, ROOM_OBSTACLE.HOLES, ROOM_OBSTACLE.HOLES, ROOM_OBSTACLE.HOLES, ROOM_OBSTACLE.HOLES, ROOM_OBSTACLE.HOLES);
      break;

    case DUNGEON_LEVEL.LANMOLAS_LAIR:
      ds_list_add(_obstacle_list, ROOM_OBSTACLE.BLOCKS, ROOM_OBSTACLE.SPIKES, ROOM_OBSTACLE.SPIKE_BLOCKS);
      break;

    case DUNGEON_LEVEL.RUINS:
      ds_list_add(_obstacle_list, ROOM_OBSTACLE.BLOCKS, ROOM_OBSTACLE.BLOCKS, ROOM_OBSTACLE.BLOCKS, ROOM_OBSTACLE.HOLES, ROOM_OBSTACLE.HOLES, ROOM_OBSTACLE.HOLES, ROOM_OBSTACLE.HOLES, ROOM_OBSTACLE.HOLES, ROOM_OBSTACLE.SPIKES, ROOM_OBSTACLE.SPIKES, ROOM_OBSTACLE.SPIKES);
      break;

    case DUNGEON_LEVEL.WATER_TEMPLE:
      ds_list_add(_obstacle_list, ROOM_OBSTACLE.BLOCKS, ROOM_OBSTACLE.HOLES);
      if (_allow_moving_floors)
        ds_list_add(_obstacle_list, ROOM_OBSTACLE.MOVING_FLOORS_HOLES, ROOM_OBSTACLE.MOVING_FLOORS_HOLES, ROOM_OBSTACLE.MOVING_FLOORS_HOLES);
      break;

    case DUNGEON_LEVEL.MOLDORMS_LAIR:
      ds_list_add(_obstacle_list, ROOM_OBSTACLE.BLOCKS, ROOM_OBSTACLE.BLOCKS, ROOM_OBSTACLE.HOLES, ROOM_OBSTACLE.HOLES, ROOM_OBSTACLE.SPIKES, ROOM_OBSTACLE.SPIKES, ROOM_OBSTACLE.SPIKE_BLOCKS, ROOM_OBSTACLE.SPIKE_BLOCKS, ROOM_OBSTACLE.SPIKE_BLOCKS);
      if (_allow_moving_floors)
        ds_list_add(_obstacle_list, ROOM_OBSTACLE.MOVING_FLOORS_HOLES, ROOM_OBSTACLE.MOVING_FLOORS_SPIKES, ROOM_OBSTACLE.MOVING_FLOORS_SPIKE_BLOCKS);
      break;

    case DUNGEON_LEVEL.AGHANIM1:
      ds_list_add(_obstacle_list, ROOM_OBSTACLE.BLOCKS, ROOM_OBSTACLE.BLOCKS, ROOM_OBSTACLE.BLOCKS, ROOM_OBSTACLE.BLOCKS, ROOM_OBSTACLE.BLOCKS, ROOM_OBSTACLE.HOLES, ROOM_OBSTACLE.SPIKES, ROOM_OBSTACLE.SPIKE_BLOCKS, ROOM_OBSTACLE.SPIKE_BLOCKS);
      if (_allow_moving_floors)
        ds_list_add(_obstacle_list, ROOM_OBSTACLE.MOVING_FLOORS_HOLES, ROOM_OBSTACLE.MOVING_FLOORS_SPIKES, ROOM_OBSTACLE.MOVING_FLOORS_SPIKE_BLOCKS);
      break;
  }

  ds_list_shuffle(_obstacle_list);
  obstacle = _obstacle_list[| 0];
  ds_list_destroy(_obstacle_list);

  switch (obstacle) {
    case ROOM_OBSTACLE.BLOCKS:
      template_sub_class = ROOM_TEMPLATE_CLASS_OBSTACLES.BLOCKS;
      bonus_treasure = chance_roll(0.9);
      break;

    case ROOM_OBSTACLE.HOLES:
    case ROOM_OBSTACLE.SPIKES:
    case ROOM_OBSTACLE.MOVING_FLOORS_HOLES:
    case ROOM_OBSTACLE.MOVING_FLOORS_SPIKES:
    case ROOM_OBSTACLE.MOVING_FLOORS_SPIKE_BLOCKS:
      template_sub_class = ROOM_TEMPLATE_CLASS_OBSTACLES.MOVING_FLOORS;
      break;

    case ROOM_OBSTACLE.SPIKE_BLOCKS:
      template_sub_class = choose(ROOM_TEMPLATE_CLASS_OBSTACLES.BLOCKS, ROOM_TEMPLATE_CLASS_OBSTACLES.MOVING_FLOORS, ROOM_TEMPLATE_CLASS_OBSTACLES.SPIKE_BLOCKS);
      break;
  }
}

/// @function dungeon_create_struct_door()
/// @desc A door as stored in its room.
/// @constructor
function dungeon_create_struct_door() constructor {
  x = 0;
  y = 0;
  Level = 0;
  Status = DOOR_STATUS.OPEN;
  Position = 0;
  Location = "";
  ConnectedRoomIndex = -1;
}

/// @function dungeon_load_templates()
/// @desc Loads the dungeon templates from disk and sorts them by dungeon class.
function dungeon_load_templates() {
  var _template_buffer = buffer_load(GAME_FILE_DUNGEON_TEMPLATES);

  var _templates_dungeon_temp = json_parse(buffer_read(_template_buffer, buffer_string));
  buffer_delete(_template_buffer);
  _template_buffer = -1;

  global.templates_dungeon = array_create(DUNGEON_CLASSES);
  for (var _class_type = 0; _class_type < DUNGEON_CLASSES; _class_type++) {
    if (_class_type != DUNGEON_CLASS.SPECIAL)
      global.templates_dungeon[_class_type] = array_create(TRANSFORM_TYPES);

    global.templates_dungeon[_class_type][OBJ_TRANSFORMATION.NONE] = struct_copy(_templates_dungeon_temp[_class_type]);

    if (_class_type == DUNGEON_CLASS.SPECIAL)
      continue; // Special templates don't need the extra transformations added

    var _dungeon_count = array_length(global.templates_dungeon[_class_type][OBJ_TRANSFORMATION.NONE]);

    for (var _transform_type = 1; _transform_type < TRANSFORM_TYPES; _transform_type++) {
      for (var _dungeon_index = 0; _dungeon_index < _dungeon_count; _dungeon_index++) {
        global.templates_dungeon[_class_type][_transform_type][_dungeon_index] = struct_copy(_templates_dungeon_temp[_class_type][_dungeon_index]);

        var _dungeon = global.templates_dungeon[_class_type][_transform_type][_dungeon_index];

        var _room_array = _dungeon[$ "Rooms"];
        var _rooms = array_length(_room_array);

        for (var _room_index = 0; _room_index < _rooms; _room_index++) {
          var _room = _room_array[_room_index];

          var _new_data = get_transformed_dungeon_grid(_room.GridX, _room.GridY, _room.GridW, _room.GridH, _transform_type);

          _room.GridX = _new_data[0];
          _room.GridY = _new_data[1];
          _room.GridW = _new_data[2];
          _room.GridH = _new_data[3];

          _room.x = _room.GridX * 256;
          _room.y = _room.GridY * 256;
          _room.width = _room.GridW * 256;
          _room.height = _room.GridH * 256;

          var _room_size_index = global.room_size_index[_room.GridW][_room.GridH];

          // Transform Doors
          var _door_array = _room.Doors;
          var _doors = array_length(_door_array);
          for (var _door_index = 0; _door_index < _doors; _door_index++) {
            var _door = _door_array[_door_index];

            _door.Position = get_transformed_door_position(_door.Position, _transform_type);
            _door.ConnectedDoorPos = get_transformed_door_position(_door.ConnectedDoorPos, _transform_type);
            _door.x = global.door_coordinates[_room_size_index][_door.Position].x;
            _door.y = global.door_coordinates[_room_size_index][_door.Position].y;
            _door.Location = get_transformed_door_location(_door.Location, _transform_type);

            if (_door.Status == DOOR_STATUS.ENTRANCE) {
              _dungeon.entrance_room_index = _room_index;
            }
          }

          // Flip Section
          if (_room[$ "Section_ID"] > 0)
            _room[$ "Section_ID"] = get_transformed_section_id(_room[$ "Section_ID"], _transform_type);
        }
      }
    }
  }

  ////set entrance index for all rooms in all dungeon templates

  _templates_dungeon_temp = -1;
  gc_collect();
}

/// @function dungeon_destroy_level()
/// @desc Frees everything the current level created, such as its map sprites and lists.
function dungeon_destroy_level() {
  if (is_struct(global.level)) {
    for (var _room_index = 0; _room_index < global.level.room_count; _room_index++) {
      var _room = global.level.Rooms[_room_index];
      var _door_count = array_length(_room.Doors);
      for (var _door_index = 0; _door_index < _door_count; _door_index++) {
        delete _room.Doors[_door_index];
      }
      delete _room.Template;
      delete _room;
    }
    delete global.level.SaveData;
    delete global.level;
  }

  global.level = 0;
}

/// @function dungeon_destroy_unimportant_objs([_room_index])
/// @desc Removes loose objects such as thrown pots and effects.
/// @param {Real} [_room_index] Room to clean, or -1 for all rooms
function dungeon_destroy_unimportant_objs(_room_index = -1) {
  with (obj_pickup_obj) {
    if (id == obj_link.item_holding)
      continue;

    if (_room_index != -1 && room_index != _room_index)
      continue;

    switch (object_index) {
      case obj_bush:
      case obj_pot:
        if (state == PICKUP_OBJ_STATE.IDLE)
          continue;
        break;

      case obj_wish_stone: // Set certain pickup objs back down and reset them back to items
        z = 0;
        obj_set_y(y_base);
        pickup_obj_reset_to_item(obj_item_wish_stone);
        break;

      case obj_gem:
        z = 0;
        obj_set_y(y_base);
        pickup_obj_reset_to_item(obj_item_gem);
        break;
    }

    instance_destroy(id);
  }

  with (obj_projectile) {
    instance_destroy(id);
  }

  with (obj_effects) {
    instance_destroy(id);
  }

  // Destroy enemies that are on fire, but also make sure to spawn any item they're carrying
  with (obj_enemy) {
    if (_room_index != -1 && room_index != _room_index)
      continue;
    if (state == ENEMY_STATE.ON_FIRE) {
      enemy_destroy();
      if (item_holding != -1)
        enemy_destroy_spawn_item(item_holding, size, ITEM_SPAWN_TYPE.NONE, false);
    }
  }
}

/// @function dungeon_is_boss_level(_level)
/// @desc Checks whether a level ends with a boss.
/// @param {Enum.DUNGEON_LEVEL} _level Dungeon level to look up
/// @return {Bool} True if the level has a boss
function dungeon_is_boss_level(_level) {
  if (global.save_level)
    return false;

  return (_level == DUNGEON_LEVEL.CASTLE_JAILS || _level == DUNGEON_LEVEL.LANMOLAS_LAIR || _level == DUNGEON_LEVEL.MOLDORMS_LAIR || _level == DUNGEON_LEVEL.AGHANIM2);
}

/// @function dungeon_start_dir(_level)
/// @desc Returns the direction Link faces when he enters a level.
/// @param {Enum.DUNGEON_LEVEL} _level Dungeon level to look up
/// @return {Real} Direction macro
function dungeon_start_dir(_level) {
  if (global.save_level)
    return DIR_DOWN;

  return _level mod 2 == 1 || _level == DUNGEON_LEVEL.START ? DIR_UP : DIR_DOWN;
}

/// @function dungeon_get_room_index(_x, _y)
/// @desc Finds the room at a position.
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @return {Real} Index of the room
function dungeon_get_room_index(_x, _y) {
  // Returns room index based on x/y position

  _x = clamp(_x, 0, DUNGEON_W - 1);
  _y = clamp(_y, 0, DUNGEON_W - 1);

  return global.level.map_room_index[floor(_y / 256)][floor(_x / 256)];
}

/// @function dungeon_pick_class(_level)
/// @desc Returns the group of templates a level is built from.
/// @param {Enum.DUNGEON_LEVEL} _level Dungeon level to look up
/// @return {Enum.DUNGEON_CLASS} The class
function dungeon_pick_class(_level) {
  if (global.save_level)
    return DUNGEON_CLASS.SPECIAL;

  switch (_level) {
    case DUNGEON_LEVEL.CASTLE:
      return DUNGEON_CLASS.CASTLE;

    case DUNGEON_LEVEL.CASTLE_BASEMENT:
      return DUNGEON_CLASS.CASTLE_BASEMENT;

    case DUNGEON_LEVEL.CASTLE_JAILS:
      return DUNGEON_CLASS.CASTLE_JAILS;

    case DUNGEON_LEVEL.CATACOMBS:
    case DUNGEON_LEVEL.SEWERS:
      return DUNGEON_CLASS.CATACOMBS_SEWERS;

    case DUNGEON_LEVEL.LANMOLAS_LAIR:
    case DUNGEON_LEVEL.RUINS:
    case DUNGEON_LEVEL.WATER_TEMPLE:
    case DUNGEON_LEVEL.MOLDORMS_LAIR:
      return DUNGEON_CLASS.BOSSES_RUINS;

    case DUNGEON_LEVEL.AGHANIM1:
      return DUNGEON_CLASS.AGHANIM;

    case DUNGEON_LEVEL.START:
    case DUNGEON_LEVEL.VILLAGE:
    case DUNGEON_LEVEL.MINES:
    case DUNGEON_LEVEL.AGHANIM2:
      return DUNGEON_CLASS.SPECIAL;
  }
}

/// @function dungeon_pick_template_index(_level_index, _class, _transformation)
/// @desc Picks the dungeon template of a level. Normal levels follow the user's shuffled sequence.
/// @param {Enum.DUNGEON_LEVEL} _level_index Dungeon level to use
/// @param {Enum.DUNGEON_CLASS} _class Class of the level
/// @param {Enum.OBJ_TRANSFORMATION} _transformation Flip or rotation of the level
/// @return {Real} Index of the template
function dungeon_pick_template_index(_level_index, _class, _transformation) {
  if (_class == DUNGEON_CLASS.SPECIAL) {
    if (global.save_level)
      return 4;

    switch (_level_index) {
      case DUNGEON_LEVEL.START:
        return 0;
      case DUNGEON_LEVEL.AGHANIM2:
        return 1;
      case DUNGEON_LEVEL.VILLAGE:
        return 2;
      case DUNGEON_LEVEL.MINES:
        return 3;
    }
  }

  var _templates = array_length(global.templates_dungeon[_class][0]);

  var _seq = global.users[global.user_index].DungeonSeq[_class];

  var _seq_len = array_length(_seq);

  if (_templates < _seq_len) {
    // The sequence is saved and can list templates that do not exist in this version, so delete those
    for (var i = 0; i < array_length(_seq); i++) {
      if (_seq[i] >= _templates) {
        array_delete(_seq, i, 1);
        if (i < global.users[global.user_index].DungeonSeqIndex[_class])
          global.users[global.user_index].DungeonSeqIndex[_class]--;
        i--;
      }
    }

    _seq_len = array_length(_seq);
  } else if (_templates > _seq_len) {
    // Find any template indexes that are not in the seq and add them at the current seqindex
    var _diff = _templates - _seq_len;
    for (var i = 0; i < _diff; i++) {
      array_insert(_seq, global.users[global.user_index].DungeonSeqIndex[_class] + i, _templates - _diff + i);
    }
    _seq_len = array_length(_seq);
  }

  if (global.users[global.user_index].DungeonSeqIndex[_class] >= _seq_len) {
    dungeon_seq_randomize(_class);
    global.users[global.user_index].DungeonSeqIndex[_class] = 0;
  }

  var _seq_index = global.users[global.user_index].DungeonSeqIndex[_class];
  var _template_index = _seq[_seq_index];

  global.users[global.user_index].DungeonSeqIndex[_class]++;

  user_save();

  return _template_index;
}

/// @function dungeon_pick_template_transformation(_level)
/// @desc Picks a random flip or rotation for a level's template that keeps the entrance on the right
/// side.
/// @param {Enum.DUNGEON_LEVEL} _level Dungeon level to look up
/// @return {Enum.OBJ_TRANSFORMATION} The transformation
function dungeon_pick_template_transformation(_level) {
  if (global.save_level)
    return OBJ_TRANSFORMATION.NONE;

  switch (_level) {
    case DUNGEON_LEVEL.START:
    case DUNGEON_LEVEL.VILLAGE:
    case DUNGEON_LEVEL.MINES:
    case DUNGEON_LEVEL.AGHANIM2:
      return OBJ_TRANSFORMATION.NONE;

    default:
      var _start_dir = dungeon_start_dir(_level);

      if (_start_dir == DIR_UP) {
        return choose(OBJ_TRANSFORMATION.NONE, OBJ_TRANSFORMATION.FLIP_H, OBJ_TRANSFORMATION.ROTATE_CW, OBJ_TRANSFORMATION.ROTATE_CCW, OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW, OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW);
      } else {
        return choose(OBJ_TRANSFORMATION.FLIP_V, OBJ_TRANSFORMATION.FLIP_HV, OBJ_TRANSFORMATION.ROTATE_CW, OBJ_TRANSFORMATION.ROTATE_CCW, OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW, OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW);
      }
  }
}

/// @function dungeon_is_save_level(_level_index)
/// @desc Checks whether the save tent can appear before a level.
/// @param {Enum.DUNGEON_LEVEL} _level_index Dungeon level to use
/// @return {Bool} True if the game can be saved there
function dungeon_is_save_level(_level_index) {
  switch (_level_index) {
    case DUNGEON_LEVEL.CATACOMBS:
    case DUNGEON_LEVEL.VILLAGE:
    case DUNGEON_LEVEL.RUINS:
    case DUNGEON_LEVEL.MINES:
    case DUNGEON_LEVEL.AGHANIM1:
      return true;
  }

  return false;
}

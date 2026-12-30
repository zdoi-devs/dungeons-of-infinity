/// @function room_templates_pick(_room_index)
/// @desc Picks a template that fits a room's size and doors, transformed if needed.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @return {Struct} The template
function room_templates_pick(_room_index) {
  gml_pragma("forceinline");

  var _template_array, _template_index;
  switch (CURRENT_ROOM.template_class) {
    case ROOM_TEMPLATE_CLASS.SPECIAL:
      return room_templates_pick_special(_room_index);

    case ROOM_TEMPLATE_CLASS.VILLAGE:
      _template_array = global.templates_room[ROOM_TEMPLATE_CLASS.VILLAGE][CURRENT_ROOM.template_sub_class];
      for (var _room_template_index = 0; _room_template_index < global.templates_room_count[ROOM_TEMPLATE_CLASS.VILLAGE][CURRENT_ROOM.template_sub_class]; _room_template_index++) {
        var _template = _template_array[_room_template_index];
        switch (CURRENT_ROOM.template_sub_class) {
          case ROOM_TEMPLATE_CLASS_VILLAGE.MAIN:
            if (_template[$ "name"] == string(_room_index))
              return _template;
            break;

          case ROOM_TEMPLATE_CLASS_VILLAGE.EXIT:
            if (_template[$ "type"] == "Exit")
              return _template;
            break;

          case ROOM_TEMPLATE_CLASS_VILLAGE.MAZE:
            if (_template[$ "name"] == CURRENT_ROOM.template_name)
              return _template;
            break;

          case ROOM_TEMPLATE_CLASS_VILLAGE.HOUSE:
            if (_template[$ "type"] == "House") {
              if (get_property_value(_template[$ "properties"], "House_MapGridX") == CURRENT_ROOM.GridX && get_property_value(_template[$ "properties"], "House_MapGridY") == CURRENT_ROOM.GridY) {
                CURRENT_ROOM.template_name = _template[$ "name"];
                return _template;
              }
            }
            break;
        }
      }

      break;

    case ROOM_TEMPLATE_CLASS.MINES:
      _template_array = global.templates_room[ROOM_TEMPLATE_CLASS.MINES][CURRENT_ROOM.template_sub_class];
      for (var _room_template_index = 0; _room_template_index < global.templates_room_count[ROOM_TEMPLATE_CLASS.MINES][CURRENT_ROOM.template_sub_class]; _room_template_index++) {
        var _template = _template_array[_room_template_index];
        switch (CURRENT_ROOM.template_sub_class) {
          case ROOM_TEMPLATE_CLASS_MINES.MAIN:
            if (_template[$ "name"] == string(global.main_templates_mine[CURRENT_ROOM.GridY][CURRENT_ROOM.GridX]))
              return _template;
            break;

          case ROOM_TEMPLATE_CLASS_MINES.HOUSE:
            if (_template[$ "type"] == "House") {
              if (get_property_value(_template[$ "properties"], "House_MapGridX") == CURRENT_ROOM.GridX && get_property_value(_template[$ "properties"], "House_MapGridY") == CURRENT_ROOM.GridY) {
                CURRENT_ROOM.template_name = _template[$ "name"];
                return _template;
              }
            }
            break;
        }
      }

      break;

    case ROOM_TEMPLATE_CLASS.OTHER:
      _template_array = global.templates_room[ROOM_TEMPLATE_CLASS.OTHER][CURRENT_ROOM.template_sub_class];

      for (var _room_template_index = 0; _room_template_index < global.templates_room_count[ROOM_TEMPLATE_CLASS.OTHER][CURRENT_ROOM.template_sub_class]; _room_template_index++) {
        var _template = _template_array[_room_template_index];

        switch (CURRENT_ROOM.template_sub_class) {
          case ROOM_TEMPLATE_CLASS_OTHER.START:
            switch (_room_index) {
              case 0:
                _template_index = room_template_get_index(ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.START, "South", "Start");
                break;
              case 1:
                _template_index = room_template_get_index(ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.START, "North", "Start");
                break;
            }
            return global.templates_room[ROOM_TEMPLATE_CLASS.OTHER][ROOM_TEMPLATE_CLASS_OTHER.START][_template_index];

          case ROOM_TEMPLATE_CLASS_OTHER.BOSS:
            switch (global.level.Index) {
              case DUNGEON_LEVEL.MOLDORMS_LAIR:
                _template_index = room_template_get_index(ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.BOSS, "Moldorm", "Boss");
                return global.templates_room[ROOM_TEMPLATE_CLASS.OTHER][ROOM_TEMPLATE_CLASS_OTHER.BOSS][_template_index];

              default:
                _template_index = room_template_get_index(ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.BOSS, "Default", "Boss");
                return global.templates_room[ROOM_TEMPLATE_CLASS.OTHER][ROOM_TEMPLATE_CLASS_OTHER.BOSS][_template_index];
            }

          case ROOM_TEMPLATE_CLASS_OTHER.UNIQUE:
            if (_template[$ "name"] == CURRENT_ROOM.template_name)
              return _template;
            break;

          case ROOM_TEMPLATE_CLASS_OTHER.SAVE:
            return global.templates_room[ROOM_TEMPLATE_CLASS.OTHER][ROOM_TEMPLATE_CLASS_OTHER.SAVE][0];
        }
      }
      break;
  }

  var _room_template_class = CURRENT_ROOM.template_class;
  var _room_template_sub_class = CURRENT_ROOM.template_sub_class;

  var _template_count = global.templates_room_count[_room_template_class][_room_template_sub_class];

  if (_template_count == 0) {
    return -1; // No template available for that template class
  }

  var _built_in_section, _new_room_template;
  for (var _tries = 0; _tries < _template_count * 2; _tries++) {
    var _template_ok = false;

    var _room_template_index = room_template_get_next_index(_room_template_class, _room_template_sub_class);

    var _room_template = global.templates_room[_room_template_class][_room_template_sub_class][_room_template_index];
    var _properties = _room_template[$ "properties"];

    if (_room_template_class == ROOM_TEMPLATE_CLASS.SECTIONS) {
      _built_in_section = get_property_value(_room_template[$ "properties"], "BuiltInSection");

      if (!section_family_check(_built_in_section, DUNGEON_ROOM.Section_ID))
        continue;

      if (CURRENT_ROOM.Section_WallType == SECTION_WALL_TYPE.SWITCH_BLOCK) {
        if (get_property_value(_properties, "SwitchBlock") == -1)
          continue;
      }
    }

    if (_room_index == global.level.room_index_boss_adjacent && array_length(_room_template[$ "Holes"]) > 0)
      continue; // Don't pick a template with holes next to boss Room, since holes might take away entrance tiles

    ds_list_shuffle(global.room_transform_type_list);

    for (var _transform_type_index = 0; _transform_type_index < TRANSFORM_TYPES; _transform_type_index++) {
      var _transform_type = global.room_transform_type_list[| _transform_type_index];

      CURRENT_ROOM.unused_zone = -1;

      if (!_room_template.RoomTransformationsAllowed[_transform_type])
        continue;

      if (_room_index == global.level.room_index_boss_adjacent) {
        if (_transform_type != OBJ_TRANSFORMATION.NONE)
          continue; // Only use templates with no transformations for adjacent boss rooms, that way we can more easily determine if the entrance will fit by setting a allowed property
        if (get_property_value(_properties, "NoBossAdjacent") != -1)
          continue;
      }

      if ((_room_template_class == ROOM_TEMPLATE_CLASS.MAIN_UPPER || _room_template_class == ROOM_TEMPLATE_CLASS.MAIN_LOWER) && _room_template_sub_class != ROOM_SIZE._1X1) {
        switch (CURRENT_ROOM.SizeIndex) {
          case ROOM_SIZE._1X2:
            // Only allow non-rotations for 1x2 rooms since that will change it to a 2x1 room
            switch (_transform_type) {
              case OBJ_TRANSFORMATION.NONE:
              case OBJ_TRANSFORMATION.FLIP_H:
              case OBJ_TRANSFORMATION.FLIP_V:
              case OBJ_TRANSFORMATION.FLIP_HV:
                break;
              default:
                continue;
            }
            break;

          case ROOM_SIZE._2X1:
            // Only allow rotations for 2x1 rooms since all large templates are 1x2
            switch (_transform_type) {
              case OBJ_TRANSFORMATION.ROTATE_CW:
              case OBJ_TRANSFORMATION.ROTATE_CCW:
              case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW:
              case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW:
                break;
              default:
                continue;
            }
            break;
        }
      }

      // Bitwise check for door match
      var _room_door_code = CURRENT_ROOM.DoorCode;
      if ((_room_template.DoorCode[_transform_type] & _room_door_code) != _room_door_code)
        continue;

      var _section_ok = true;

      var _main_section_id = 0;

      if (DUNGEON_ROOM.Section_ID > 0) {
        if (_transform_type == OBJ_TRANSFORMATION.NONE) {
          if (_room_template_class == ROOM_TEMPLATE_CLASS.SECTIONS) {
            if (_built_in_section != DUNGEON_ROOM.Section_ID)
              _section_ok = false;
          } else {
            if (array_get_index(_room_template.Split_MainSectionIDs, DUNGEON_ROOM.Section_ID) != -1)
              _main_section_id = DUNGEON_ROOM.Section_ID; // section_id found in main section ID list, so use that as the _main_section_id
            else
              _section_ok = false;
          }
        } else {
          // Go through each of the templates main sections, and determine if the current transformation index will yield the sectionID the room needs
          _section_ok = false;

          if (_room_template_class == ROOM_TEMPLATE_CLASS.SECTIONS) {
            if (get_transformed_section_id_reversed(_built_in_section, DUNGEON_ROOM.Section_ID, CURRENT_ROOM.SizeIndex == ROOM_SIZE._2X1) == _transform_type)
              _section_ok = true;
          } else {
            for (var _main_section_id_index = 1; _main_section_id_index < array_length(_room_template.Split_MainSectionIDs); _main_section_id_index++) {
              _main_section_id = _room_template.Split_MainSectionIDs[_main_section_id_index];

              if (_main_section_id == 0)
                continue;

              if (get_transformed_section_id_reversed(_main_section_id, DUNGEON_ROOM.Section_ID, CURRENT_ROOM.SizeIndex == ROOM_SIZE._2X1) == _transform_type) {
                _section_ok = true;
                break;
              }
            }
          }
        }
      }
      if (!_section_ok)
        continue;

      // Bitwise check for doors in zones

      var _zones_array = _room_template[$ "Sections"][CURRENT_ROOM.Section_ID][$ "Zones"];
      var _zones = array_length(_zones_array);
      var _zone_status = array_create(_zones, false); // Holds the array where each index is the zone obj's index to keep track if it's used or not when picking Room templates
      var _zones_left = _zones;

      var _doors = array_length(CURRENT_ROOM[$ "Doors"]);

      var _main_section_ids_exist = variable_struct_exists(_room_template, "Split_MainSectionIDs");
      var _main_section_id_index = _main_section_ids_exist ? array_get_index(_room_template.Split_MainSectionIDs, _main_section_id) : 0;

      if (_room_index == global.level.room_index_boss_adjacent) { // Don't worry about zones for room adjacent to boss room, causes issues with zones and unused doors
        _zones = 0;
        _zones_left = 0;
      }

      for (var _room_zone_index = 0; _room_zone_index < _zones; _room_zone_index++) {
        var _zone_code = _room_template.ZoneCodes[_transform_type][_main_section_id_index][_room_zone_index];

        if (_zone_code == 0)
          continue;

        for (var _door_index = 0; _door_index < _doors; _door_index++) {
          var _door = CURRENT_ROOM[$ "Doors"][_door_index];

          if (_door.Status == DOOR_STATUS.UNUSED)
            continue;

          var _door_bit = power(2, _door.Position - 1);
          var _door_in_zone = _door_bit & _zone_code;
          if (_door_in_zone) {
            if (!_zone_status[_room_zone_index])
              _zones_left--; // Only reduce ZonesLeft if that zone hasn't been used yet
            _zone_status[_room_zone_index] = true;
          }
        }
      }

      if (_zones_left > 1 || (_zones_left == 1 && STARTING_ROOM)) { // For starting room, doors must be the ones occupying the zones since items aren't generated.
        continue; // We can't have more than 1 unused zone
      }

      // Store the unused zone into Room.unused_zone, which will be used in SpawnSpecialObjects
      for (var _zone_index = 0; _zone_index < _zones; _zone_index++) {
        if (_zone_status[_zone_index] == false) {
          CURRENT_ROOM.unused_zone = _zone_index;
          break;
        }
      }

      if (_zones_left == 1 && (_zones_array[CURRENT_ROOM.unused_zone][$ "type"] == "NoObjects" || (!CURRENT_ROOM.bonus_treasure && CURRENT_ROOM.special_object != SPECIAL_DUNGEON_OBJ.CRYSTAL && CURRENT_ROOM.special_object != SPECIAL_DUNGEON_OBJ.KEY && CURRENT_ROOM.special_object != SPECIAL_DUNGEON_OBJ.WARP))) {
        continue;
      }

      _template_ok = true;

      _new_room_template = struct_copy(_room_template);

      var _transform_template = (_transform_type != OBJ_TRANSFORMATION.NONE || _room_template_class == ROOM_TEMPLATE_CLASS.SECTIONS);

      room_template_transform_objects(_room_index, _new_room_template, _room_template, _transform_type, _transform_template);

      // Transform section objs
      var _new_section = _new_room_template[$ "Sections"][DUNGEON_ROOM.Section_ID];

      room_template_transform_section(_room_index, _new_room_template, _transform_type, _main_section_id, _transform_template, _new_section);

      break;
    }

    if (_template_ok) {
      return _new_room_template;
    }
  }

  return -1;
}

/// @function room_template_transform_objects(_room_index, _new_room_template, _room_template, _transform_type, _transform_template)
/// @desc Flips or rotates the main objects of a template copy.
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Struct} _new_room_template Copy of the template that is being transformed
/// @param {Struct} _room_template Template as stored in the data file
/// @param {Enum.OBJ_TRANSFORMATION} _transform_type How the template is flipped or rotated
/// @param {Bool} _transform_template False when the template is used as it is
function room_template_transform_objects(_room_index, _new_room_template, _room_template, _transform_type, _transform_template) {
  if (_transform_template) {
    switch (_transform_type) {
      case OBJ_TRANSFORMATION.ROTATE_CW:
      case OBJ_TRANSFORMATION.ROTATE_CCW:
      case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW:
      case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW:
        _new_room_template.width = _room_template[$ "width"];
        _new_room_template.height = _room_template[$ "height"];
        break;
    }

    // Transform main objects
    for (var _obj_type_index = 0; _obj_type_index < array_length(global.room_template_obj_types[CURRENT_ROOM.template_class]); _obj_type_index++) {
      var _obj_type = global.room_template_obj_types[CURRENT_ROOM.template_class][_obj_type_index];

      _new_room_template[$ _obj_type] = transform_obj_array(_new_room_template[$ _obj_type], _transform_type, _obj_type, _new_room_template[$ "width"], _new_room_template[$ "height"]);
    }
  }
}

/// @function room_template_transform_section(_room_index, _new_room_template, _transform_type, _main_section_id, _transform_template, _new_section)
/// @desc Flips or rotates the objects of the active section of a template copy.
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Struct} _new_room_template Copy of the template that is being transformed
/// @param {Enum.OBJ_TRANSFORMATION} _transform_type How the template is flipped or rotated
/// @param {Real} _main_section_id Section of the original template the objects come from
/// @param {Bool} _transform_template False when the template is used as it is
/// @param {Struct} _new_section Section of the copy that receives the objects
function room_template_transform_section(_room_index, _new_room_template, _transform_type, _main_section_id, _transform_template, _new_section) {
  if (variable_struct_exists(_new_room_template, "Sections") && _transform_template) {
    for (var _obj_type_index = 0; _obj_type_index < array_length(global.room_template_obj_types_section[CURRENT_ROOM.template_class]); _obj_type_index++) {
      var _obj_type = global.room_template_obj_types_section[CURRENT_ROOM.template_class][_obj_type_index];
      var _obj_array = _new_room_template[$ "Sections"][_main_section_id][$ _obj_type];

      var _new_obj_array = transform_obj_array(_obj_array, _transform_type, _obj_type, _new_room_template[$ "width"], _new_room_template[$ "height"]);

      // Clear old objs in the new template section that might still be there before the transformation
      _new_section[$ _obj_type] = array_create(0);

      for (var _obj_index = 0; _obj_index < array_length(_new_obj_array); _obj_index++) {
        var _obj = _new_obj_array[_obj_index];
        array_push(_new_section[$ _obj_type], struct_copy(_obj));
      }
    }
  }
}

/// @function room_templates_pick_special(_room_index)
/// @desc Picks a special template, such as a rupee room, that fits a room.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @return {Struct} The template
function room_templates_pick_special(_room_index) {
  var _sub_class_list = ds_list_create();

  switch (global.level.Index) {
    default:
      ds_list_add(_sub_class_list, ROOM_TEMPLATE_CLASS_SPECIAL.RUPEE, ROOM_TEMPLATE_CLASS_SPECIAL.RUPEE, ROOM_TEMPLATE_CLASS_SPECIAL.RUPEE, ROOM_TEMPLATE_CLASS_SPECIAL.RUPEE,
        ROOM_TEMPLATE_CLASS_SPECIAL.GEM, ROOM_TEMPLATE_CLASS_SPECIAL.GEM);

      if (CURRENT_ROOM.Doors[0].Status == DOOR_STATUS.SECRET_CLOSED) {
        ds_list_add(_sub_class_list, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE,
          ROOM_TEMPLATE_CLASS_SPECIAL.GEM);

        if (!global.level.large_treasure_room)
          ds_list_add(_sub_class_list, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE_LARGE, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE_LARGE, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE_LARGE);
      } else {
        if (global.level.Index > DUNGEON_LEVEL.CASTLE) {
          ds_list_add(_sub_class_list, ROOM_TEMPLATE_CLASS_SPECIAL.SHOP, ROOM_TEMPLATE_CLASS_SPECIAL.SHOP, ROOM_TEMPLATE_CLASS_SPECIAL.SHOP, ROOM_TEMPLATE_CLASS_SPECIAL.SHOP);
          if (global.level.Index == DUNGEON_LEVEL.CASTLE_JAILS) {
            ds_list_add(_sub_class_list, ROOM_TEMPLATE_CLASS_SPECIAL.SHOP, ROOM_TEMPLATE_CLASS_SPECIAL.SHOP, ROOM_TEMPLATE_CLASS_SPECIAL.SHOP); // Add a few more shops for jail level since they're harder to create with the limited space
          }
        }

        if (chance_roll(CHANCE_TREASURE_ROOM_NON_SECRET_DOOR))
          ds_list_add(_sub_class_list, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE);

        if (chance_roll(CHANCE_LARGE_TREASURE_ROOM_NON_SECRET_DOOR) && !global.level.large_treasure_room)
          ds_list_add(_sub_class_list, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE_LARGE, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE_LARGE, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE_LARGE);
      }

      if (global.level.Index > DUNGEON_LEVEL.CASTLE)
        ds_list_add(_sub_class_list, ROOM_TEMPLATE_CLASS_SPECIAL.KINSTONE);

      break;

    case DUNGEON_LEVEL.VILLAGE:
      ds_list_add(_sub_class_list, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE, ROOM_TEMPLATE_CLASS_SPECIAL.RUPEE, ROOM_TEMPLATE_CLASS_SPECIAL.GEM);
      break;

    case DUNGEON_LEVEL.MINES:
      ds_list_add(_sub_class_list, ROOM_TEMPLATE_CLASS_SPECIAL.GEM);
      break;
  }

  ds_list_shuffle(_sub_class_list);
  var _use_list = true;

  if (CURRENT_ROOM.fairy_or_gem_pond) { // If Room is not a secret Room, and door is at bottom, chance to set to either fairy or shop or gem pond
    if (!global.level.fairy_room && chance_roll(CHANCE_FAIRY_ROOM)) {
      CURRENT_ROOM.template_sub_class = ROOM_TEMPLATE_CLASS_SPECIAL.FAIRY;
      global.level.fairy_room = true; // Only allow 1 fairy room per level
      _use_list = false;
    } else if (!global.level.gem_pond_room) {
      CURRENT_ROOM.template_sub_class = ROOM_TEMPLATE_CLASS_SPECIAL.GEM_POND;
      global.level.gem_pond_room = true; // Only allow 1 gem pond room per level
      _use_list = false;
    }
  }

  while (ds_list_size(_sub_class_list) > 0) {
    if (_use_list) {
      CURRENT_ROOM.template_sub_class = _sub_class_list[| 0];
      ds_list_delete(_sub_class_list, 0);
    }

    for (var _tries = 0; _tries < global.templates_room_count[ROOM_TEMPLATE_CLASS.SPECIAL][CURRENT_ROOM.template_sub_class] * 2; _tries++) {
      var _room_template_index = room_template_get_next_index(ROOM_TEMPLATE_CLASS.SPECIAL, CURRENT_ROOM.template_sub_class);
      var _room_template = global.templates_room[ROOM_TEMPLATE_CLASS.SPECIAL][CURRENT_ROOM.template_sub_class][_room_template_index];

      // Bitwise check for door match
      if ((_room_template.DoorCode[OBJ_TRANSFORMATION.NONE] & CURRENT_ROOM.DoorCode) == CURRENT_ROOM.DoorCode) {
        CURRENT_ROOM.template_index = _room_template_index;
        ds_list_destroy(_sub_class_list);
        if (CURRENT_ROOM.template_sub_class == ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE_LARGE)
          global.level.large_treasure_room = true;
        return _room_template;
      }
    }

    _use_list = true;
  }

  ds_list_destroy(_sub_class_list);

  return -1;
}

/// @function template_check(_room_index, _class, _sub_class, [_name])
/// @desc Checks which kind of template a room uses.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Enum.ROOM_TEMPLATE_CLASS} _class Class of the template
/// @param {Real} _sub_class Sub class inside the class
/// @param {String} [_name] Template name to match as well, or ""
/// @return {Bool} True if it matches
function template_check(_room_index, _class, _sub_class, _name = "") {
  if (_room_index == -1)
    return false;

  if (_name != "")
    return (CURRENT_ROOM.template_class == _class && CURRENT_ROOM.template_sub_class == _sub_class && CURRENT_ROOM.template_name == _name);
  else
    return (CURRENT_ROOM.template_class == _class && CURRENT_ROOM.template_sub_class == _sub_class);
}

/// @function room_templates_parse_generate_obj_grids(_room_index)
/// @desc Generates grids that mark where a room has walls, ceilings and out of bounds areas.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function room_templates_parse_generate_obj_grids(_room_index) {
  // Create grids the size of the Rooms and set every location to true if there a specific obj there.

  var _obj_type_array = ["OutOfBounds", "ExtraCeilings", "WallsUpper"];

  var _obj_types = array_length(_obj_type_array);

  for (var _objs_type_index = 0; _objs_type_index < _obj_types; _objs_type_index++) {
    var _obj_type_str = _obj_type_array[_objs_type_index];

    // Start empty. If the room was cleared to try another template, the grid still has the shape of the old one.
    CURRENT_ROOM.template_obj_grid[$ _obj_type_str] = array_create_2d(CURRENT_ROOM.map_w, CURRENT_ROOM.map_h, false);

    if (!variable_struct_exists(CURRENT_ROOM.Template, _obj_type_str))
      continue;

    var _obj_type = CURRENT_ROOM.Template[$ _obj_type_str];

    var _obj_count = array_length(_obj_type);

    var _obj_grid = CURRENT_ROOM.template_obj_grid[$ _obj_type_str];

    for (var _obj_index = 0; _obj_index < _obj_count; _obj_index++) {
      var _obj = _obj_type[_obj_index];
      var _obj_grid_x = _obj.x / 8;
      var _obj_grid_y = _obj.y / 8;
      var _obj_grid_w = _obj.width / 8;
      var _obj_grid_h = _obj.height / 8;
      for (var _tile_y = 0; _tile_y < _obj_grid_h; _tile_y++) {
        for (var _tile_x = 0; _tile_x < _obj_grid_w; _tile_x++) {
          _obj_grid[_obj_grid_y + _tile_y][_obj_grid_x + _tile_x] = true;
        }
      }
    }
  }
}

/// @function obstacle_room_check(_room_index, _obstacle_class)
/// @desc Checks whether an obstacle may be used in a room. Only obstacle rooms are limited to their own
/// kind.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Enum.ROOM_OBSTACLE_CLASS} _obstacle_class Kind of obstacle
/// @return {Bool} True if it may be used
function obstacle_room_check(_room_index, _obstacle_class) {
  if (CURRENT_ROOM.template_class != ROOM_TEMPLATE_CLASS.OBSTACLES)
    return true;

  return obstacle_class_check(_room_index, _obstacle_class);
}

/// @function obstacle_class_check(_room_index, _obstacle_class)
/// @desc Checks whether a room is built around a kind of obstacle.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Enum.ROOM_OBSTACLE_CLASS} _obstacle_class Kind of obstacle
/// @return {Bool} True if it is
function obstacle_class_check(_room_index, _obstacle_class) {
  switch (_obstacle_class) {
    case ROOM_OBSTACLE_CLASS.BLOCKS:
      return CURRENT_ROOM.obstacle == ROOM_OBSTACLE.BLOCKS;

    case ROOM_OBSTACLE_CLASS.HOLES:
      return CURRENT_ROOM.obstacle == ROOM_OBSTACLE.HOLES || CURRENT_ROOM.obstacle == ROOM_OBSTACLE.MOVING_FLOORS_HOLES;

    case ROOM_OBSTACLE_CLASS.SPIKES:
      return CURRENT_ROOM.obstacle == ROOM_OBSTACLE.SPIKES || CURRENT_ROOM.obstacle == ROOM_OBSTACLE.MOVING_FLOORS_SPIKES;

    case ROOM_OBSTACLE_CLASS.MOVING_FLOORS:
      return CURRENT_ROOM.obstacle == ROOM_OBSTACLE.MOVING_FLOORS_HOLES || CURRENT_ROOM.obstacle == ROOM_OBSTACLE.MOVING_FLOORS_SPIKES || CURRENT_ROOM.obstacle == ROOM_OBSTACLE.MOVING_FLOORS_SPIKE_BLOCKS;

    case ROOM_OBSTACLE_CLASS.SPIKE_BLOCKS:
      return CURRENT_ROOM.obstacle == ROOM_OBSTACLE.SPIKE_BLOCKS || CURRENT_ROOM.obstacle == ROOM_OBSTACLE.MOVING_FLOORS_SPIKE_BLOCKS;
  }

  return false;
}

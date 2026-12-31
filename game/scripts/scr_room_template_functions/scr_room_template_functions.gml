/// @function room_templates_load()
/// @desc Loads the room templates from the data files and prepares every one of them for the generator.
function room_templates_load() {
  global.room_template_obj_types[ROOM_TEMPLATE_CLASS.MAIN_UPPER] = ["Water", "CarpetsFull", "Carpets", "Spikes", "WallsUpper", "Doors", "ExtraCeilings", "OutOfBounds", "SplitConnections"];
  global.room_template_obj_types[ROOM_TEMPLATE_CLASS.MAIN_LOWER] = ["Water", "CarpetsFull", "Carpets", "Spikes", "WallsLower", "WallsUpper", "Doors", "LowerFloor", "OutOfBounds", "SplitConnections"];
  global.room_template_obj_types[ROOM_TEMPLATE_CLASS.STAIRS] = ["Water", "Spikes", "WallsLower", "WallsUpper", "WallsCommon", "Stairs", "Doors", "LowerFloor", "OutOfBounds"];
  global.room_template_obj_types[ROOM_TEMPLATE_CLASS.JAILS] = ["Water", "WallsUpper", "Objs", "Doors", "OutOfBounds"];
  global.room_template_obj_types[ROOM_TEMPLATE_CLASS.OBSTACLES] = ["Pit", "Water", "CarpetsFull", "FloorObjs", "WallsLower", "Holes", "Spikes", "WallsUpper", "WallsCommon", "Doors"];
  global.room_template_obj_types[ROOM_TEMPLATE_CLASS.SECTIONS] = ["Pit", "Water", "Spikes", "WallsLower", "Holes", "WallsUpper", "WallsCommon", "Doors", "LowerFloor", "OutOfBounds"];
  global.room_template_obj_types[ROOM_TEMPLATE_CLASS.SPECIAL] = ["Water", "FloorObjs", "WallsLower", "WallsUpper", "Objs", "Doors", "LowerFloor", "OutOfBounds"];
  global.room_template_obj_types[ROOM_TEMPLATE_CLASS.OTHER] = ["Pit", "Holes", "Water", "FloorObjs", "WallsLower", "WallsUpper", "WallsCommon", "Objs", "Stairs", "Doors", "LowerFloor", "ExtraCeilings", "OutOfBounds"];
  global.room_template_obj_types[ROOM_TEMPLATE_CLASS.VILLAGE] = ["Pit", "Holes", "Water", "FloorObjs", "WallsLower", "WallsUpper", "WallsCommon", "Objs", "Doors", "LowerFloor", "ExtraCeilings", "OutOfBounds"];
  global.room_template_obj_types[ROOM_TEMPLATE_CLASS.MINES] = ["Pit", "Holes", "Water", "FloorObjs", "WallsLower", "WallsUpper", "WallsCommon", "Objs", "Stairs", "Doors", "LowerFloor", "OutOfBounds"];

  // Make this seperate for each room template type, since not all types need all of these objs, will save on load time
  global.room_template_obj_types_section[ROOM_TEMPLATE_CLASS.MAIN_UPPER] = ["SectionArea", "Zones", "Enemies", "SectionWalls", "MovingSpikeBlocks", "RollingSpikes", "GuruBars", "Jails", "Altars", "Kinstones", "Monuments", "Torches", "Crystals", "PotTreasures", "Treasures", "Pots"];
  global.room_template_obj_types_section[ROOM_TEMPLATE_CLASS.MAIN_LOWER] = ["Zones", "Enemies", "MovingSpikeBlocks", "GuruBars", "Altars", "Kinstones", "Monuments", "Torches", "Crystals", "PotTreasures", "Treasures", "Pots"];
  global.room_template_obj_types_section[ROOM_TEMPLATE_CLASS.STAIRS] = ["Zones", "Enemies", "MovingSpikeBlocks", "Altars", "Kinstones", "Monuments", "Torches", "Crystals", "PotTreasures", "Treasures", "Pots"];
  global.room_template_obj_types_section[ROOM_TEMPLATE_CLASS.JAILS] = ["Zones", "Enemies", "Jails", "Altars", "Kinstones", "Monuments", "Torches", "PotTreasures", "Treasures", "Pots"];
  global.room_template_obj_types_section[ROOM_TEMPLATE_CLASS.OBSTACLES] = ["Zones", "Enemies", "MovingSpikeBlocks", "RollingSpikes", "GuruBars", "Altars", "Kinstones", "Monuments", "Torches", "Crystals", "PotTreasures", "Treasures", "Pots"];
  global.room_template_obj_types_section[ROOM_TEMPLATE_CLASS.SECTIONS] = ["SectionArea", "Enemies", "SectionWalls", "MovingSpikeBlocks", "RollingSpikes", "GuruBars", "Altars", "Kinstones", "Monuments", "Torches", "Crystals", "PotTreasures", "Treasures", "Pots"];

  global.room_transform_type_list = ds_list_create_sequence(0, TRANSFORM_TYPES - 1);

  global.main_section_indexes = [1, 2, 9, 17, 21, 25, 27];

  var _parsed_templates_buffer = buffer_load(GAME_FILE_ROOM_TEMPLATES);
  global.templates_room = json_parse(buffer_read(_parsed_templates_buffer, buffer_string));
  buffer_delete(_parsed_templates_buffer);
  _parsed_templates_buffer = -1;

  for (var _class_index = 0; _class_index < ROOM_TEMPLATE_CLASSES; _class_index++) {
    var _sub_classes = array_length(global.templates_room[_class_index]);
    for (var _sub_class_index = 0; _sub_class_index < _sub_classes; _sub_class_index++) {
      global.templates_room_count[_class_index][_sub_class_index] = array_length(global.templates_room[_class_index][_sub_class_index]);
      global.unused_room_templates_list[_class_index][_sub_class_index] = ds_list_create();
    }
  }

  if (ROOM_TEMPLATE_SAVE_IMAGE_SHEET)
    room_templates_generate_image_sheet();
}

/// @function room_template_get_next_index(_class, _sub_class)
/// @desc Returns the next unused template of a sub class. Once all are used, the list is refilled and
/// shuffled.
/// @param {Enum.ROOM_TEMPLATE_CLASS} _class Class of the template
/// @param {Real} _sub_class Sub class inside the class
/// @return {Real} Index of the template
function room_template_get_next_index(_class, _sub_class) {
  if (ds_list_size(global.unused_room_templates_list[_class][_sub_class]) == 0) {
    ds_list_destroy(global.unused_room_templates_list[_class][_sub_class]);
    global.unused_room_templates_list[_class][_sub_class] = ds_list_create_sequence_shuffled(0, global.templates_room_count[_class][_sub_class] - 1);
  }

  var _next_index = global.unused_room_templates_list[_class][_sub_class][| 0];
  ds_list_delete(global.unused_room_templates_list[_class][_sub_class], 0);

  return _next_index;
}

/// @function room_template_get_index(_class, _sub_class, [_name], [_type])
/// @desc Finds the template with a given name and type.
/// @param {Enum.ROOM_TEMPLATE_CLASS} _class Class of the template
/// @param {Real} _sub_class Sub class inside the class
/// @param {String} [_name] Name to look for, or ""
/// @param {String} [_type] Type to look for, or ""
/// @return {Real} Index of the template, or -1
function room_template_get_index(_class, _sub_class, _name = "", _type = "") {
  var _template_array = global.templates_room[_class][_sub_class];
  var _templates = array_length(_template_array);
  for (var _template_index = 0; _template_index < _templates; _template_index++) {
    var _template = _template_array[_template_index];
    if (_template[$ "name"] == _name && _template[$ "type"] == _type) {
      return _template_index;
    }
  }

  return -1;
}

/// @function room_templates_generate_image_sheet()
/// @desc Saves one image with the maps of all 1x1 rooms of the MAIN_UPPER class, as TemplateSheet.png in
/// the save folder. Turn on ROOM_TEMPLATE_SAVE_IMAGE_SHEET to use it.
function room_templates_generate_image_sheet() {
  var _cell_size = 64; // Pixels per template. The map of a 1x1 room is 32 pixels wide
  var _columns = 32;
  var _rows = 64;

  var _image_sheet_surface = surface_create(_cell_size * _columns, _cell_size * _rows);

  surface_set_target(_image_sheet_surface);
  draw_clear_alpha(c_black, 0);

  var _templates = global.templates_room[ROOM_TEMPLATE_CLASS.MAIN_UPPER][ROOM_SIZE._1X1];
  for (var _template_index = 0; _template_index < array_length(_templates); _template_index++) {
    var _x = (_template_index mod _columns) * _cell_size;
    var _y = (_template_index div _columns) * _cell_size;
    room_template_draw_map(_templates[_template_index], _x, _y);
  }

  surface_reset_target();
  surface_save(_image_sheet_surface, "TemplateSheet.png");
  surface_free(_image_sheet_surface);
}

/// @function room_template_draw_map(_template, _x, _y)
/// @desc Draws the map of a template, with one pixel for each 8x8 tile. It looks like an unexplored room on
/// the map of the game.
/// @param {Struct} _template Template to draw
/// @param {Real} _x X position in pixels
/// @param {Real} _y Y position in pixels
function room_template_draw_map(_template, _x, _y) {
  var _map_w = _template.width / 8;
  var _map_h = _template.height / 8;

  draw_set_color(#242424);
  draw_rectangle(_x, _y, _x + _map_w - 1, _y + _map_h - 1, false);

  // The outer two tiles of a room are never part of its map
  draw_set_color(c_black);
  draw_rectangle(_x + 2, _y + 2, _x + _map_w - 3, _y + _map_h - 3, false);

  // Walls and ceilings can stand in areas that are out of bounds, so they are drawn last
  room_template_draw_map_objs(_template, "OutOfBounds", #242424, _x, _y);
  room_template_draw_map_objs(_template, "WallsUpper", c_dkgrey, _x, _y);
  room_template_draw_map_objs(_template, "ExtraCeilings", c_dkgrey, _x, _y);

  draw_set_color(c_white);
}

/// @function room_template_draw_map_objs(_template, _obj_type, _color, _x, _y)
/// @desc Draws all objects of one type on the map of a template.
/// @param {Struct} _template Template with the objects
/// @param {String} _obj_type Name of the object list, such as "WallsUpper"
/// @param {Constant.Color} _color Color of the objects
/// @param {Real} _x X position of the map in pixels
/// @param {Real} _y Y position of the map in pixels
function room_template_draw_map_objs(_template, _obj_type, _color, _x, _y) {
  // Not every template class has all object types
  if (!variable_struct_exists(_template, _obj_type))
    return;

  var _objs = _template[$ _obj_type];
  var _last_x = (_template.width / 8) - 3;
  var _last_y = (_template.height / 8) - 3;

  draw_set_color(_color);
  for (var _obj_index = 0; _obj_index < array_length(_objs); _obj_index++) {
    var _obj = _objs[_obj_index];

    // Leave out the outer two tiles of the room
    var _x1 = max(_obj.x / 8, 2);
    var _y1 = max(_obj.y / 8, 2);
    var _x2 = min(((_obj.x + _obj.width) / 8) - 1, _last_x);
    var _y2 = min(((_obj.y + _obj.height) / 8) - 1, _last_y);

    if (_x1 <= _x2 && _y1 <= _y2)
      draw_rectangle(_x + _x1, _y + _y1, _x + _x2, _y + _y2, false);
  }
}

/// @function room_templates_parse_generate_door_codes(_template)
/// @desc Generates the door codes of a template. Each bit stands for one door position, so templates can
/// be matched to a room's doors quickly.
/// @param {Struct} _template Template to update
function room_templates_parse_generate_door_codes(_template) {
  // Generate door codes that will help identify quickly if a room template's doors matches the dungeon room's door.
  // The code is a 24-bit # where each bit starting from the right is a 1 if the template's door at position n exists
  // So if template has a door at positions 1, 3 and 5, the code would be 000000000000000000010101, or = 21

  var _doors = array_length(_template.Doors);

  if (_doors == 0)
    exit;

  var _door_code = array_create(TRANSFORM_TYPES); // Array of door codes for all troom transformation types

  for (var _door_index = 0; _door_index < _doors; _door_index++) {
    var _door = _template.Doors[_door_index];

    for (var _position = 0; _position < 24; _position++) {
      var _coord = global.door_coordinates[_template.SizeIndex][_position + 1];
      if (_door.x == _coord.x && _door.y == _coord.y) {
        variable_struct_set(_door, "Position", _position + 1);
        variable_struct_set(_door, "Location", _coord.Location);

        for (var _transform_type = 0; _transform_type < TRANSFORM_TYPES; _transform_type++) {
          if (!_template.RoomTransformationsAllowed[_transform_type])
            continue;

          var _new_door_pos = get_transformed_door_position(_position + 1, _transform_type);
          _door_code[_transform_type] = _door_code[_transform_type] | power(2, _new_door_pos - 1);
        }

        break;
      }
    }
  }

  variable_struct_set(_template, "DoorCode", _door_code);

  // Create masks for all zones in each section for each tranform type. If door falls in zone, add a bit, similar to door codes above

  var _main_section_ids_exist = variable_struct_exists(_template, "Split_MainSectionIDs");
  var _main_section_ids = (_main_section_ids_exist ? array_length(_template.Split_MainSectionIDs) : 1);

  var _zone_codes = array_create_3d(4, _main_section_ids, TRANSFORM_TYPES); // Array of door codes for all zones for each section IDs for each transformation types. There should never be more than 4 zones needed per template

  for (var _transform_type = 0; _transform_type < TRANSFORM_TYPES; _transform_type++) {
    if (!_template.RoomTransformationsAllowed[_transform_type])
      continue;

    for (var _main_section_id_index = 0; _main_section_id_index < _main_section_ids; _main_section_id_index++) {
      var _main_section_id = _main_section_ids_exist ? _template.Split_MainSectionIDs[_main_section_id_index] : 0;

      var _zone_array = _template.Sections[_main_section_id].Zones;
      var _zones = array_length(_zone_array);

      for (var _zone_obj_index = 0; _zone_obj_index < _zones; _zone_obj_index++) {
        var _zone = _zone_array[_zone_obj_index];

        for (var _door_index = 0; _door_index < _doors; _door_index++) {
          var _door = _template.Doors[_door_index];

          var _new_door_pos = get_transformed_door_position(_door.Position, _transform_type);

          if (rectangle_in_rectangle(_door.x, _door.y, _door.x + _door.width - 1, _door.y + _door.height - 1, _zone.x, _zone.y, _zone.x + _zone.width - 1, _zone.y + _zone.height - 1) > 0) {
            _zone_codes[_transform_type][_main_section_id_index][_zone_obj_index] = _zone_codes[_transform_type][_main_section_id_index][_zone_obj_index] | power(2, _new_door_pos - 1);
          }
        }
      }
    }
  }

  variable_struct_set(_template, "ZoneCodes", _zone_codes);
}

/// @function room_templates_get_door_level(_x, _y)
/// @desc Returns the floor a door of a template belongs to, based on its position.
/// @param {Real} _x X position inside the template
/// @param {Real} _y Y position inside the template
/// @return {Real} LOWER or UPPER
function room_templates_get_door_level(_x, _y) {
  return (_x == 16 || _y == 16 || _x == 216 || _y == 216 || _x == 472 || _y == 472) ? UPPER : LOWER;
}

/// @function room_templates_fix_obj_rotation(_obj)
/// @desc Corrects the position and size of an object that was rotated in the Tiled editor.
/// @param {Struct} _obj Object from the template
function room_templates_fix_obj_rotation(_obj) {
  // Fix rotation from Tiled objects

  if (_obj[$ "rotation"] == 90 || _obj[$ "rotation"] == -90) {
    var _old_w_temp = _obj[$ "width"];
    _obj[$ "width"] = _obj[$ "height"];
    _obj[$ "height"] = _old_w_temp;
  }

  switch (_obj[$ "rotation"]) {
    case 90:
      _obj.x -= _obj.width;
      break;

    case -90:
      _obj.y -= _obj.height;
      break;

    case 180:
      _obj.x -= _obj.width;
      _obj.y -= _obj.height;
      break;
  }
}

/// @function get_property_value(_properties_array, _property_name)
/// @desc Returns a custom property of a Tiled object.
/// @param {Array} _properties_array Properties of the object
/// @param {String} _property_name Name of the property
/// @return {Any} The value, or -1 if it is missing
function get_property_value(_properties_array, _property_name) {
  // This function returns the Tiled property value of the property name from a ds list

  for (var i = 0; i < array_length(_properties_array); i++) {
    if (_properties_array[i].name == _property_name)
      return _properties_array[i].value;
  }

  return -1;
}

/// @function set_property_value(_properties_array, _property_name, _new_value)
/// @desc Changes a custom property of a Tiled object. Does nothing if it is missing.
/// @param {Array} _properties_array Properties of the object
/// @param {String} _property_name Name of the property
/// @param {Any} _new_value Value to store
function set_property_value(_properties_array, _property_name, _new_value) {
  var _properties = array_length(_properties_array);

  if (_properties == 0)
    exit;

  for (var i = 0; i < _properties; i++) {
    if (_properties_array[i][$ "name"] == _property_name) {
      _properties_array[i][$ "value"] = _new_value;
      break;
    }
  }
}

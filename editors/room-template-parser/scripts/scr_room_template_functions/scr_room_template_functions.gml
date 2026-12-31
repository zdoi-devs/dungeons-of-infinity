/// @function room_templates_parse(_template_class, _buffer)
/// @desc Turns the Tiled file of one template class into room templates, and adds them to
/// global.templates_room.
/// @param {Enum.ROOM_TEMPLATE_CLASS} _template_class Class of the templates
/// @param {Id.Buffer} _buffer Buffer with the Tiled JSON file
function room_templates_parse(_template_class, _buffer) {
  var _room_templates_json = json_parse(buffer_read(_buffer, buffer_string));

  var _room_templates_temp_count = array_length(_room_templates_json[$ "layers"][0][$ "objects"]);
  var _room_templates_temp = array_create(_room_templates_temp_count);

  var _main_obj_type_array = global.room_template_obj_types[_template_class];
  var _main_obj_types = array_length(_main_obj_type_array);

  // In the Templates_Room_IDList list, store each Room ID as a key, and the room_template_index as the value.
  // Each item in Tiled is linked to the Room they're in so they contain the Room ID. Using a map makes it easy to find the room_template_index they're supposed to be in
  var _room_templates_temp_id_list = ds_list_create();

  room_templates_parse_create(_room_templates_json, _room_templates_temp_count, _room_templates_temp, _main_obj_type_array, _template_class, _main_obj_types, _room_templates_temp_id_list);

  if (room_templates_parse_add_main_objs(_room_templates_json, _room_templates_temp, _main_obj_type_array, _main_obj_types, _room_templates_temp_id_list))
    exit;

  // Add Sections objects

  if (room_templates_parse_add_section_objs(_room_templates_json, _room_templates_temp, _template_class, _room_templates_temp_id_list))
    exit;

  ds_list_destroy(_room_templates_temp_id_list);
  delete _room_templates_json;

  for (var _room_template_index_main = 0; _room_template_index_main < _room_templates_temp_count; _room_template_index_main++) {
    var _room_template_main = _room_templates_temp[_room_template_index_main];

    var _properties_main = _room_template_main[$ "properties"];

    // Depending on the class and room name, put template in different places in array
    var _final_template_array;
    switch (_template_class) {
      case ROOM_TEMPLATE_CLASS.MAIN_UPPER:
      case ROOM_TEMPLATE_CLASS.MAIN_LOWER:
      case ROOM_TEMPLATE_CLASS.STAIRS:
      case ROOM_TEMPLATE_CLASS.JAILS:
      case ROOM_TEMPLATE_CLASS.SECTIONS:
        _final_template_array = global.templates_room[_template_class][_room_template_main.SizeIndex];
        break;

      case ROOM_TEMPLATE_CLASS.OBSTACLES:
        switch (_room_template_main[$ "type"]) {
          case "Blocks":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_OBSTACLES.BLOCKS];
            break;
          case "MovingFloors":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_OBSTACLES.MOVING_FLOORS];
            break;
          case "SpikeBlocks":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_OBSTACLES.SPIKE_BLOCKS];
            break;
        }
        break;

      case ROOM_TEMPLATE_CLASS.SPECIAL:
        switch (_room_template_main[$ "type"]) {
          case "Fairy":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_SPECIAL.FAIRY];
            break;
          case "Shop":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_SPECIAL.SHOP];
            break;
          case "GemPond":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_SPECIAL.GEM_POND];
            break;
          case "Treasure":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE];
            break;
          case "TreasureLarge":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE_LARGE];
            break;
          case "Rupee":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_SPECIAL.RUPEE];
            break;
          case "Gem":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_SPECIAL.GEM];
            break;
          case "Kinstone":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_SPECIAL.KINSTONE];
            break;
        }
        break;

      case ROOM_TEMPLATE_CLASS.OTHER:
        switch (_room_template_main[$ "type"]) {
          case "Boss":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_OTHER.BOSS];
            break;
          case "Start":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_OTHER.START];
            break;
          case "Unique":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_OTHER.UNIQUE];
            break;
          case "Save":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_OTHER.SAVE];
            break;
        }
        break;

      case ROOM_TEMPLATE_CLASS.VILLAGE:
        switch (_room_template_main[$ "type"]) {
          case "House":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_VILLAGE.HOUSE];
            break;
          case "Main":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_VILLAGE.MAIN];
            break;
          case "Maze":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_VILLAGE.MAZE];
            break;
          case "Exit":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_VILLAGE.EXIT];
            break;
        }
        break;

      case ROOM_TEMPLATE_CLASS.MINES:
        switch (_room_template_main[$ "type"]) {
          case "House":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_MINES.HOUSE];
            break;
          case "Main":
            _final_template_array = global.templates_room[_template_class][ROOM_TEMPLATE_CLASS_MINES.MAIN];
            break;
        }
        break;
    }

    var _room_symetry_main = get_property_value(_properties_main, "Symetry");

    switch (_template_class) {
      case ROOM_TEMPLATE_CLASS.VILLAGE:
      case ROOM_TEMPLATE_CLASS.MINES:
      case ROOM_TEMPLATE_CLASS.OTHER:
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.FLIP_H] = false;
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.FLIP_V] = false;
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.FLIP_HV] = false;
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.ROTATE_CW] = false;
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.ROTATE_CCW] = false;
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW] = false;
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW] = false;
        array_push(_final_template_array, struct_copy(_room_template_main));
        break;

      case ROOM_TEMPLATE_CLASS.OBSTACLES:
      case ROOM_TEMPLATE_CLASS.SECTIONS:
      case ROOM_TEMPLATE_CLASS.SPECIAL:
        room_templates_parse_generate_door_codes(_room_template_main, _template_class);
        array_push(_final_template_array, struct_copy(_room_template_main));
        break;

      case ROOM_TEMPLATE_CLASS.JAILS:
        if (_room_symetry_main == 1) { // Symetrical horizontally
          _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.FLIP_H] = false;
        }
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.FLIP_V] = false;
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.FLIP_HV] = false;
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.ROTATE_CW] = false;
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.ROTATE_CCW] = false;
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW] = false;
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW] = false;

        room_templates_parse_generate_door_codes(_room_template_main, _template_class);

        array_push(_final_template_array, struct_copy(_room_template_main));
        break;

      case ROOM_TEMPLATE_CLASS.STAIRS:
        // No stair rooms have any rotations
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.ROTATE_CW] = false;
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.ROTATE_CCW] = false;
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW] = false;
        _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW] = false;

        if (_room_symetry_main == 1) { // Symetrical horizontally
          _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.FLIP_H] = false;
          _room_template_main.RoomTransformationsAllowed[OBJ_TRANSFORMATION.FLIP_HV] = false;
        }

        room_templates_parse_generate_door_codes(_room_template_main, _template_class);

        array_push(_final_template_array, struct_copy(_room_template_main));

        break;

      case ROOM_TEMPLATE_CLASS.MAIN_UPPER:
      case ROOM_TEMPLATE_CLASS.MAIN_LOWER:
        // Go through each combination of rooms that can fit, and for those that do, flipV the 2nd and combine them int the final room template array

        // When both splits have symetry property = 0, then add another copy with the 2nd template flipped horizontally.
        // Note: only templates that have their connections equidistant from room's horizontal half point should have this property.
        // Otherwise you can't just have either the main or 2nd split be horizontally flipped to create a new template since connections won't match.
        // Those rooms have a symetry set to -1

        room_templates_parse_join_halves(_room_templates_temp_count, _room_templates_temp, _main_obj_type_array, _template_class, _room_template_index_main, _room_template_main, _final_template_array, _room_symetry_main);

        break;
    }
  }
}

/// @function room_templates_parse_create(_room_templates_json, _room_templates_temp_count, _room_templates_temp, _main_obj_type_array, _template_class, _main_obj_types, _room_templates_temp_id_list)
/// @desc Creates an empty template for every room of the Tiled file.
/// @param {Struct} _room_templates_json Contents of the Tiled file
/// @param {Real} _room_templates_temp_count Number of templates in the file
/// @param {Array<Struct>} _room_templates_temp Templates that are being built
/// @param {Array<String>} _main_obj_type_array Names of the object lists of this class
/// @param {Enum.ROOM_TEMPLATE_CLASS} _template_class Class of the templates
/// @param {Real} _main_obj_types Number of object lists
/// @param {Id.DsList} _room_templates_temp_id_list Tiled ID of each template, in the same order
function room_templates_parse_create(_room_templates_json, _room_templates_temp_count, _room_templates_temp, _main_obj_type_array, _template_class, _main_obj_types, _room_templates_temp_id_list) {
  // Create Room structures
  for (var _room_template_index = 0; _room_template_index < _room_templates_temp_count; _room_template_index++) {
    var _json_room_obj = _room_templates_json[$ "layers"][0][$ "objects"][_room_template_index];

    var _id = _json_room_obj.id;
    ds_list_add(_room_templates_temp_id_list, _id);

    _room_templates_temp[_room_template_index] = struct_copy(_json_room_obj);
    var _room_template = _room_templates_temp[_room_template_index];

    for (var _layer_index = 0; _layer_index < _main_obj_types; _layer_index++) {
      _room_template[$ _main_obj_type_array[_layer_index]] = array_create(0);
    }

    // create the array holding all 20 sections including main(0), plus objects that are on the section layers
    _room_template[$ "Sections"] = array_create(31);
    for (var _section_index = 0; _section_index <= 30; _section_index++) {
      _room_template[$ "Sections"][_section_index] = {};
      for (var _obj_type_index = 0; _obj_type_index < array_length(global.room_template_obj_types_section[_template_class]); _obj_type_index++) {
        _room_template[$ "Sections"][_section_index][$ global.room_template_obj_types_section[_template_class][_obj_type_index]] = array_create(0);
      }
    }

    var _main_section_ids = get_property_value(_room_template[$ "properties"], "Split_MainSectionIDs");
    if (_main_section_ids != -1) {
      _room_template[$ "Split_MainSectionIDs"] = split_str_to_array(_main_section_ids, ",", true);
      array_insert(_room_template[$ "Split_MainSectionIDs"], 0, 0); // Add 0 to the first index for main section
    }

    switch (_template_class) {
      case ROOM_TEMPLATE_CLASS.MAIN_UPPER:
      case ROOM_TEMPLATE_CLASS.MAIN_LOWER:
        _room_template[$ "SizeIndex"] = (_room_template[$ "height"] == 128 ? ROOM_SIZE._1X1 : ROOM_SIZE._1X2);
        break;
      default:
        _room_template[$ "SizeIndex"] = global.room_size_index[_room_template[$ "width"] / 256][_room_template[$ "height"] / 256];
        break;
    }

    _room_template[$ "RoomTransformationsAllowed"] = array_create(8, true);
  }
}

/// @function room_templates_parse_add_main_objs(_room_templates_json, _room_templates_temp, _main_obj_type_array, _main_obj_types, _room_templates_temp_id_list)
/// @desc Puts the main objects of the Tiled file into their templates.
/// @param {Struct} _room_templates_json Contents of the Tiled file
/// @param {Array<Struct>} _room_templates_temp Templates that are being built
/// @param {Array<String>} _main_obj_type_array Names of the object lists of this class
/// @param {Real} _main_obj_types Number of object lists
/// @param {Id.DsList} _room_templates_temp_id_list Tiled ID of each template, in the same order
/// @return {Bool} True if the caller has to stop here
function room_templates_parse_add_main_objs(_room_templates_json, _room_templates_temp, _main_obj_type_array, _main_obj_types, _room_templates_temp_id_list) {
  // Add main objects to Room structures
  for (var _obj_type_index = 0; _obj_type_index < _main_obj_types; _obj_type_index++) {
    var _obj_type_array = _room_templates_json[$ "layers"][_obj_type_index + 1][$ "objects"]; // Adding 1 because layer 0 in json struct is the Rooms layer

    for (var _obj_index = 0; _obj_index < array_length(_obj_type_array); _obj_index++) {
      var _obj = _obj_type_array[_obj_index];
      var _properties = _obj[$ "properties"];
      var _room_id = get_property_value(_properties, "Room");

      if (_room_id == -1) {
        error_report("Room ID not found for Obj ID: " + string(_obj[$ "id"]), true);
        return true;
      }

      var _room_template_index = ds_list_find_index(_room_templates_temp_id_list, _room_id);
      var _template_obj_array = _room_templates_temp[_room_template_index][$ _main_obj_type_array[_obj_type_index]];
      var _arrey_len = array_length(_template_obj_array);

      room_templates_fix_obj_rotation(_obj);

      // Subtract RoomX and RoomY to place the objects relative to (0,0)
      _obj.x -= _room_templates_json[$ "layers"][0][$ "objects"][_room_template_index].x;
      _obj.y -= _room_templates_json[$ "layers"][0][$ "objects"][_room_template_index].y;

      array_insert(_template_obj_array, _arrey_len, _obj);
    }
  }

  return false;
}

/// @function room_templates_parse_add_section_objs(_room_templates_json, _room_templates_temp, _template_class, _room_templates_temp_id_list)
/// @desc Puts the section objects of the Tiled file into their templates.
/// @param {Struct} _room_templates_json Contents of the Tiled file
/// @param {Array<Struct>} _room_templates_temp Templates that are being built
/// @param {Enum.ROOM_TEMPLATE_CLASS} _template_class Class of the templates
/// @param {Id.DsList} _room_templates_temp_id_list Tiled ID of each template, in the same order
/// @return {Bool} True if the caller has to stop here
function room_templates_parse_add_section_objs(_room_templates_json, _room_templates_temp, _template_class, _room_templates_temp_id_list) {
  switch (_template_class) {
    case ROOM_TEMPLATE_CLASS.MAIN_UPPER:
    case ROOM_TEMPLATE_CLASS.MAIN_LOWER:
    case ROOM_TEMPLATE_CLASS.STAIRS:
    case ROOM_TEMPLATE_CLASS.JAILS:
    case ROOM_TEMPLATE_CLASS.OBSTACLES:
    case ROOM_TEMPLATE_CLASS.SECTIONS:
      for (var _obj_type_index = 0; _obj_type_index < array_length(global.room_template_obj_types_section[_template_class]); _obj_type_index++) {
        for (var _section_class_index = 0; _section_class_index < 5; _section_class_index++) {
          if (_section_class_index > 0 && _template_class != ROOM_TEMPLATE_CLASS.MAIN_UPPER)
            break;

          var _json_section_array = _room_templates_json[$ "layers"][global.room_template_section_layer_index[_template_class]][$ "layers"][_section_class_index][$ "layers"];

          var _obj_type_array = _json_section_array[_obj_type_index][$ "objects"];

          var _objs_on_layer = array_length(_obj_type_array);

          for (var _obj_index = 0; _obj_index < _objs_on_layer; _obj_index++) {
            var _obj = _obj_type_array[_obj_index];
            var _obj_properties = _obj[$ "properties"];
            var _room_id = get_property_value(_obj_properties, "Room");
            if (_room_id == -1) {
              error_report("Room ID not found for Obj ID: " + string(_obj[$ "id"]), true);
              return true;
            }

            var _room_template_index = ds_list_find_index(_room_templates_temp_id_list, _room_id);

            var _room_template = _room_templates_json[$ "layers"][0][$ "objects"][_room_template_index];

            room_templates_fix_obj_rotation(_obj);

            // Subtract RoomX and RoomY to place the objects relative to (0,0)
            _obj.x -= _room_template.x;
            _obj.y -= _room_template.y;

            var _section_index = (_template_class == ROOM_TEMPLATE_CLASS.MAIN_UPPER ? _room_templates_temp[_room_template_index][$ "Split_MainSectionIDs"][_section_class_index] : 0);

            var _template_obj_array = _room_templates_temp[_room_template_index][$ "Sections"][_section_index][$ global.room_template_obj_types_section[_template_class][_obj_type_index]];
            var _arrey_len = array_length(_template_obj_array);
            array_insert(_template_obj_array, _arrey_len, _obj);
          }
        }
      }

      break;
  }

  return false;
}

/// @function room_templates_parse_join_halves(_room_templates_temp_count, _room_templates_temp, _main_obj_type_array, _template_class, _room_template_index_main, _room_template_main, _final_template_array, _room_symetry_main)
/// @desc Joins a half room with every other half that fits and adds the results.
/// @param {Real} _room_templates_temp_count Number of templates in the file
/// @param {Array<Struct>} _room_templates_temp Templates that are being built
/// @param {Array<String>} _main_obj_type_array Names of the object lists of this class
/// @param {Enum.ROOM_TEMPLATE_CLASS} _template_class Class of the templates
/// @param {Real} _room_template_index_main Index of the template
/// @param {Struct} _room_template_main Template to add
/// @param {Array<Struct>} _final_template_array List of finished templates
/// @param {Real} _room_symetry_main Symmetry property of the template, or -1
function room_templates_parse_join_halves(_room_templates_temp_count, _room_templates_temp, _main_obj_type_array, _template_class, _room_template_index_main, _room_template_main, _final_template_array, _room_symetry_main) {
  for (var _room_template_index_2nd = _room_template_index_main; _room_template_index_2nd < _room_templates_temp_count; _room_template_index_2nd++) {
    var _room_template_2nd = _room_templates_temp[_room_template_index_2nd];

    if (_room_template_main[$ "height"] != _room_template_2nd[$ "height"])
      continue;

    // Check if split connections fit
    var _fit = false;
    for (var _main_room_split_connection_index = 0; _main_room_split_connection_index < 2; _main_room_split_connection_index++) {
      var _main_room_connection = _room_template_main[$ "SplitConnections"][_main_room_split_connection_index];

      _fit = false;

      for (var _2nd_room_split_connection_index = 0; _2nd_room_split_connection_index < 2; _2nd_room_split_connection_index++) {
        var _2nd_room_connection = _room_template_2nd[$ "SplitConnections"][_2nd_room_split_connection_index];

        if (_main_room_connection.x == _2nd_room_connection.x && _main_room_connection.y == _2nd_room_connection.y) {
          _fit = true;
          break;
        }
      }

      if (!_fit)
        break;
    }

    if (!_fit)
      continue;

    // Found a 2nd room where connections fit, flipV 2nd room and objs and merge main and 2nd into 1 room

    // Copy room template struct of main template as a new template in global.templates_room. Secondary objs will be added to this one

    var _properties_2nd = _room_template_2nd[$ "properties"];

    var _room_symetry_2nd = get_property_value(_properties_2nd, "Symetry");

    var _add_flip_h_room = (_room_symetry_main == 0 && _room_symetry_2nd == 0);
    var _rooms_to_add = (_add_flip_h_room ? 2 : 1);
    repeat (_rooms_to_add) {
      // When this rooms is connected with itself with no flip, it resembles 32820 and 32847. 11115 doesn't create zones properly, but the other 2 does, so don't create 11115 room with mirror of itself
      if (_room_template_main.id == 11115 && _room_template_2nd.id == 11115 && !_add_flip_h_room)
        continue;

      var _new_template = struct_copy(_room_template_main);

      // Create new struct to hold a copy of the 2nd Room. Then we transform the copy.
      var _room_template_2nd_copy = struct_copy(_room_template_2nd);

      var _2nd_room_flip_type = OBJ_TRANSFORMATION.FLIP_V;
      if (_add_flip_h_room) {
        _2nd_room_flip_type = OBJ_TRANSFORMATION.FLIP_HV;
        _add_flip_h_room = false;
      }

      room_templates_parse_split_room_add_objs(_new_template, _room_template_2nd_copy, _main_obj_type_array, _2nd_room_flip_type, _template_class);

      room_templates_parse_split_room_fix_room(_new_template, _2nd_room_flip_type, _template_class);

      room_templates_parse_generate_door_codes(_new_template, _template_class);

      array_push(_final_template_array, struct_copy(_new_template));

      delete _new_template;
      delete _room_template_2nd_copy;
    }
  }
}

/// @function room_templates_parse_split_room_add_objs(_main_template, _2nd_template, _obj_type_array, _flip_type, _template_class)
/// @desc Adds the flipped objects of a second half to a room template, to make one full room.
/// @param {Struct} _main_template Template that receives the objects
/// @param {Struct} _2nd_template Template of the second half
/// @param {Array<String>} _obj_type_array Names of the object lists to copy
/// @param {Enum.OBJ_TRANSFORMATION} _flip_type How the second half was flipped
/// @param {Enum.ROOM_TEMPLATE_CLASS} _template_class Class of the templates
function room_templates_parse_split_room_add_objs(_main_template, _2nd_template, _obj_type_array, _flip_type, _template_class) {
  var _template_h = _main_template[$ "height"];

  _main_template[$ "height"] *= 2; // Enlarge main template to allow the flipped 2nd room below it

  var _obj_types = array_length(_obj_type_array);

  for (var _obj_type_index = 0; _obj_type_index < _obj_types; _obj_type_index++) {
    var _obj_type = _obj_type_array[_obj_type_index];

    // Flips objs first
    var _obj_array = _2nd_template[$ _obj_type];

    var _new_obj_array = transform_obj_array(_obj_array, _flip_type, _obj_type, 256, _template_h);

    // Add secondary objs to main template
    var _objs = array_length(_new_obj_array);
    for (var _obj_index = 0; _obj_index < _objs; _obj_index++) {
      var _obj = _new_obj_array[_obj_index];
      array_push(_main_template[$ _obj_type], struct_copy(_obj));

      // Shift secondary template objs to new positions
      var _new_obj = _main_template[$ _obj_type][array_length(_main_template[$ _obj_type]) - 1];
      _new_obj.y += _template_h;
    }
  }

  // sections

  var _main_template_main_section = _main_template[$ "Sections"][0];
  var _2nd_template_main_section = _2nd_template[$ "Sections"][0];

  var _section_obj_types = array_length(global.room_template_obj_types_section[_template_class]);

  // Add transformed sections from 2nd template to main template

  var _new_section_ids = array_create(0); // When the 2nd room section is flipped and copied, keep track of the new sections being created. Will be added to _MainTemplate.Split_MainSectionIDs in the end

  for (var _2nd_section_id_index = 1; _2nd_section_id_index <= 4; _2nd_section_id_index++) {
    var _old_section_id = _2nd_template.Split_MainSectionIDs[_2nd_section_id_index];
    if (_old_section_id == 0)
      continue;

    var _section_2nd = _2nd_template[$ "Sections"][_old_section_id];

    var _new_section_id = get_transformed_section_id(_old_section_id, _flip_type);
    var _new_section_main = _main_template[$ "Sections"][_new_section_id];

    for (var _obj_type_index = 0; _obj_type_index < _section_obj_types; _obj_type_index++) {
      var _obj_type = global.room_template_obj_types_section[_template_class][_obj_type_index];

      var _obj_array_2nd = _section_2nd[$ _obj_type];

      var _new_obj_array = transform_obj_array(_obj_array_2nd, _flip_type, _obj_type, 256, _template_h);
      var _objs = array_length(_new_obj_array);

      for (var _obj_index = 0; _obj_index < _objs; _obj_index++) {
        var _obj = _new_obj_array[_obj_index];

        array_push(_new_section_main[$ _obj_type], struct_copy(_obj));

        var _new_obj = _new_section_main[$ _obj_type][array_length(_new_section_main[$ _obj_type]) - 1];

        // Shift obj to new positions
        _new_obj.y += _template_h;
      }
    }

    array_push(_new_section_ids, _new_section_id);
  }

  // At this point, the main template's original sections don't have objs on the bottom half
  // And also the new sections in the main template that were added from 2nd template don't have any items in the top half.
  // So add section 0 objs from either main or 2nd template to fill those areas

  // Add objs to MainTemplate original sections from 2ndTemplate flipped section 0
  for (var _main_section_id_index = 1; _main_section_id_index <= 4; _main_section_id_index++) {
    var _section_id = _main_template.Split_MainSectionIDs[_main_section_id_index];
    if (_section_id == 0)
      continue;

    var _section_main = _main_template[$ "Sections"][_section_id];

    for (var _obj_type_index = 0; _obj_type_index < _section_obj_types; _obj_type_index++) {
      var _obj_type = global.room_template_obj_types_section[_template_class][_obj_type_index];

      var _obj_array_2nd = _2nd_template_main_section[$ _obj_type];

      var _new_obj_array = transform_obj_array(_obj_array_2nd, _flip_type, _obj_type, 256, _template_h);
      var _objs = array_length(_new_obj_array);

      for (var _obj_index = 0; _obj_index < _objs; _obj_index++) {
        var _obj = _new_obj_array[_obj_index];

        array_push(_section_main[$ _obj_type], struct_copy(_obj));

        var _new_obj = _section_main[$ _obj_type][array_length(_section_main[$ _obj_type]) - 1];

        // Shift obj to new positions
        _new_obj.y += _template_h;
      }
    }
  }

  // Add objs to new MainTemplate sections in the top half from main template section 0
  var _new_section_id_count = array_length(_new_section_ids);
  for (var _new_section_id_index = 0; _new_section_id_index < _new_section_id_count; _new_section_id_index++) {
    var _new_section_id = _new_section_ids[_new_section_id_index];

    var _section_main = _main_template[$ "Sections"][_new_section_id];

    for (var _obj_type_index = 0; _obj_type_index < _section_obj_types; _obj_type_index++) {
      var _obj_type = global.room_template_obj_types_section[_template_class][_obj_type_index];

      var _obj_array = _main_template_main_section[$ _obj_type];

      var _objs = array_length(_obj_array);

      for (var _obj_index = 0; _obj_index < _objs; _obj_index++) {
        var _obj = _obj_array[_obj_index];

        array_push(_section_main[$ _obj_type], struct_copy(_obj));
      }
    }
  }

  // Add main objs from 2nd template section 0 to main template section 0
  for (var _obj_type_index = 0; _obj_type_index < _section_obj_types; _obj_type_index++) {
    var _obj_type = global.room_template_obj_types_section[_template_class][_obj_type_index];

    var _obj_array_2nd = _2nd_template_main_section[$ _obj_type];

    var _new_obj_array = transform_obj_array(_obj_array_2nd, _flip_type, _obj_type, 256, _template_h);
    var _objs = array_length(_new_obj_array);

    for (var _obj_index = 0; _obj_index < _objs; _obj_index++) {
      var _obj = _new_obj_array[_obj_index];

      array_push(_main_template_main_section[$ _obj_type], struct_copy(_obj));

      var _new_obj = _main_template_main_section[$ _obj_type][array_length(_main_template_main_section[$ _obj_type]) - 1];

      // Shift obj to new positions
      _new_obj.y += _template_h;
    }
  }

  // Join new section IDs to main section ID array
  _main_template.Split_MainSectionIDs = array_concat(_main_template.Split_MainSectionIDs, _new_section_ids);
  array_sort(_main_template.Split_MainSectionIDs, true);
}

/// @function room_templates_parse_split_room_fix_room(_new_template, _flip_type, _template_class)
/// @desc Joins the walls, doors and carpets of the two halves of a room.
/// @param {Struct} _new_template Template made of two halves
/// @param {Enum.OBJ_TRANSFORMATION} _flip_type How the second half was flipped
/// @param {Enum.ROOM_TEMPLATE_CLASS} _template_class Class of the templates
function room_templates_parse_split_room_fix_room(_new_template, _flip_type, _template_class) {
  room_templates_parse_split_room_combine_walls(_new_template, "WallsUpper");
  if (_template_class == ROOM_TEMPLATE_CLASS.MAIN_LOWER) {
    room_templates_parse_split_room_combine_walls(_new_template, "WallsLower"); // Also combine the lower walls if they exist
  }
  room_templates_parse_split_room_merge_doors(_new_template);
  room_templates_parse_split_room_fix_carpets(_new_template, _flip_type);
}

/// @function room_templates_parse_split_room_combine_walls(_new_template, _wall_type)
/// @desc Joins side walls that touch where the two halves meet.
/// @param {Struct} _new_template Template made of two halves
/// @param {String} _wall_type Name of the wall list, "WallsUpper" or "WallsLower"
function room_templates_parse_split_room_combine_walls(_new_template, _wall_type) {
  // Combine walls that touch/connect rooms into 1 wall

  var _wall_array = _new_template[$ _wall_type];

  var _wall_combined;
  do {
    _wall_combined = false;

    var _walls = array_length(_wall_array);

    for (var _wall_index1 = 0; _wall_index1 < _walls; _wall_index1++) {
      var _wall1 = _wall_array[_wall_index1];

      // Check only walls that connect vertically
      if (_wall1.gid != TEMPLATE_OBJ_GID.WALL_SIDE_L && _wall1.gid != TEMPLATE_OBJ_GID.WALL_SIDE_R && _wall1.gid != TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L && _wall1.gid != TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R)
        continue;

      var _wall1_x1 = _wall1.x;
      var _wall1_y1 = _wall1.y;
      var _wall1_x2 = _wall1_x1 + _wall1.width - 1;
      var _wall1_y2 = _wall1_y1 + _wall1.height - 1;

      for (var _wall_index2 = 0; _wall_index2 < _walls; _wall_index2++) {
        var _wall2 = _wall_array[_wall_index2];

        if (_wall1 == _wall2)
          continue;

        // Check only walls that connect vertically
        if (_wall2.gid != TEMPLATE_OBJ_GID.WALL_SIDE_L && _wall2.gid != TEMPLATE_OBJ_GID.WALL_SIDE_R && _wall2.gid != TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L && _wall2.gid != TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R)
          continue;

        var _wall2_x1 = _wall2.x;
        var _wall2_y1 = _wall2.y;
        var _wall2_x2 = _wall2_x1 + _wall2.width - 1;
        var _wall2_y2 = _wall2_y1 + _wall2.height - 1;

        if (_wall1.gid == _wall2.gid) {
          var _wall1_2_check = (_wall1_y2 == _wall2_y1 - 1);
          var _wall2_1_check = (_wall2_y2 == _wall1_y1 - 1);

          if (_wall1_x1 == _wall2_x1 && _wall1_x2 == _wall2_x2 && (_wall1_2_check || _wall2_1_check)) {
            if (_wall1_2_check) {
              _wall1.height += _wall2.height;
              array_delete(_wall_array, _wall_index2, 1);
            } else if (_wall2_1_check) {
              _wall2.height += _wall1.height;
              array_delete(_wall_array, _wall_index1, 1);
            }
            _wall_combined = true;
            break;
          }
        }
      }

      if (_wall_combined)
        break;
    }
  } until (!_wall_combined);
}

/// @function room_templates_parse_split_room_merge_doors(_new_template)
/// @desc Removes doors that both halves have at the same place.
/// @param {Struct} _new_template Template made of two halves
function room_templates_parse_split_room_merge_doors(_new_template) {
  // Edge doors may overlap after combining, find duplicates and delete them

  var _door_array = _new_template[$ "Doors"];

  var _door_removed;
  do {
    _door_removed = false;

    var _doors = array_length(_door_array);

    for (var _door_index1 = 0; _door_index1 < _doors - 1; _door_index1++) {
      var _door1 = _door_array[_door_index1];

      for (var _door_index2 = _door_index1 + 1; _door_index2 < _doors; _door_index2++) {
        var _door2 = _door_array[_door_index2];

        if (_door1.gid == _door2.gid) {
          if (_door1.x == _door2.x && _door1.y == _door2.y) {
            array_delete(_door_array, _door_index2, 1);
            _door_removed = true;
            break;
          }
        }
      }

      if (_door_removed)
        break;
    }
  } until (!_door_removed);
}

/// @function room_templates_parse_split_room_fix_carpets(_new_template, _flip_type)
/// @desc Updates which doors the carpets lead to, now that the two halves are one room.
/// @param {Struct} _new_template Template made of two halves
/// @param {Enum.OBJ_TRANSFORMATION} _flip_type How the second half was flipped
function room_templates_parse_split_room_fix_carpets(_new_template, _flip_type) {
  var _carpet_array = _new_template[$ "Carpets"];
  var _carpet_count = array_length(_carpet_array);

  if (_carpet_count == 0)
    exit;

  // Find where 2nd template carpets start

  var _2nd_carpets_index = -1;

  var _template_height_half = _new_template.height / 2;

  for (var _carpet_index = 0; _carpet_index < _carpet_count; _carpet_index++) {
    var _carpet = _carpet_array[_carpet_index];

    if (_carpet.y < _template_height_half && _carpet.y + _carpet.height > _template_height_half)
      continue; // Don't look at carpets that are split between both halfs

    if (_carpet.y >= _template_height_half && _2nd_carpets_index == -1) {
      _2nd_carpets_index = _carpet_index;
    }
  }

  var _from_doors_old = array_create(_carpet_count);
  var _to_doors_old = array_create(_carpet_count);
  var _from_doors_new = array_create(_carpet_count);
  var _to_doors_new = array_create(_carpet_count);

  // Convert door codes to array, transform 2nd template codes also
  for (var _carpet_index = 0; _carpet_index < _carpet_count; _carpet_index++) {
    var _carpet = _carpet_array[_carpet_index];
    var _property_array = _carpet[$ "properties"];

    var _doors_from_str = get_property_value(_property_array, "DoorsFrom");
    var _doors_to_str = get_property_value(_property_array, "DoorsTo");

    _from_doors_old[_carpet_index] = _doors_from_str == -1 ? [] : split_str_to_array(_doors_from_str, ",", true);
    _to_doors_old[_carpet_index] = _doors_to_str == -1 ? [] : split_str_to_array(_doors_to_str, ",", true);

    _from_doors_new[_carpet_index] = array_create(0);
    _to_doors_new[_carpet_index] = array_create(0);

    array_copy(_from_doors_new[_carpet_index], 0, _from_doors_old[_carpet_index], 0, array_length(_from_doors_old[_carpet_index]));
    array_copy(_to_doors_new[_carpet_index], 0, _to_doors_old[_carpet_index], 0, array_length(_to_doors_old[_carpet_index]));
  }

  for (var _carpet_index_main = 0; _carpet_index_main < _2nd_carpets_index; _carpet_index_main++) {
    // Copy all From & To door codes from 2nd to main To array
    for (var _carpet_index_2nd = _2nd_carpets_index; _carpet_index_2nd < _carpet_count; _carpet_index_2nd++) {
      _to_doors_new[_carpet_index_main] = array_concat(_to_doors_new[_carpet_index_main], _from_doors_old[_carpet_index_2nd]);

      _to_doors_new[_carpet_index_main] = array_concat(_to_doors_new[_carpet_index_main], _to_doors_old[_carpet_index_2nd]);
    }
  }

  for (var _carpet_index_2nd = _2nd_carpets_index; _carpet_index_2nd < _carpet_count; _carpet_index_2nd++) {
    // Copy all From & To door codes from Main to 2nd To array
    for (var _carpet_index_main = 0; _carpet_index_main < _2nd_carpets_index; _carpet_index_main++) {
      _to_doors_new[_carpet_index_2nd] = array_concat(_to_doors_new[_carpet_index_2nd], _from_doors_old[_carpet_index_main]);

      _to_doors_new[_carpet_index_2nd] = array_concat(_to_doors_new[_carpet_index_2nd], _to_doors_old[_carpet_index_main]);
    }
  }

  // Remove duplicates and set properties with new csv's

  for (var _carpet_index = 0; _carpet_index < _carpet_count; _carpet_index++) {
    var _carpet = _carpet_array[_carpet_index];

    _from_doors_new[_carpet_index] = array_unique(_from_doors_new[_carpet_index]);
    var _from_str = array_to_csv(_from_doors_new[_carpet_index]);
    set_property_value(_carpet[$ "properties"], "DoorsFrom", _from_str);

    _to_doors_new[_carpet_index] = array_unique(_to_doors_new[_carpet_index]);
    var _to_str = array_to_csv(_to_doors_new[_carpet_index]);
    set_property_value(_carpet[$ "properties"], "DoorsTo", _to_str);
  }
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

/// @function room_templates_parse_generate_door_codes(_template, _template_class)
/// @desc Generates the door codes of a template. Each bit stands for one door position, so templates can
/// be matched to a room's doors quickly.
/// @param {Struct} _template Template to update
/// @param {Enum.ROOM_TEMPLATE_CLASS} _template_class Class of the templates
function room_templates_parse_generate_door_codes(_template, _template_class) {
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

  switch (_template_class) { // These template classes don't have zones
    case ROOM_TEMPLATE_CLASS.SPECIAL:
    case ROOM_TEMPLATE_CLASS.SECTIONS:
      exit;
  }

  // Create masks for all zones in each section for each tranform type. If door falls in zone, add a bit, similar to door codes above

  var _main_section_ids_exist = variable_struct_exists(_template, "Split_MainSectionIDs");
  var _main_section_ids = (_main_section_ids_exist ? array_length(_template.Split_MainSectionIDs) : 1);

  var _zone_codes = array_create_3d(4, _main_section_ids, TRANSFORM_TYPES); // Array of door codes for all zones for each section IDs for each transformation types. There should never be more than 4 zones needed per template

  for (var _transform_type = 0; _transform_type < TRANSFORM_TYPES; _transform_type++) {
    if (!_template.RoomTransformationsAllowed[_transform_type])
      continue;

    for (var _main_section_id_index = 0; _main_section_id_index < _main_section_ids; _main_section_id_index++) {
      var _main_section_id = _main_section_ids_exist ? _template.Split_MainSectionIDs[_main_section_id_index] : 0;

      var _sections_array = _template.Sections;
      var _zone_array = _sections_array[_main_section_id].Zones;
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

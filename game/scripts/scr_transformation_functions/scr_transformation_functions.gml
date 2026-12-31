/// @function transform_obj_array(_obj_array, _transform_type, _obj_type, _room_w, _room_h)
/// @desc Flips or rotates every object of a room template.
/// @param {Array} _obj_array Objects to transform
/// @param {Enum.OBJ_TRANSFORMATION} _transform_type Flip or rotation applied to the template
/// @param {String} _obj_type Kind of objects in the array
/// @param {Real} _room_w Room width in pixels
/// @param {Real} _room_h Room height in pixels
/// @return {Array} The transformed copies
function transform_obj_array(_obj_array, _transform_type, _obj_type, _room_w, _room_h) {
  gml_pragma("forceinline");

  var _obj_count = array_length(_obj_array);
  if (_obj_count == 0)
    return _obj_array;

  var _new_array = array_create(0);

  var _new_x, _new_y, _new_w, _new_h, _sb_shift_code;
  for (var _obj_index = 0; _obj_index < _obj_count; _obj_index++) {
    array_push(_new_array, struct_copy(_obj_array[_obj_index]));

    var _old_obj = _obj_array[_obj_index];
    var _old_x = _old_obj.x;
    var _old_y = _old_obj.y;
    var _old_w = _old_obj.width;
    var _old_h = _old_obj.height;

    _new_x = _old_x;
    _new_y = _old_y;
    _new_w = _old_w;
    _new_h = _old_h;

    switch (_transform_type) {
      case OBJ_TRANSFORMATION.FLIP_H:
        _new_x = _room_w - _old_x - _old_w;

        break;

      case OBJ_TRANSFORMATION.FLIP_V:
        _new_y = _room_h - _old_y - _old_h;

        break;

      case OBJ_TRANSFORMATION.FLIP_HV:
        _new_x = _room_w - _old_x - _old_w;
        _new_y = _room_h - _old_y - _old_h;

        break;

      case OBJ_TRANSFORMATION.ROTATE_CW:
        _new_w = _old_h;
        _new_h = _old_w;
        _new_y = _old_x;
        _new_x = _room_h - _old_y - _old_h;

        break;

      case OBJ_TRANSFORMATION.ROTATE_CCW:
        _new_w = _old_h;
        _new_h = _old_w;
        _new_x = _old_y;
        _new_y = _room_w - _old_x - _old_w;

        break;

      case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW:
        _new_w = _old_h;
        _new_h = _old_w;
        _new_x = _room_h - _old_y - _old_h;
        _new_y = _room_w - _old_x - _old_w;

        break;

      case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW:
        _new_w = _old_h;
        _new_h = _old_w;
        _new_x = _old_y;
        _new_y = _old_x;

        break;
    }

    var _properties = _old_obj[$ "properties"];

    // Pots
    var _pot_spawn_dir = get_property_value(_properties, "SpawnDir");
    if (_pot_spawn_dir != -1) {
      var _new_pot_spawn_dir = get_transformed_pot_starting_corner(_pot_spawn_dir, _transform_type);
      set_property_value(_new_array[_obj_index][$ "properties"], "SpawnDir", _new_pot_spawn_dir);
    }

    // Switchboxes
    _sb_shift_code = get_property_value(_properties, "SB");
    if (_sb_shift_code != -1) {
      var _new_shift_code = get_transformed_sb_shift_code(_sb_shift_code, _transform_type);
      set_property_value(_new_array[_obj_index][$ "properties"], "SB", _new_shift_code);
    }

    _sb_shift_code = get_property_value(_properties, "SBShift");
    if (_sb_shift_code != -1) {
      var _new_shift_code = get_transformed_sb_shift_code(_sb_shift_code, _transform_type);
      set_property_value(_new_array[_obj_index][$ "properties"], "SBShift", _new_shift_code);
    }

    // Carpet door codes
    for (var i = 1; i <= 2; i++) {
      var _door_str = (i == 1 ? "DoorsFrom" : "DoorsTo");
      var _doors_csv = get_property_value(_properties, _door_str);
      if (_doors_csv != -1 && _doors_csv != "") {
        var _door_list = csv_to_list(_doors_csv);
        var _door_count = ds_list_size(_door_list);
        var _new_door_str = "";
        for (var j = 0; j < _door_count; j++) {
          var _door_position = _door_list[| j];
          var _new_door_pos = get_transformed_door_position(_door_position, _transform_type);
          _new_door_str += (string(_new_door_pos) + (j < _door_count - 1 ? "," : ""));
        }
        set_property_value(_new_array[_obj_index][$ "properties"], _door_str, _new_door_str);
        ds_list_destroy(_door_list);
      }
    }

    _new_array[_obj_index].x = _new_x;
    _new_array[_obj_index].y = _new_y;
    _new_array[_obj_index].width = _new_w;
    _new_array[_obj_index].height = _new_h;

    var _obj_can_rotate = ds_list_find_index(global.template_objs_that_can_rotate, _obj_type);
    if (_obj_can_rotate != -1)
      _new_array[_obj_index][$ "rotation"] = get_transformed_obj_rotation(_old_obj[$ "rotation"], _transform_type);

    var _old_gid = variable_struct_exists(_old_obj, "gid") ? _old_obj.gid : -1;
    if (_old_gid != -1)
      _new_array[_obj_index][$ "gid"] = get_transformed_obj_gid(_old_gid, _transform_type);
  }

  return _new_array;
}

/// @function get_transformed_obj_gid(_gid, _transform_type)
/// @desc Returns the template object to use once a room is flipped or rotated, such as a right door for a
/// left one.
/// @param {Enum.TEMPLATE_OBJ_GID} _gid Object to transform
/// @param {Enum.OBJ_TRANSFORMATION} _transform_type Flip or rotation applied to the template
/// @return {Real} The new gid
function get_transformed_obj_gid(_gid, _transform_type) {
  var _new_gid = _gid;

  switch (_transform_type) {
    case OBJ_TRANSFORMATION.FLIP_H:
      _new_gid = obj_gid_flip_h(_new_gid, _gid);
      break;

    case OBJ_TRANSFORMATION.FLIP_V:
      _new_gid = obj_gid_flip_v(_new_gid, _gid);
      break;

    case OBJ_TRANSFORMATION.FLIP_HV:
      _new_gid = obj_gid_flip_hv(_new_gid, _gid);
      break;

    case OBJ_TRANSFORMATION.ROTATE_CW:
      _new_gid = obj_gid_rotate_cw(_new_gid, _gid);
      break;

    case OBJ_TRANSFORMATION.ROTATE_CCW:
      _new_gid = obj_gid_rotate_ccw(_new_gid, _gid);
      break;

    case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW:
      _new_gid = obj_gid_flip_h_rotate_cw(_new_gid, _gid);
      break;

    case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW:
      _new_gid = obj_gid_flip_h_rotate_ccw(_new_gid, _gid);
      break;
  }

  return _new_gid;
}

/// @function obj_gid_flip_h(_new_gid, _gid)
/// @desc Gives the template object that replaces another one when a room is mirrored left to right.
/// @param {Enum.TEMPLATE_OBJ_GID} _new_gid Result so far; kept when the object looks the same after the transformation
/// @param {Enum.TEMPLATE_OBJ_GID} _gid Template object to convert
/// @return {Enum.TEMPLATE_OBJ_GID} Result so far; kept when the object looks the same after the transformation
function obj_gid_flip_h(_new_gid, _gid) {
  switch (_gid) {
    case TEMPLATE_OBJ_GID.DOOR_L:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_R;
      break;
    case TEMPLATE_OBJ_GID.DOOR_R:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_L;
      break;

    case TEMPLATE_OBJ_GID.WALL_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TL;
      break;

    case TEMPLATE_OBJ_GID.WALL_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_TL;
      break;

    case TEMPLATE_OBJ_GID.WALL_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_R;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_L;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_R;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_L;
      break;

    case TEMPLATE_OBJ_GID.CARPET_TL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TL;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BL;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TBL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TBR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TBR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TBL;
      break;

    case TEMPLATE_OBJ_GID.MOVING_FLOOR_LEFT:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_RIGHT;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_RIGHT:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_LEFT;
      break;
  }

  return _new_gid;
}

/// @function obj_gid_flip_v(_new_gid, _gid)
/// @desc Gives the template object that replaces another one when a room is mirrored top to bottom.
/// @param {Enum.TEMPLATE_OBJ_GID} _new_gid Result so far; kept when the object looks the same after the transformation
/// @param {Enum.TEMPLATE_OBJ_GID} _gid Template object to convert
/// @return {Enum.TEMPLATE_OBJ_GID} Result so far; kept when the object looks the same after the transformation
function obj_gid_flip_v(_new_gid, _gid) {
  switch (_gid) {
    case TEMPLATE_OBJ_GID.DOOR_T:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_B;
      break;
    case TEMPLATE_OBJ_GID.DOOR_B:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_T;
      break;

    case TEMPLATE_OBJ_GID.WALL_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BR;
      break;

    case TEMPLATE_OBJ_GID.WALL_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_BR;
      break;

    case TEMPLATE_OBJ_GID.WALL_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_T;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_T;
      break;

    case TEMPLATE_OBJ_GID.STAIRS_T:
      _new_gid = TEMPLATE_OBJ_GID.STAIRS_B;
      break;
    case TEMPLATE_OBJ_GID.STAIRS_B:
      _new_gid = TEMPLATE_OBJ_GID.STAIRS_T;
      break;

    case TEMPLATE_OBJ_GID.CARPET_TL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BL;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TL;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TLR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BLR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BLR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TLR;
      break;

    case TEMPLATE_OBJ_GID.MOVING_FLOOR_UP:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_DOWN;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_DOWN:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_UP;
      break;
  }

  return _new_gid;
}

/// @function obj_gid_flip_hv(_new_gid, _gid)
/// @desc Gives the template object that replaces another one when a room is mirrored both ways.
/// @param {Enum.TEMPLATE_OBJ_GID} _new_gid Result so far; kept when the object looks the same after the transformation
/// @param {Enum.TEMPLATE_OBJ_GID} _gid Template object to convert
/// @return {Enum.TEMPLATE_OBJ_GID} Result so far; kept when the object looks the same after the transformation
function obj_gid_flip_hv(_new_gid, _gid) {
  switch (_gid) {
    case TEMPLATE_OBJ_GID.DOOR_L:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_R;
      break;
    case TEMPLATE_OBJ_GID.DOOR_R:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_L;
      break;
    case TEMPLATE_OBJ_GID.DOOR_T:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_B;
      break;
    case TEMPLATE_OBJ_GID.DOOR_B:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_T;
      break;

    case TEMPLATE_OBJ_GID.WALL_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BR;
      break;

    case TEMPLATE_OBJ_GID.WALL_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_BR;
      break;

    case TEMPLATE_OBJ_GID.WALL_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_R;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_L;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_T;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_R;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_L;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_T;
      break;

    case TEMPLATE_OBJ_GID.STAIRS_T:
      _new_gid = TEMPLATE_OBJ_GID.STAIRS_B;
      break;
    case TEMPLATE_OBJ_GID.STAIRS_B:
      _new_gid = TEMPLATE_OBJ_GID.STAIRS_T;
      break;

    case TEMPLATE_OBJ_GID.CARPET_TL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BL;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TL;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TLR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BLR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BLR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TLR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TBL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TBR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TBR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TBL;
      break;

    case TEMPLATE_OBJ_GID.MOVING_FLOOR_LEFT:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_RIGHT;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_RIGHT:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_LEFT;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_UP:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_DOWN;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_DOWN:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_UP;
      break;
  }

  return _new_gid;
}

/// @function obj_gid_rotate_cw(_new_gid, _gid)
/// @desc Gives the template object that replaces another one when a room is turned clockwise.
/// @param {Enum.TEMPLATE_OBJ_GID} _new_gid Result so far; kept when the object looks the same after the transformation
/// @param {Enum.TEMPLATE_OBJ_GID} _gid Template object to convert
/// @return {Enum.TEMPLATE_OBJ_GID} Result so far; kept when the object looks the same after the transformation
function obj_gid_rotate_cw(_new_gid, _gid) {
  switch (_gid) {
    case TEMPLATE_OBJ_GID.DOOR_L:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_T;
      break;
    case TEMPLATE_OBJ_GID.DOOR_R:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_B;
      break;
    case TEMPLATE_OBJ_GID.DOOR_T:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_R;
      break;
    case TEMPLATE_OBJ_GID.DOOR_B:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_L;
      break;

    case TEMPLATE_OBJ_GID.WALL_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TR;
      break;

    case TEMPLATE_OBJ_GID.WALL_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_TR;
      break;

    case TEMPLATE_OBJ_GID.WALL_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_T;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_R;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_L;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_T;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_R;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_L;
      break;

    case TEMPLATE_OBJ_GID.ROLLING_SPIKES_H:
      _new_gid = TEMPLATE_OBJ_GID.ROLLING_SPIKES_V;
      break;
    case TEMPLATE_OBJ_GID.ROLLING_SPIKES_V:
      _new_gid = TEMPLATE_OBJ_GID.ROLLING_SPIKES_H;
      break;

    case TEMPLATE_OBJ_GID.CARPET_H:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_V;
      break;
    case TEMPLATE_OBJ_GID.CARPET_V:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_H;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TL;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BL;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TLR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TBR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BLR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TBL;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TBL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TLR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TBR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BLR;
      break;

    case TEMPLATE_OBJ_GID.MOVING_FLOOR_LEFT:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_UP;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_RIGHT:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_DOWN;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_UP:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_RIGHT;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_DOWN:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_LEFT;
      break;
  }

  return _new_gid;
}

/// @function obj_gid_rotate_ccw(_new_gid, _gid)
/// @desc Gives the template object that replaces another one when a room is turned counterclockwise.
/// @param {Enum.TEMPLATE_OBJ_GID} _new_gid Result so far; kept when the object looks the same after the transformation
/// @param {Enum.TEMPLATE_OBJ_GID} _gid Template object to convert
/// @return {Enum.TEMPLATE_OBJ_GID} Result so far; kept when the object looks the same after the transformation
function obj_gid_rotate_ccw(_new_gid, _gid) {
  switch (_gid) {
    case TEMPLATE_OBJ_GID.DOOR_L:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_B;
      break;
    case TEMPLATE_OBJ_GID.DOOR_R:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_T;
      break;
    case TEMPLATE_OBJ_GID.DOOR_T:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_L;
      break;
    case TEMPLATE_OBJ_GID.DOOR_B:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_R;
      break;

    case TEMPLATE_OBJ_GID.WALL_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BL;
      break;

    case TEMPLATE_OBJ_GID.WALL_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_BL;
      break;

    case TEMPLATE_OBJ_GID.WALL_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_T;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_L;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_R;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_T;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_L;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_R;
      break;

    case TEMPLATE_OBJ_GID.ROLLING_SPIKES_H:
      _new_gid = TEMPLATE_OBJ_GID.ROLLING_SPIKES_V;
      break;
    case TEMPLATE_OBJ_GID.ROLLING_SPIKES_V:
      _new_gid = TEMPLATE_OBJ_GID.ROLLING_SPIKES_H;
      break;

    case TEMPLATE_OBJ_GID.CARPET_H:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_V;
      break;
    case TEMPLATE_OBJ_GID.CARPET_V:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_H;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BL;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TL;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TLR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TBL;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BLR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TBR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TBL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BLR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TBR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TLR;
      break;

    case TEMPLATE_OBJ_GID.MOVING_FLOOR_LEFT:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_DOWN;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_RIGHT:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_UP;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_UP:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_LEFT;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_DOWN:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_RIGHT;
      break;
  }

  return _new_gid;
}

/// @function obj_gid_flip_h_rotate_cw(_new_gid, _gid)
/// @desc Gives the template object that replaces another one when a room is mirrored left to right, then
/// turned clockwise.
/// @param {Enum.TEMPLATE_OBJ_GID} _new_gid Result so far; kept when the object looks the same after the transformation
/// @param {Enum.TEMPLATE_OBJ_GID} _gid Template object to convert
/// @return {Enum.TEMPLATE_OBJ_GID} Result so far; kept when the object looks the same after the transformation
function obj_gid_flip_h_rotate_cw(_new_gid, _gid) {
  switch (_gid) {
    case TEMPLATE_OBJ_GID.DOOR_L:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_B;
      break;
    case TEMPLATE_OBJ_GID.DOOR_R:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_T;
      break;
    case TEMPLATE_OBJ_GID.DOOR_T:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_R;
      break;
    case TEMPLATE_OBJ_GID.DOOR_B:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_L;
      break;

    case TEMPLATE_OBJ_GID.WALL_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BR;
      break;

    case TEMPLATE_OBJ_GID.WALL_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_BR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_TL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_TL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_BR;
      break;

    case TEMPLATE_OBJ_GID.WALL_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_T;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_R;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_L;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_T;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_R;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_L;
      break;

    case TEMPLATE_OBJ_GID.ROLLING_SPIKES_H:
      _new_gid = TEMPLATE_OBJ_GID.ROLLING_SPIKES_V;
      break;
    case TEMPLATE_OBJ_GID.ROLLING_SPIKES_V:
      _new_gid = TEMPLATE_OBJ_GID.ROLLING_SPIKES_H;
      break;

    case TEMPLATE_OBJ_GID.CARPET_H:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_V;
      break;
    case TEMPLATE_OBJ_GID.CARPET_V:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_H;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TL;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TLR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TBR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BLR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TBL;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TBL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BLR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TBR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TLR;
      break;

    case TEMPLATE_OBJ_GID.MOVING_FLOOR_LEFT:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_DOWN;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_RIGHT:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_UP;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_UP:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_RIGHT;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_DOWN:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_LEFT;
      break;
  }

  return _new_gid;
}

/// @function obj_gid_flip_h_rotate_ccw(_new_gid, _gid)
/// @desc Gives the template object that replaces another one when a room is mirrored left to right, then
/// turned counterclockwise.
/// @param {Enum.TEMPLATE_OBJ_GID} _new_gid Result so far; kept when the object looks the same after the transformation
/// @param {Enum.TEMPLATE_OBJ_GID} _gid Template object to convert
/// @return {Enum.TEMPLATE_OBJ_GID} Result so far; kept when the object looks the same after the transformation
function obj_gid_flip_h_rotate_ccw(_new_gid, _gid) {
  switch (_gid) {
    case TEMPLATE_OBJ_GID.DOOR_L:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_T;
      break;
    case TEMPLATE_OBJ_GID.DOOR_R:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_B;
      break;
    case TEMPLATE_OBJ_GID.DOOR_T:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_L;
      break;
    case TEMPLATE_OBJ_GID.DOOR_B:
      _new_gid = TEMPLATE_OBJ_GID.DOOR_R;
      break;

    case TEMPLATE_OBJ_GID.WALL_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_CORNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_CORNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_CORNER_BL;
      break;

    case TEMPLATE_OBJ_GID.WALL_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_INNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_INNER_BL;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_BL:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_TR;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_INNER_TR:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_INNER_BL;
      break;

    case TEMPLATE_OBJ_GID.WALL_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_T;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_L;
      break;
    case TEMPLATE_OBJ_GID.WALL_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_SIDE_R;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L;
      break;
    case TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_L:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_T;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_R:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_B;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_T:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_L;
      break;
    case TEMPLATE_OBJ_GID.WALL_PIT_SIDE_B:
      _new_gid = TEMPLATE_OBJ_GID.WALL_PIT_SIDE_R;
      break;

    case TEMPLATE_OBJ_GID.ROLLING_SPIKES_H:
      _new_gid = TEMPLATE_OBJ_GID.ROLLING_SPIKES_V;
      break;
    case TEMPLATE_OBJ_GID.ROLLING_SPIKES_V:
      _new_gid = TEMPLATE_OBJ_GID.ROLLING_SPIKES_H;
      break;

    case TEMPLATE_OBJ_GID.CARPET_H:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_V;
      break;
    case TEMPLATE_OBJ_GID.CARPET_V:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_H;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BL;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TLR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TBL;
      break;
    case TEMPLATE_OBJ_GID.CARPET_BLR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TBR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TBL:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_TLR;
      break;
    case TEMPLATE_OBJ_GID.CARPET_TBR:
      _new_gid = TEMPLATE_OBJ_GID.CARPET_BLR;
      break;

    case TEMPLATE_OBJ_GID.MOVING_FLOOR_LEFT:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_UP;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_RIGHT:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_DOWN;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_UP:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_LEFT;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_DOWN:
      _new_gid = TEMPLATE_OBJ_GID.MOVING_FLOOR_RIGHT;
      break;
  }

  return _new_gid;
}

/// @function get_transformed_dungeon_grid(_old_grid_x, _old_grid_y, _old_grid_w, _old_grid_h, _transform_type)
/// @desc Flips or rotates an area of the dungeon grid.
/// @param {Real} _old_grid_x Column of the area
/// @param {Real} _old_grid_y Row of the area
/// @param {Real} _old_grid_w Width of the area
/// @param {Real} _old_grid_h Height of the area
/// @param {Enum.OBJ_TRANSFORMATION} _transform_type Flip or rotation applied to the template
/// @return {Array} [x, y, w, h]
function get_transformed_dungeon_grid(_old_grid_x, _old_grid_y, _old_grid_w, _old_grid_h, _transform_type) {
  var _new_grid_x = _old_grid_x;
  var _new_grid_y = _old_grid_y;
  var _new_grid_w = _old_grid_w;
  var _new_grid_h = _old_grid_h;

  switch (_transform_type) {
    case OBJ_TRANSFORMATION.FLIP_H:
      _new_grid_x = DUNGEON_GRID_W - _old_grid_x - _old_grid_w;

      break;

    case OBJ_TRANSFORMATION.FLIP_V:
      _new_grid_y = DUNGEON_GRID_W - _old_grid_y - _old_grid_h;
      break;

    case OBJ_TRANSFORMATION.FLIP_HV:
      _new_grid_x = DUNGEON_GRID_W - _old_grid_x - _old_grid_w;
      _new_grid_y = DUNGEON_GRID_W - _old_grid_y - _old_grid_h;
      break;

    case OBJ_TRANSFORMATION.ROTATE_CW:
      _new_grid_w = _old_grid_h;
      _new_grid_h = _old_grid_w;
      _new_grid_y = _old_grid_x;
      _new_grid_x = DUNGEON_GRID_W - _old_grid_y - _old_grid_h;
      break;

    case OBJ_TRANSFORMATION.ROTATE_CCW:
      _new_grid_w = _old_grid_h;
      _new_grid_h = _old_grid_w;
      _new_grid_x = _old_grid_y;
      _new_grid_y = DUNGEON_GRID_W - _old_grid_x - _old_grid_w;
      break;

    case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW:
      _new_grid_w = _old_grid_h;
      _new_grid_h = _old_grid_w;
      _new_grid_x = DUNGEON_GRID_W - _old_grid_y - _old_grid_h;
      _new_grid_y = DUNGEON_GRID_W - _old_grid_x - _old_grid_w;
      break;

    case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW:
      _new_grid_w = _old_grid_h;
      _new_grid_h = _old_grid_w;
      _new_grid_x = _old_grid_y;
      _new_grid_y = _old_grid_x;
      break;
  }

  return [_new_grid_x, _new_grid_y, _new_grid_w, _new_grid_h];
}

/// @function get_transformed_door_position(_position, _transform_type)
/// @desc Returns where a door position ends up after a transformation.
/// @param {Real} _position Door position, starting at 1
/// @param {Enum.OBJ_TRANSFORMATION} _transform_type Flip or rotation applied to the template
/// @return {Real} The new position, or -1 if none was given
function get_transformed_door_position(_position, _transform_type) {
  if (_position == -1)
    return -1;

  var _new_position = _position;

  switch (_transform_type) {
    case OBJ_TRANSFORMATION.FLIP_H:
      _new_position = door_position_flip_h(_position, _new_position);
      break;

    case OBJ_TRANSFORMATION.FLIP_V:
      _new_position = door_position_flip_v(_position, _new_position);
      break;

    case OBJ_TRANSFORMATION.FLIP_HV:
      _new_position = door_position_flip_hv(_position, _new_position);
      break;

    case OBJ_TRANSFORMATION.ROTATE_CW:
      _new_position = door_position_rotate_cw(_position, _new_position);
      break;

    case OBJ_TRANSFORMATION.ROTATE_CCW:
      _new_position = door_position_rotate_ccw(_position, _new_position);
      break;

    case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW:
      _new_position = door_position_flip_h_rotate_cw(_position, _new_position);
      break;

    case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW:
      _new_position = door_position_flip_h_rotate_ccw(_position, _new_position);
      break;
  }

  if (_transform_type != OBJ_TRANSFORMATION.NONE)
    _new_position += (_position > 12 ? 12 : 0);

  return _new_position;
}

/// @function door_position_flip_h(_position, _new_position)
/// @desc Gets the position a door moves to when the template is flipped horizontally.
/// @param {Real} _position Door position of a room template
/// @param {Real} _new_position Position to return when no case matches
/// @return {Real} Position to return when no case matches
function door_position_flip_h(_position, _new_position) {
  switch (_position) {
    case 1:
    case 13:
      _new_position = 11;
      break;
    case 2:
    case 14:
      _new_position = 10;
      break;
    case 3:
    case 15:
      _new_position = 9;
      break;
    case 4:
    case 16:
      _new_position = 8;
      break;
    case 5:
    case 17:
      _new_position = 7;
      break;
    case 6:
    case 18:
      _new_position = 6;
      break;
    case 7:
    case 19:
      _new_position = 5;
      break;
    case 8:
    case 20:
      _new_position = 4;
      break;
    case 9:
    case 21:
      _new_position = 3;
      break;
    case 10:
    case 22:
      _new_position = 2;
      break;
    case 11:
    case 23:
      _new_position = 1;
      break;
    case 12:
    case 24:
      _new_position = 12;
      break;
  }

  return _new_position;
}

/// @function door_position_flip_v(_position, _new_position)
/// @desc Gets the position a door moves to when the template is flipped vertically.
/// @param {Real} _position Door position of a room template
/// @param {Real} _new_position Position to return when no case matches
/// @return {Real} Position to return when no case matches
function door_position_flip_v(_position, _new_position) {
  switch (_position) {
    case 1:
    case 13:
      _new_position = 5;
      break;
    case 2:
    case 14:
      _new_position = 4;
      break;
    case 3:
    case 15:
      _new_position = 3;
      break;
    case 4:
    case 16:
      _new_position = 2;
      break;
    case 5:
    case 17:
      _new_position = 1;
      break;
    case 6:
    case 18:
      _new_position = 12;
      break;
    case 7:
    case 19:
      _new_position = 11;
      break;
    case 8:
    case 20:
      _new_position = 10;
      break;
    case 9:
    case 21:
      _new_position = 9;
      break;
    case 10:
    case 22:
      _new_position = 8;
      break;
    case 11:
    case 23:
      _new_position = 7;
      break;
    case 12:
    case 24:
      _new_position = 6;
      break;
  }

  return _new_position;
}

/// @function door_position_flip_hv(_position, _new_position)
/// @desc Gets the position a door moves to when the template is flipped both ways.
/// @param {Real} _position Door position of a room template
/// @param {Real} _new_position Position to return when no case matches
/// @return {Real} Position to return when no case matches
function door_position_flip_hv(_position, _new_position) {
  switch (_position) {
    case 1:
    case 13:
      _new_position = 7;
      break;
    case 2:
    case 14:
      _new_position = 8;
      break;
    case 3:
    case 15:
      _new_position = 9;
      break;
    case 4:
    case 16:
      _new_position = 10;
      break;
    case 5:
    case 17:
      _new_position = 11;
      break;
    case 6:
    case 18:
      _new_position = 12;
      break;
    case 7:
    case 19:
      _new_position = 1;
      break;
    case 8:
    case 20:
      _new_position = 2;
      break;
    case 9:
    case 21:
      _new_position = 3;
      break;
    case 10:
    case 22:
      _new_position = 4;
      break;
    case 11:
    case 23:
      _new_position = 5;
      break;
    case 12:
    case 24:
      _new_position = 6;
      break;
  }

  return _new_position;
}

/// @function door_position_rotate_cw(_position, _new_position)
/// @desc Gets the position a door moves to when the template is rotated clockwise.
/// @param {Real} _position Door position of a room template
/// @param {Real} _new_position Position to return when no case matches
/// @return {Real} Position to return when no case matches
function door_position_rotate_cw(_position, _new_position) {
  switch (_position) {
    case 1:
    case 13:
      _new_position = 4;
      break;
    case 2:
    case 14:
      _new_position = 5;
      break;
    case 3:
    case 15:
      _new_position = 6;
      break;
    case 4:
    case 16:
      _new_position = 7;
      break;
    case 5:
    case 17:
      _new_position = 8;
      break;
    case 6:
    case 18:
      _new_position = 9;
      break;
    case 7:
    case 19:
      _new_position = 10;
      break;
    case 8:
    case 20:
      _new_position = 11;
      break;
    case 9:
    case 21:
      _new_position = 12;
      break;
    case 10:
    case 22:
      _new_position = 1;
      break;
    case 11:
    case 23:
      _new_position = 2;
      break;
    case 12:
    case 24:
      _new_position = 3;
      break;
  }

  return _new_position;
}

/// @function door_position_rotate_ccw(_position, _new_position)
/// @desc Gets the position a door moves to when the template is rotated counterclockwise.
/// @param {Real} _position Door position of a room template
/// @param {Real} _new_position Position to return when no case matches
/// @return {Real} Position to return when no case matches
function door_position_rotate_ccw(_position, _new_position) {
  switch (_position) {
    case 1:
    case 13:
      _new_position = 10;
      break;
    case 2:
    case 14:
      _new_position = 11;
      break;
    case 3:
    case 15:
      _new_position = 12;
      break;
    case 4:
    case 16:
      _new_position = 1;
      break;
    case 5:
    case 17:
      _new_position = 2;
      break;
    case 6:
    case 18:
      _new_position = 3;
      break;
    case 7:
    case 19:
      _new_position = 4;
      break;
    case 8:
    case 20:
      _new_position = 5;
      break;
    case 9:
    case 21:
      _new_position = 6;
      break;
    case 10:
    case 22:
      _new_position = 7;
      break;
    case 11:
    case 23:
      _new_position = 8;
      break;
    case 12:
    case 24:
      _new_position = 9;
      break;
  }

  return _new_position;
}

/// @function door_position_flip_h_rotate_cw(_position, _new_position)
/// @desc Gets the position a door moves to when the template is flipped horizontally, then rotated clockwise.
/// @param {Real} _position Door position of a room template
/// @param {Real} _new_position Position to return when no case matches
/// @return {Real} Position to return when no case matches
function door_position_flip_h_rotate_cw(_position, _new_position) {
  switch (_position) {
    case 1:
    case 13:
      _new_position = 2;
      break;
    case 2:
    case 14:
      _new_position = 1;
      break;
    case 3:
    case 15:
      _new_position = 12;
      break;
    case 4:
    case 16:
      _new_position = 11;
      break;
    case 5:
    case 17:
      _new_position = 10;
      break;
    case 6:
    case 18:
      _new_position = 9;
      break;
    case 7:
    case 19:
      _new_position = 8;
      break;
    case 8:
    case 20:
      _new_position = 7;
      break;
    case 9:
    case 21:
      _new_position = 6;
      break;
    case 10:
    case 22:
      _new_position = 5;
      break;
    case 11:
    case 23:
      _new_position = 4;
      break;
    case 12:
    case 24:
      _new_position = 3;
      break;
  }

  return _new_position;
}

/// @function door_position_flip_h_rotate_ccw(_position, _new_position)
/// @desc Gets the position a door moves to when the template is flipped horizontally, then rotated
/// counterclockwise.
/// @param {Real} _position Door position of a room template
/// @param {Real} _new_position Position to return when no case matches
/// @return {Real} Position to return when no case matches
function door_position_flip_h_rotate_ccw(_position, _new_position) {
  switch (_position) {
    case 1:
    case 13:
      _new_position = 8;
      break;
    case 2:
    case 14:
      _new_position = 7;
      break;
    case 3:
    case 15:
      _new_position = 6;
      break;
    case 4:
    case 16:
      _new_position = 5;
      break;
    case 5:
    case 17:
      _new_position = 4;
      break;
    case 6:
    case 18:
      _new_position = 3;
      break;
    case 7:
    case 19:
      _new_position = 2;
      break;
    case 8:
    case 20:
      _new_position = 1;
      break;
    case 9:
    case 21:
      _new_position = 12;
      break;
    case 10:
    case 22:
      _new_position = 11;
      break;
    case 11:
    case 23:
      _new_position = 10;
      break;
    case 12:
    case 24:
      _new_position = 9;
      break;
  }

  return _new_position;
}

/// @function get_transformed_door_location(_location, _transform_type)
/// @desc Returns which side a door is on after a transformation.
/// @param {String} _location Side of the door
/// @param {Enum.OBJ_TRANSFORMATION} _transform_type Flip or rotation applied to the template
/// @return {String} "Left", "Right", "Top" or "Bottom"
function get_transformed_door_location(_location, _transform_type) {
  switch (_transform_type) {
    case OBJ_TRANSFORMATION.FLIP_H:
      switch (_location) {
        case "Left":
          return "Right";
        case "Right":
          return "Left";
      }

      break;

    case OBJ_TRANSFORMATION.FLIP_V:
      switch (_location) {
        case "Bottom":
          return "Top";
        case "Top":
          return "Bottom";
      }

      break;

    case OBJ_TRANSFORMATION.FLIP_HV:
      switch (_location) {
        case "Left":
          return "Right";
        case "Right":
          return "Left";
        case "Bottom":
          return "Top";
        case "Top":
          return "Bottom";
      }

      break;

    case OBJ_TRANSFORMATION.ROTATE_CW:
      switch (_location) {
        case "Left":
          return "Top";
        case "Right":
          return "Bottom";
        case "Bottom":
          return "Left";
        case "Top":
          return "Right";
      }

      break;

    case OBJ_TRANSFORMATION.ROTATE_CCW:
      switch (_location) {
        case "Left":
          return "Bottom";
        case "Right":
          return "Top";
        case "Bottom":
          return "Right";
        case "Top":
          return "Left";
      }
      break;

    case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW:
      switch (_location) {
        case "Left":
          return "Bottom";
        case "Right":
          return "Top";
        case "Bottom":
          return "Left";
        case "Top":
          return "Right";
      }
      break;

    case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW:
      switch (_location) {
        case "Left":
          return "Top";
        case "Right":
          return "Bottom";
        case "Bottom":
          return "Right";
        case "Top":
          return "Left";
      }
      break;
  }

  return _location;
}

/// @function get_transformed_sb_shift_code(_shift_code, _transform_type)
/// @desc Transforms the letters of a switch block shift code.
/// @param {String} _shift_code Code of one or more letters
/// @param {Enum.OBJ_TRANSFORMATION} _transform_type Flip or rotation applied to the template
/// @return {String} The new code
function get_transformed_sb_shift_code(_shift_code, _transform_type) {
  // Shift code can contain multiple letters, go through each and combine new letters into 1 code

  _shift_code = string_upper(_shift_code);

  var _str_len = string_length(_shift_code);
  var _new_shift_code = "";

  for (var _str_chr = 1; _str_chr <= _str_len; _str_chr++) {
    var _chr = string_copy(_shift_code, _str_chr, 1);
    var _new_chr = _chr;

    switch (_transform_type) {
      case OBJ_TRANSFORMATION.FLIP_H:
        switch (_chr) {
          case "L":
            _new_chr = "R";
            break;
          case "R":
            _new_chr = "L";
            break;
        }

        break;

      case OBJ_TRANSFORMATION.FLIP_V:
        switch (_chr) {
          case "U":
            _new_chr = "D";
            break;
          case "D":
            _new_chr = "U";
            break;
        }

        break;

      case OBJ_TRANSFORMATION.FLIP_HV:
        switch (_chr) {
          case "L":
            _new_chr = "R";
            break;
          case "R":
            _new_chr = "L";
            break;
          case "U":
            _new_chr = "D";
            break;
          case "D":
            _new_chr = "U";
            break;
        }

        break;

      case OBJ_TRANSFORMATION.ROTATE_CW:
        switch (_chr) {
          case "L":
            _new_chr = "U";
            break;
          case "R":
            _new_chr = "D";
            break;
          case "U":
            _new_chr = "R";
            break;
          case "D":
            _new_chr = "L";
            break;
        }

        break;

      case OBJ_TRANSFORMATION.ROTATE_CCW:
        switch (_chr) {
          case "L":
            _new_chr = "D";
            break;
          case "R":
            _new_chr = "U";
            break;
          case "U":
            _new_chr = "L";
            break;
          case "D":
            _new_chr = "R";
            break;
        }
        break;

      case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW:
        switch (_chr) {
          case "L":
            _new_chr = "D";
            break;
          case "R":
            _new_chr = "U";
            break;
          case "U":
            _new_chr = "R";
            break;
          case "D":
            _new_chr = "L";
            break;
        }
        break;

      case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW:
        switch (_chr) {
          case "L":
            _new_chr = "U";
            break;
          case "R":
            _new_chr = "D";
            break;
          case "U":
            _new_chr = "L";
            break;
          case "D":
            _new_chr = "R";
            break;
        }
        break;
    }

    _new_shift_code = _new_shift_code + _new_chr;
  }

  return _new_shift_code;
}

/// @function get_transformed_section_id(_section_id, _transform_type)
/// @desc Returns which section a section becomes after a transformation.
/// @param {Real} _section_id Section ID from the room template
/// @param {Enum.OBJ_TRANSFORMATION} _transform_type Flip or rotation applied to the template
/// @return {Real} The new section
function get_transformed_section_id(_section_id, _transform_type) {
  var _new_section_id = _section_id;

  switch (_transform_type) {
    case OBJ_TRANSFORMATION.FLIP_H:
      _new_section_id = section_id_flip_h(_new_section_id, _section_id);
      break;

    case OBJ_TRANSFORMATION.FLIP_V:
      _new_section_id = section_id_flip_v(_new_section_id, _section_id);
      break;

    case OBJ_TRANSFORMATION.FLIP_HV:
      _new_section_id = section_id_flip_hv(_new_section_id, _section_id);
      break;

    case OBJ_TRANSFORMATION.ROTATE_CW:
      _new_section_id = section_id_rotate_cw(_new_section_id, _section_id);
      break;

    case OBJ_TRANSFORMATION.ROTATE_CCW:
      _new_section_id = section_id_rotate_ccw(_new_section_id, _section_id);
      break;

    case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW:
      _new_section_id = section_id_flip_h_rotate_cw(_new_section_id, _section_id);
      break;

    case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW:
      _new_section_id = section_id_flip_h_rotate_ccw(_new_section_id, _section_id);
      break;
  }

  return _new_section_id;
}

/// @function section_id_flip_h(_new_section_id, _section_id)
/// @desc Gets the section a section becomes when the template is flipped horizontally.
/// @param {Real} _new_section_id Section to return when no case matches
/// @param {Real} _section_id Section of a room template
/// @return {Real} Section to return when no case matches
function section_id_flip_h(_new_section_id, _section_id) {
  switch (_section_id) {
    case 1:
      _new_section_id = 3;
      break;
    case 3:
      _new_section_id = 1;
      break;
    case 4:
      _new_section_id = 5;
      break;
    case 5:
      _new_section_id = 4;
      break;
    case 6:
      _new_section_id = 8;
      break;
    case 8:
      _new_section_id = 6;
      break;
    case 9:
      _new_section_id = 10;
      break;
    case 10:
      _new_section_id = 9;
      break;
    case 11:
      _new_section_id = 12;
      break;
    case 12:
      _new_section_id = 11;
      break;
    case 13:
      _new_section_id = 14;
      break;
    case 14:
      _new_section_id = 13;
      break;
    case 15:
      _new_section_id = 16;
      break;
    case 16:
      _new_section_id = 15;
      break;
    case 19:
      _new_section_id = 20;
      break;
    case 20:
      _new_section_id = 19;
      break;
    case 21:
      _new_section_id = 22;
      break;
    case 22:
      _new_section_id = 21;
      break;
    case 23:
      _new_section_id = 24;
      break;
    case 24:
      _new_section_id = 23;
      break;
    case 27:
      _new_section_id = 28;
      break;
    case 28:
      _new_section_id = 27;
      break;
    case 29:
      _new_section_id = 30;
      break;
    case 30:
      _new_section_id = 29;
      break;
  }

  return _new_section_id;
}

/// @function section_id_flip_v(_new_section_id, _section_id)
/// @desc Gets the section a section becomes when the template is flipped vertically.
/// @param {Real} _new_section_id Section to return when no case matches
/// @param {Real} _section_id Section of a room template
/// @return {Real} Section to return when no case matches
function section_id_flip_v(_new_section_id, _section_id) {
  switch (_section_id) {
    case 1:
      _new_section_id = 6;
      break;
    case 6:
      _new_section_id = 1;
      break;
    case 2:
      _new_section_id = 7;
      break;
    case 7:
      _new_section_id = 2;
      break;
    case 3:
      _new_section_id = 8;
      break;
    case 8:
      _new_section_id = 3;
      break;
    case 9:
      _new_section_id = 11;
      break;
    case 11:
      _new_section_id = 9;
      break;
    case 10:
      _new_section_id = 12;
      break;
    case 12:
      _new_section_id = 10;
      break;
    case 13:
      _new_section_id = 15;
      break;
    case 15:
      _new_section_id = 13;
      break;
    case 14:
      _new_section_id = 16;
      break;
    case 16:
      _new_section_id = 14;
      break;
    case 17:
      _new_section_id = 18;
      break;
    case 18:
      _new_section_id = 17;
      break;
    case 21:
      _new_section_id = 23;
      break;
    case 23:
      _new_section_id = 21;
      break;
    case 22:
      _new_section_id = 24;
      break;
    case 24:
      _new_section_id = 22;
      break;
    case 27:
      _new_section_id = 29;
      break;
    case 29:
      _new_section_id = 27;
      break;
    case 28:
      _new_section_id = 30;
      break;
    case 30:
      _new_section_id = 28;
      break;
  }

  return _new_section_id;
}

/// @function section_id_flip_hv(_new_section_id, _section_id)
/// @desc Gets the section a section becomes when the template is flipped both ways.
/// @param {Real} _new_section_id Section to return when no case matches
/// @param {Real} _section_id Section of a room template
/// @return {Real} Section to return when no case matches
function section_id_flip_hv(_new_section_id, _section_id) {
  switch (_section_id) {
    case 1:
      _new_section_id = 8;
      break;
    case 8:
      _new_section_id = 1;
      break;
    case 2:
      _new_section_id = 7;
      break;
    case 7:
      _new_section_id = 2;
      break;
    case 3:
      _new_section_id = 6;
      break;
    case 6:
      _new_section_id = 3;
      break;
    case 4:
      _new_section_id = 5;
      break;
    case 5:
      _new_section_id = 4;
      break;
    case 9:
      _new_section_id = 12;
      break;
    case 12:
      _new_section_id = 9;
      break;
    case 10:
      _new_section_id = 11;
      break;
    case 11:
      _new_section_id = 10;
      break;
    case 13:
      _new_section_id = 16;
      break;
    case 16:
      _new_section_id = 13;
      break;
    case 14:
      _new_section_id = 15;
      break;
    case 15:
      _new_section_id = 14;
      break;
    case 17:
      _new_section_id = 18;
      break;
    case 18:
      _new_section_id = 17;
      break;
    case 19:
      _new_section_id = 20;
      break;
    case 20:
      _new_section_id = 19;
      break;
    case 21:
      _new_section_id = 24;
      break;
    case 24:
      _new_section_id = 21;
      break;
    case 22:
      _new_section_id = 23;
      break;
    case 23:
      _new_section_id = 22;
      break;
    case 27:
      _new_section_id = 30;
      break;
    case 30:
      _new_section_id = 27;
      break;
    case 28:
      _new_section_id = 29;
      break;
    case 29:
      _new_section_id = 28;
      break;
  }

  return _new_section_id;
}

/// @function section_id_rotate_cw(_new_section_id, _section_id)
/// @desc Gets the section a section becomes when the template is rotated clockwise.
/// @param {Real} _new_section_id Section to return when no case matches
/// @param {Real} _section_id Section of a room template
/// @return {Real} Section to return when no case matches
function section_id_rotate_cw(_new_section_id, _section_id) {
  switch (_section_id) {
    case 1:
      _new_section_id = 3;
      break;
    case 2:
      _new_section_id = 5;
      break;
    case 3:
      _new_section_id = 8;
      break;
    case 4:
      _new_section_id = 2;
      break;
    case 5:
      _new_section_id = 7;
      break;
    case 6:
      _new_section_id = 1;
      break;
    case 7:
      _new_section_id = 4;
      break;
    case 8:
      _new_section_id = 6;
      break;
    case 9:
      _new_section_id = 14;
      break;
    case 10:
      _new_section_id = 16;
      break;
    case 11:
      _new_section_id = 13;
      break;
    case 12:
      _new_section_id = 15;
      break;
    case 13:
      _new_section_id = 10;
      break;
    case 14:
      _new_section_id = 12;
      break;
    case 15:
      _new_section_id = 9;
      break;
    case 16:
      _new_section_id = 11;
      break;
    case 17:
      _new_section_id = 20;
      break;
    case 18:
      _new_section_id = 19;
      break;
    case 19:
      _new_section_id = 17;
      break;
    case 20:
      _new_section_id = 18;
      break;
    case 21:
      _new_section_id = 22;
      break;
    case 22:
      _new_section_id = 24;
      break;
    case 23:
      _new_section_id = 21;
      break;
    case 24:
      _new_section_id = 23;
      break;
    case 25:
      _new_section_id = 26;
      break;
    case 26:
      _new_section_id = 25;
      break;
    case 27:
      _new_section_id = 28;
      break;
    case 28:
      _new_section_id = 30;
      break;
    case 29:
      _new_section_id = 27;
      break;
    case 30:
      _new_section_id = 29;
      break;
  }

  return _new_section_id;
}

/// @function section_id_rotate_ccw(_new_section_id, _section_id)
/// @desc Gets the section a section becomes when the template is rotated counterclockwise.
/// @param {Real} _new_section_id Section to return when no case matches
/// @param {Real} _section_id Section of a room template
/// @return {Real} Section to return when no case matches
function section_id_rotate_ccw(_new_section_id, _section_id) {
  switch (_section_id) {
    case 1:
      _new_section_id = 6;
      break;
    case 2:
      _new_section_id = 4;
      break;
    case 3:
      _new_section_id = 1;
      break;
    case 4:
      _new_section_id = 7;
      break;
    case 5:
      _new_section_id = 2;
      break;
    case 6:
      _new_section_id = 8;
      break;
    case 7:
      _new_section_id = 5;
      break;
    case 8:
      _new_section_id = 3;
      break;
    case 9:
      _new_section_id = 15;
      break;
    case 10:
      _new_section_id = 13;
      break;
    case 11:
      _new_section_id = 16;
      break;
    case 12:
      _new_section_id = 14;
      break;
    case 13:
      _new_section_id = 11;
      break;
    case 14:
      _new_section_id = 9;
      break;
    case 15:
      _new_section_id = 12;
      break;
    case 16:
      _new_section_id = 10;
      break;
    case 17:
      _new_section_id = 19;
      break;
    case 18:
      _new_section_id = 20;
      break;
    case 19:
      _new_section_id = 18;
      break;
    case 20:
      _new_section_id = 17;
      break;
    case 21:
      _new_section_id = 23;
      break;
    case 22:
      _new_section_id = 21;
      break;
    case 23:
      _new_section_id = 24;
      break;
    case 24:
      _new_section_id = 22;
      break;
    case 25:
      _new_section_id = 26;
      break;
    case 26:
      _new_section_id = 25;
      break;
    case 27:
      _new_section_id = 29;
      break;
    case 28:
      _new_section_id = 27;
      break;
    case 29:
      _new_section_id = 30;
      break;
    case 30:
      _new_section_id = 28;
      break;
  }

  return _new_section_id;
}

/// @function section_id_flip_h_rotate_cw(_new_section_id, _section_id)
/// @desc Gets the section a section becomes when the template is flipped horizontally, then rotated
/// clockwise.
/// @param {Real} _new_section_id Section to return when no case matches
/// @param {Real} _section_id Section of a room template
/// @return {Real} Section to return when no case matches
function section_id_flip_h_rotate_cw(_new_section_id, _section_id) {
  switch (_section_id) {
    case 1:
      _new_section_id = 8;
      break;
    case 2:
      _new_section_id = 5;
      break;
    case 4:
      _new_section_id = 7;
      break;
    case 5:
      _new_section_id = 2;
      break;
    case 7:
      _new_section_id = 4;
      break;
    case 8:
      _new_section_id = 1;
      break;
    case 9:
      _new_section_id = 16;
      break;
    case 10:
      _new_section_id = 14;
      break;
    case 11:
      _new_section_id = 15;
      break;
    case 12:
      _new_section_id = 13;
      break;
    case 13:
      _new_section_id = 12;
      break;
    case 14:
      _new_section_id = 10;
      break;
    case 15:
      _new_section_id = 11;
      break;
    case 16:
      _new_section_id = 9;
      break;
    case 17:
      _new_section_id = 20;
      break;
    case 18:
      _new_section_id = 19;
      break;
    case 19:
      _new_section_id = 18;
      break;
    case 20:
      _new_section_id = 17;
      break;
    case 21:
      _new_section_id = 24;
      break;
    case 24:
      _new_section_id = 21;
      break;
    case 25:
      _new_section_id = 26;
      break;
    case 26:
      _new_section_id = 25;
      break;
    case 27:
      _new_section_id = 30;
      break;
    case 30:
      _new_section_id = 27;
      break;
  }

  return _new_section_id;
}

/// @function section_id_flip_h_rotate_ccw(_new_section_id, _section_id)
/// @desc Gets the section a section becomes when the template is flipped horizontally, then rotated
/// counterclockwise.
/// @param {Real} _new_section_id Section to return when no case matches
/// @param {Real} _section_id Section of a room template
/// @return {Real} Section to return when no case matches
function section_id_flip_h_rotate_ccw(_new_section_id, _section_id) {
  switch (_section_id) {
    case 2:
      _new_section_id = 4;
      break;
    case 3:
      _new_section_id = 6;
      break;
    case 4:
      _new_section_id = 2;
      break;
    case 5:
      _new_section_id = 7;
      break;
    case 6:
      _new_section_id = 3;
      break;
    case 7:
      _new_section_id = 5;
      break;
    case 9:
      _new_section_id = 13;
      break;
    case 10:
      _new_section_id = 15;
      break;
    case 11:
      _new_section_id = 14;
      break;
    case 12:
      _new_section_id = 16;
      break;
    case 13:
      _new_section_id = 9;
      break;
    case 14:
      _new_section_id = 11;
      break;
    case 15:
      _new_section_id = 10;
      break;
    case 16:
      _new_section_id = 12;
      break;
    case 17:
      _new_section_id = 19;
      break;
    case 18:
      _new_section_id = 20;
      break;
    case 19:
      _new_section_id = 17;
      break;
    case 20:
      _new_section_id = 18;
      break;
    case 22:
      _new_section_id = 23;
      break;
    case 23:
      _new_section_id = 22;
      break;
    case 25:
      _new_section_id = 26;
      break;
    case 26:
      _new_section_id = 25;
      break;
    case 28:
      _new_section_id = 29;
      break;
    case 29:
      _new_section_id = 28;
      break;
  }

  return _new_section_id;
}

/// @function get_transformed_section_id_reversed(_section_id_template, _section_id_needed, _2x1_room)
/// @desc Finds the transformation that turns a template's section into the one needed.
/// @param {Real} _section_id_template Section of the template
/// @param {Real} _section_id_needed Section needed
/// @param {Bool} _2x1_room True if the room is 2x1, which needs different transformations
/// @return {Enum.OBJ_TRANSFORMATION} The transformation, or -1 if it is impossible
function get_transformed_section_id_reversed(_section_id_template, _section_id_needed, _2x1_room) {
  // Given the template section ID, return the transformation required to get the section ID needed. _2x1 is boolean if room is a 2x1 room since that requires different transformations needed
  // If return -1, then needed section is not possible to get from the Template section given.
  // The code that called this function would then try the next main section ID in the template until this function returns the correct transformation

  switch (_section_id_template) {
    case 1:
      if (_2x1_room) {
        switch (_section_id_needed) {
          case 1:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW;
          case 3:
            return OBJ_TRANSFORMATION.ROTATE_CW;
          case 6:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
          case 8:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW;
        }
      } else {
        switch (_section_id_needed) {
          case 3:
            return OBJ_TRANSFORMATION.FLIP_H;
          case 6:
            return OBJ_TRANSFORMATION.FLIP_V;
          case 8:
            return OBJ_TRANSFORMATION.FLIP_HV;
        }
      }
      break;

    case 2:
      if (_2x1_room) {
        switch (_section_id_needed) {
          case 4:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
          case 5:
            return OBJ_TRANSFORMATION.ROTATE_CW;
        }
      } else {
        switch (_section_id_needed) {
          case 4:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
          case 5:
            return OBJ_TRANSFORMATION.ROTATE_CW;
          case 7:
            return OBJ_TRANSFORMATION.FLIP_V;
        }
      }
      break;

    case 3:
      if (_2x1_room) {
        switch (_section_id_needed) {
          case 1:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
          case 3:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW;
          case 6:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW;
          case 8:
            return OBJ_TRANSFORMATION.ROTATE_CW;
        }
      } else {
        switch (_section_id_needed) {
          case 1:
            return OBJ_TRANSFORMATION.FLIP_H;
          case 6:
            return OBJ_TRANSFORMATION.FLIP_HV;
          case 8:
            return OBJ_TRANSFORMATION.FLIP_V;
        }
      }
      break;

    case 4:
      switch (_section_id_needed) {
        case 2:
          return OBJ_TRANSFORMATION.ROTATE_CW;
        case 5:
          return OBJ_TRANSFORMATION.FLIP_H;
        case 7:
          return OBJ_TRANSFORMATION.ROTATE_CCW;
      }
      break;

    case 5:
      switch (_section_id_needed) {
        case 2:
          return OBJ_TRANSFORMATION.ROTATE_CCW;
        case 4:
          return OBJ_TRANSFORMATION.FLIP_H;
        case 7:
          return OBJ_TRANSFORMATION.ROTATE_CW;
      }
      break;

    case 6:
      if (_2x1_room) {
        switch (_section_id_needed) {
          case 1:
            return OBJ_TRANSFORMATION.ROTATE_CW;
          case 3:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW;
          case 6:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW;
          case 8:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
        }
      } else {
        switch (_section_id_needed) {
          case 1:
            return OBJ_TRANSFORMATION.FLIP_V;
          case 3:
            return OBJ_TRANSFORMATION.FLIP_HV;
          case 8:
            return OBJ_TRANSFORMATION.FLIP_H;
        }
      }
      break;

    case 7:
      if (_2x1_room) {
        switch (_section_id_needed) {
          case 4:
            return OBJ_TRANSFORMATION.ROTATE_CW;
          case 5:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
        }
      } else {
        switch (_section_id_needed) {
          case 2:
            return OBJ_TRANSFORMATION.FLIP_V;
          case 4:
            return OBJ_TRANSFORMATION.ROTATE_CW;
          case 5:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
        }
      }
      break;

    case 8:
      if (_2x1_room) {
        switch (_section_id_needed) {
          case 1:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW;
          case 3:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
          case 6:
            return OBJ_TRANSFORMATION.ROTATE_CW;
          case 8:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW;
        }
      } else {
        switch (_section_id_needed) {
          case 1:
            return OBJ_TRANSFORMATION.FLIP_HV;
          case 3:
            return OBJ_TRANSFORMATION.FLIP_V;
          case 6:
            return OBJ_TRANSFORMATION.FLIP_H;
        }
      }
      break;

    case 9:
      if (_2x1_room) {
        switch (_section_id_needed) {
          case 13:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW;
          case 14:
            return OBJ_TRANSFORMATION.ROTATE_CW;
          case 15:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
          case 16:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW;
        }
      } else {
        switch (_section_id_needed) {
          case 10:
            return OBJ_TRANSFORMATION.FLIP_H;
          case 11:
            return OBJ_TRANSFORMATION.FLIP_V;
          case 12:
            return OBJ_TRANSFORMATION.FLIP_HV;
          case 13:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW;
          case 14:
            return OBJ_TRANSFORMATION.ROTATE_CW;
          case 15:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
          case 16:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW;
        }
      }
      break;

    case 10:
      if (_2x1_room) {
        switch (_section_id_needed) {
          case 13:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
          case 14:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW;
          case 15:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW;
          case 16:
            return OBJ_TRANSFORMATION.ROTATE_CW;
        }
      } else {
        switch (_section_id_needed) {
          case 9:
            return OBJ_TRANSFORMATION.FLIP_H;
          case 11:
            return OBJ_TRANSFORMATION.FLIP_HV;
          case 12:
            return OBJ_TRANSFORMATION.FLIP_V;
          case 13:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
          case 14:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW;
          case 15:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW;
          case 16:
            return OBJ_TRANSFORMATION.ROTATE_CW;
        }
      }
      break;

    case 11:
      if (_2x1_room) {
        switch (_section_id_needed) {
          case 13:
            return OBJ_TRANSFORMATION.ROTATE_CW;
          case 14:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW;
          case 15:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW;
          case 16:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
        }
      } else {
        switch (_section_id_needed) {
          case 9:
            return OBJ_TRANSFORMATION.FLIP_V;
          case 10:
            return OBJ_TRANSFORMATION.FLIP_HV;
          case 12:
            return OBJ_TRANSFORMATION.FLIP_H;
          case 13:
            return OBJ_TRANSFORMATION.ROTATE_CW;
          case 14:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW;
          case 15:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW;
          case 16:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
        }
      }
      break;

    case 12:
      if (_2x1_room) {
        switch (_section_id_needed) {
          case 13:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW;
          case 14:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
          case 15:
            return OBJ_TRANSFORMATION.ROTATE_CW;
          case 16:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW;
        }
      } else {
        switch (_section_id_needed) {
          case 9:
            return OBJ_TRANSFORMATION.FLIP_HV;
          case 10:
            return OBJ_TRANSFORMATION.FLIP_V;
          case 11:
            return OBJ_TRANSFORMATION.FLIP_H;
          case 13:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW;
          case 14:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
          case 15:
            return OBJ_TRANSFORMATION.ROTATE_CW;
          case 16:
            return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW;
        }
      }
      break;

    case 13:
      switch (_section_id_needed) {
        case 9:
          return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW;
        case 10:
          return OBJ_TRANSFORMATION.ROTATE_CW;
        case 11:
          return OBJ_TRANSFORMATION.ROTATE_CCW;
        case 12:
          return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW;
        case 14:
          return OBJ_TRANSFORMATION.FLIP_H;
        case 15:
          return OBJ_TRANSFORMATION.FLIP_V;
        case 16:
          return OBJ_TRANSFORMATION.FLIP_HV;
      }
      break;

    case 14:
      switch (_section_id_needed) {
        case 9:
          return OBJ_TRANSFORMATION.ROTATE_CCW;
        case 10:
          return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW;
        case 11:
          return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW;
        case 12:
          return OBJ_TRANSFORMATION.ROTATE_CW;
        case 13:
          return OBJ_TRANSFORMATION.FLIP_H;
        case 15:
          return OBJ_TRANSFORMATION.FLIP_HV;
        case 16:
          return OBJ_TRANSFORMATION.FLIP_V;
      }
      break;

    case 15:
      switch (_section_id_needed) {
        case 9:
          return OBJ_TRANSFORMATION.ROTATE_CW;
        case 10:
          return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW;
        case 11:
          return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW;
        case 12:
          return OBJ_TRANSFORMATION.ROTATE_CCW;
        case 13:
          return OBJ_TRANSFORMATION.FLIP_V;
        case 14:
          return OBJ_TRANSFORMATION.FLIP_HV;
        case 16:
          return OBJ_TRANSFORMATION.FLIP_H;
      }
      break;

    case 16:
      switch (_section_id_needed) {
        case 9:
          return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW;
        case 10:
          return OBJ_TRANSFORMATION.ROTATE_CCW;
        case 11:
          return OBJ_TRANSFORMATION.ROTATE_CW;
        case 12:
          return OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW;
        case 13:
          return OBJ_TRANSFORMATION.FLIP_HV;
        case 14:
          return OBJ_TRANSFORMATION.FLIP_V;
        case 15:
          return OBJ_TRANSFORMATION.FLIP_H;
      }
      break;

    case 17:
      if (_2x1_room) {
        switch (_section_id_needed) {
          case 19:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
          case 20:
            return OBJ_TRANSFORMATION.ROTATE_CW;
        }
      } else {
        switch (_section_id_needed) {
          case 18:
            return OBJ_TRANSFORMATION.FLIP_V;
          case 19:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
          case 20:
            return OBJ_TRANSFORMATION.ROTATE_CW;
        }
      }
      break;

    case 18:
      if (_2x1_room) {
        switch (_section_id_needed) {
          case 19:
            return OBJ_TRANSFORMATION.ROTATE_CW;
          case 20:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
        }
      } else {
        switch (_section_id_needed) {
          case 17:
            return OBJ_TRANSFORMATION.FLIP_V;
          case 19:
            return OBJ_TRANSFORMATION.ROTATE_CW;
          case 20:
            return OBJ_TRANSFORMATION.ROTATE_CCW;
        }
      }
      break;

    case 19:
      switch (_section_id_needed) {
        case 17:
          return OBJ_TRANSFORMATION.ROTATE_CW;
        case 18:
          return OBJ_TRANSFORMATION.ROTATE_CCW;
        case 20:
          return OBJ_TRANSFORMATION.FLIP_H;
      }
      break;

    case 20:
      switch (_section_id_needed) {
        case 17:
          return OBJ_TRANSFORMATION.ROTATE_CCW;
        case 18:
          return OBJ_TRANSFORMATION.ROTATE_CW;
        case 19:
          return OBJ_TRANSFORMATION.FLIP_H;
      }
      break;

    case 21:
      switch (_section_id_needed) {
        case 22:
          return OBJ_TRANSFORMATION.FLIP_H;
        case 23:
          return OBJ_TRANSFORMATION.FLIP_V;
        case 24:
          return OBJ_TRANSFORMATION.FLIP_HV;
      }
      break;

    case 22:
      switch (_section_id_needed) {
        case 21:
          return OBJ_TRANSFORMATION.FLIP_H;
        case 23:
          return OBJ_TRANSFORMATION.FLIP_HV;
        case 24:
          return OBJ_TRANSFORMATION.FLIP_V;
      }
      break;

    case 23:
      switch (_section_id_needed) {
        case 21:
          return OBJ_TRANSFORMATION.FLIP_V;
        case 22:
          return OBJ_TRANSFORMATION.FLIP_HV;
        case 24:
          return OBJ_TRANSFORMATION.FLIP_H;
      }
      break;

    case 24:
      switch (_section_id_needed) {
        case 21:
          return OBJ_TRANSFORMATION.FLIP_HV;
        case 22:
          return OBJ_TRANSFORMATION.FLIP_V;
        case 23:
          return OBJ_TRANSFORMATION.FLIP_H;
      }
      break;

    case 25:
      switch (_section_id_needed) {
        case 26:
          return OBJ_TRANSFORMATION.ROTATE_CW;
      }
      break;

    case 26:
      switch (_section_id_needed) {
        case 25:
          return OBJ_TRANSFORMATION.ROTATE_CW;
      }
      break;

    case 27:
      switch (_section_id_needed) {
        case 28:
          return OBJ_TRANSFORMATION.FLIP_H;
        case 29:
          return OBJ_TRANSFORMATION.FLIP_V;
        case 30:
          return OBJ_TRANSFORMATION.FLIP_HV;
      }
      break;

    case 28:
      switch (_section_id_needed) {
        case 27:
          return OBJ_TRANSFORMATION.FLIP_H;
        case 29:
          return OBJ_TRANSFORMATION.FLIP_HV;
        case 30:
          return OBJ_TRANSFORMATION.FLIP_V;
      }
      break;

    case 29:
      switch (_section_id_needed) {
        case 27:
          return OBJ_TRANSFORMATION.FLIP_V;
        case 28:
          return OBJ_TRANSFORMATION.FLIP_HV;
        case 30:
          return OBJ_TRANSFORMATION.FLIP_H;
      }
      break;

    case 30:
      switch (_section_id_needed) {
        case 27:
          return OBJ_TRANSFORMATION.FLIP_HV;
        case 28:
          return OBJ_TRANSFORMATION.FLIP_V;
        case 29:
          return OBJ_TRANSFORMATION.FLIP_H;
      }
      break;
  }

  return -1;
}

/// @function section_family_check(_section1, _section2)
/// @desc Checks whether two sections have the same shape and only differ by a transformation. For
/// example, 1, 3, 6 and 8 are one family.
/// @param {Real} _section1 First section
/// @param {Real} _section2 Second section
/// @return {Bool} True if they do
function section_family_check(_section1, _section2) {
  // Checks if both sections are part of the same section family, ex: 1,3,6,8 are the same family, so is 9-16, etc

  if ((_section1 == 1 || _section1 == 3 || _section1 == 6 || _section1 == 8) && (_section2 == 1 || _section2 == 3 || _section2 == 6 || _section2 == 8))
    return true;
  if ((_section1 == 2 || _section1 == 4 || _section1 == 5 || _section1 == 7) && (_section2 == 2 || _section2 == 4 || _section2 == 5 || _section2 == 7))
    return true;
  if (_section1 >= 9 && _section1 <= 16 && _section2 >= 9 && _section2 <= 16)
    return true;
  if (_section1 >= 17 && _section1 <= 20 && _section2 >= 17 && _section2 <= 20)
    return true;
  if (_section1 >= 21 && _section1 <= 24 && _section2 >= 21 && _section2 <= 24)
    return true;
  if (_section1 >= 25 && _section1 <= 26 && _section2 >= 25 && _section2 <= 26)
    return true;
  if (_section1 >= 27 && _section1 <= 30 && _section2 >= 27 && _section2 <= 30)
    return true;

  return false;
}

/// @function get_transformed_obj_rotation(_rotation, _transform_type)
/// @desc Returns the rotation of an object after a transformation.
/// @param {Real} _rotation Angle in degrees
/// @param {Enum.OBJ_TRANSFORMATION} _transform_type Flip or rotation applied to the template
/// @return {Real} Angle in degrees
function get_transformed_obj_rotation(_rotation, _transform_type) {
  var _new_rotation = _rotation;

  switch (_transform_type) {
    case OBJ_TRANSFORMATION.FLIP_H:
      switch (_rotation) {
        case 90:
          return -90;
        case -90:
          return 90;
      }

      break;

    case OBJ_TRANSFORMATION.FLIP_V:
      switch (_rotation) {
        case 0:
          return 180;
        case 180:
          return 0;
      }

      break;

    case OBJ_TRANSFORMATION.FLIP_HV:
      switch (_rotation) {
        case 0:
          return 180;
        case 90:
          return -90;
        case -90:
          return 90;
        case 180:
          return 0;
      }

      break;

    case OBJ_TRANSFORMATION.ROTATE_CW:
      switch (_rotation) {
        case 0:
          return 90;
        case 90:
          return 180;
        case -90:
          return 0;
        case 180:
          return -90;
      }

      break;

    case OBJ_TRANSFORMATION.ROTATE_CCW:
      switch (_rotation) {
        case 0:
          return -90;
        case 90:
          return 0;
        case -90:
          return 180;
        case 180:
          return 90;
      }
      break;

    case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW:
      switch (_rotation) {
        case 0:
          return 90;
        case 90:
          return 0;
        case -90:
          return 180;
        case 180:
          return -90;
      }
      break;

    case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW:
      switch (_rotation) {
        case 0:
          return -90;
        case 90:
          return 180;
        case -90:
          return 0;
        case 180:
          return 90;
      }
      break;
  }

  return _new_rotation;
}

/// @function get_transformed_pot_starting_corner(_pot_spawn_dir, _transform_type)
/// @desc Returns the direction a pot group fills in after a transformation.
/// @param {String} _pot_spawn_dir Direction in the template
/// @param {Enum.OBJ_TRANSFORMATION} _transform_type Flip or rotation applied to the template
/// @return {String} "L", "R", "U" or "D"
function get_transformed_pot_starting_corner(_pot_spawn_dir, _transform_type) {
  switch (_transform_type) {
    case OBJ_TRANSFORMATION.FLIP_H:
      switch (_pot_spawn_dir) {
        case "L":
          return "R";
        case "R":
          return "L";
      }

      break;

    case OBJ_TRANSFORMATION.FLIP_V:
      switch (_pot_spawn_dir) {
        case "D":
          return "U";
        case "U":
          return "D";
      }

      break;

    case OBJ_TRANSFORMATION.FLIP_HV:
      switch (_pot_spawn_dir) {
        case "L":
          return "R";
        case "R":
          return "L";
        case "D":
          return "U";
        case "U":
          return "D";
      }

      break;

    case OBJ_TRANSFORMATION.ROTATE_CW:
      switch (_pot_spawn_dir) {
        case "L":
          return "U";
        case "R":
          return "D";
        case "D":
          return "L";
        case "U":
          return "R";
      }

      break;

    case OBJ_TRANSFORMATION.ROTATE_CCW:
      switch (_pot_spawn_dir) {
        case "L":
          return "D";
        case "R":
          return "U";
        case "D":
          return "R";
        case "U":
          return "L";
      }
      break;

    case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW:
      switch (_pot_spawn_dir) {
        case "L":
          return "D";
        case "R":
          return "U";
        case "D":
          return "L";
        case "U":
          return "R";
      }
      break;

    case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW:
      switch (_pot_spawn_dir) {
        case "L":
          return "U";
        case "R":
          return "D";
        case "D":
          return "R";
        case "U":
          return "L";
      }
      break;
  }

  return _pot_spawn_dir;
}

/// @function transformation_str(_trans)
/// @desc Returns the name of a transformation, for debugging.
/// @param {Enum.OBJ_TRANSFORMATION} _trans Transformation to name
/// @return {String} The name
function transformation_str(_trans) {
  switch (_trans) {
    case OBJ_TRANSFORMATION.NONE:
      return "None";
    case OBJ_TRANSFORMATION.FLIP_H:
      return "FlipH";
    case OBJ_TRANSFORMATION.FLIP_V:
      return "FlipV";
    case OBJ_TRANSFORMATION.FLIP_HV:
      return "FlipHV";
    case OBJ_TRANSFORMATION.ROTATE_CW:
      return "RotateCW";
    case OBJ_TRANSFORMATION.ROTATE_CCW:
      return "RotateCCW";
    case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CW:
      return "FlipHRotateCW";
    case OBJ_TRANSFORMATION.FLIP_H_ROTATE_CCW:
      return "FlipHRotateCCW";
  }
}

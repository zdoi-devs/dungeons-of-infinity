// Feather disable GM2064

/// @function platform_verify(_room_index, _in_section, _unused_zone, [_max_tile_w])
/// @desc Finds a free platform in the room's template and stores its area in global.altar_data. Altars
/// and shops both stand on platforms.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Bool} _in_section True to stay inside the room's active section
/// @param {Real} _unused_zone Index of the zone the object must be placed in, or -1 for anywhere
/// @param {Real} [_max_tile_w] Maximum width in tiles
/// @return {Bool} True if one fits
function platform_verify(_room_index, _in_section, _unused_zone, _max_tile_w = 14) {
  // Altars are now part of the Platform family. Platforms can be altars, floor shops, etc.
  // Code below still says Altar for everything, but think of the following as Platforms
  // Check all altars in template and set dimensions into global.altar_data if valid

  var _altars_array = CURRENT_ROOM.Template[$ "Sections"][CURRENT_ROOM.Section_ID][$ "Altars"];

  var _altars_in_template = array_length(_altars_array);

  if (_altars_in_template == 0)
    return false;

  var _altars_list = ds_list_create_sequence_shuffled(0, _altars_in_template - 1);

  var _altar_valid = false;

  var _collisions, _altar_x2, _altar_x1, _option_stick_left, _option_stick_right, _altar_y2, _altar_y1, _altar_in_section;
  for (var _altar_list_index = 0; _altar_list_index < _altars_in_template; _altar_list_index++) {
    var _altar_index = _altars_list[| _altar_list_index];
    var _altar = _altars_array[_altar_index];

    if (_altar[$ "rotation"] != 0)
      continue;

    _altar_valid = false;

    _altar_x1 = CURRENT_ROOM.x + _altar.x;
    _altar_y1 = CURRENT_ROOM.y + _altar.y;
    var _altar_w = _altar.width;
    var _altar_h = _altar.height;

    // Apply transformations if any
    var _xywh_list = ds_list_create();
    ds_list_add(_xywh_list, _altar_x1, _altar_y1, _altar_w, _altar_h);
    transform_obj(_room_index, _altar, _xywh_list);
    _altar_x1 = _xywh_list[| 0];
    _altar_y1 = _xywh_list[| 1];
    _altar_w = _xywh_list[| 2];
    _altar_h = _xywh_list[| 3];
    ds_list_destroy(_xywh_list);

    _altar_x2 = _altar_x1 + _altar_w - 1;
    _altar_y2 = _altar_y1 + _altar_h - 1;

    _altar_in_section = in_section_area(_room_index, _altar_x1, _altar_y1, CURRENT_ROOM.Section_ID, true);
    if ((!_in_section && _altar_in_section) || (_in_section && !_altar_in_section))
      continue;

    if (in_unused_zone(_room_index, _unused_zone, _altar) == OBJ_IN_UNUSED_ZONE.OUTSIDE)
      continue;

    _option_stick_left = true;
    _option_stick_right = true;

    var _door_collision_list = ds_list_create();
    _collisions = collision_rectangle_list(_altar_x1 - 24, _altar_y1, _altar_x2 + 24, _altar_y2, obj_door, false, true, _door_collision_list, false);

    // Check Left and Right side doors first, shift the altar if collisions
    for (var _door_index = 0; _door_index < _collisions; _door_index++) {
      var _door_inst = _door_collision_list[| _door_index];

      // We need to check the section of the doors, because if door is in opposite section from altar, no need to worry about collision
      var _door_in_section = in_section_area(_room_index, _door_inst.x, _door_inst.y, CURRENT_ROOM.Section_ID, true);
      if (_door_in_section != _altar_in_section)
        continue;

      switch (_door_inst.Location) {
        case "Left":
          _altar_x1 = _door_inst.x + 48;
          _option_stick_left = false;
          break;

        case "Right":
          _altar_x2 = _door_inst.x - 23;
          _option_stick_right = false;
          break;
      }
    }

    // Check doors above now
    var _check_door_collisions = true;
    while (_check_door_collisions) {
      ds_list_clear(_door_collision_list);
      _collisions = collision_rectangle_list(_altar_x1, _altar_y1 - 24, _altar_x2, _altar_y2, obj_door, false, true, _door_collision_list, false);
      _check_door_collisions = false;

      for (var _door_index = 0; _door_index < _collisions; _door_index++) {
        var _door_inst = _door_collision_list[| _door_index];

        // We need to check the section of the doors, because if door is in opposite section from altar, no need to worry about collision
        var _door_in_section = in_section_area(_room_index, _door_inst.x, _door_inst.y, CURRENT_ROOM.Section_ID, true);
        if (_door_in_section != _altar_in_section)
          continue;

        switch (_door_inst.Location) {
          case "Top":
            var _door_center_x = _door_inst.x + 16;
            var _dist_from_x1 = abs(_door_center_x - _altar_x1);
            var _dist_from_x2 = abs(_door_center_x - _altar_x2);

            if (abs(_dist_from_x2 - _dist_from_x1) <= 1) {
              if (flip_coin_bool()) {
                _altar_x1 = _door_inst.x + 32;
                _check_door_collisions = true;
                _option_stick_left = false;
              } else {
                _altar_x2 = _door_inst.x - 1;
                _check_door_collisions = true;
                _option_stick_right = false;
              }
            } else if (_dist_from_x1 < _dist_from_x2) {
              _altar_x1 = _door_inst.x + 32;
              _check_door_collisions = true;
              _option_stick_left = false;
            } else if (_dist_from_x2 < _dist_from_x1) {
              _altar_x2 = _door_inst.x - 1;
              _check_door_collisions = true;
              _option_stick_right = false;
            }

            break;
        }

        if (_check_door_collisions)
          break;
      }
    }

    ds_list_destroy(_door_collision_list);

    // After all the transformations, the altar might be less than 8 tiles wide which is too small. If it is go to next altar
    if (_altar_x2 - _altar_x1 + 1 < 64)
      continue;

    if (used_space_conflict(_room_index, _altar_x1 - 16, _altar_y1, _altar_x2 + 16, _altar_y2 + 16, USED_SPACE_TYPE.OBJ, _altar_in_section))
      continue;

    _altar_valid = true;
    break;
  }

  if (!_altar_valid)
    return false;

  // Make width a multiple of 16 so treasures are alligned
  var _altar_w = floor((_altar_x2 - _altar_x1 + 1) / 16) * 16;
  var _altar_tile_w = _altar_w / 8;
  var _new_altar_tile_w = min(_max_tile_w, irandom_range(4, _altar_tile_w / 2) * 2); // This creates widths that are multiples of 2, starting at 8 tiles wide
  var _new_altar_w = _new_altar_tile_w * 8;

  var _altar_x;
  if (_option_stick_left && !_option_stick_right)
    _altar_x = _altar_x1;
  else if (_option_stick_right && !_option_stick_left)
    _altar_x = _altar_x2 - _new_altar_w + 1;
  else
    _altar_x = _altar_x1 + ((_altar_w - _new_altar_w) / 2);

  _altar_w = _new_altar_w;
  var _altar_h = _altar_y2 - _altar_y1 + 1;

  global.altar_data = { x: _altar_x, y: _altar_y1, w: _altar_w, h: _altar_h, stick_l: _option_stick_left, stick_r: _option_stick_right };

  add_used_space(_room_index, _altar_x - 16, _altar_y1, _altar_x + _altar_w - 1 + 16, _altar_y2 + 16, USED_SPACE_TYPE.OBJ, _altar_in_section);

  return true;
}

/// @function add_used_space(_room_index, _x1, _y1, _x2, _y2, _space_type, _is_in_section, [_inst])
/// @desc Marks an area of a room as used.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _x1 Left edge in room pixels
/// @param {Real} _y1 Top edge in room pixels
/// @param {Real} _x2 Right edge in room pixels
/// @param {Real} _y2 Bottom edge in room pixels
/// @param {Enum.USED_SPACE_TYPE} _space_type Kind of object that uses the area
/// @param {Bool} _is_in_section True if the area is inside the section
/// @param {Id.Instance} [_inst] Instance using the area, or noone
function add_used_space(_room_index, _x1, _y1, _x2, _y2, _space_type, _is_in_section, _inst = noone) {
  array_push(CURRENT_ROOM.used_space, { x1: _x1, y1: _y1, x2: _x2, y2: _y2, space_type: _space_type, is_in_section: _is_in_section, inst: _inst });
}

/// @function used_space_conflict(_room_index, _x1, _y1, _x2, _y2, _my_space_type, _is_in_section)
/// @desc Checks whether an area overlaps used space. Some kinds may overlap, such as enemies and spikes.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _x1 Left edge in room pixels
/// @param {Real} _y1 Top edge in room pixels
/// @param {Real} _x2 Right edge in room pixels
/// @param {Real} _y2 Bottom edge in room pixels
/// @param {Enum.USED_SPACE_TYPE} _my_space_type Kind of object that needs the area
/// @param {Bool} _is_in_section True if the area is inside the section
/// @return {Bool} True if it overlaps
function used_space_conflict(_room_index, _x1, _y1, _x2, _y2, _my_space_type, _is_in_section) {
  // Returns true if rectangle is colliding with a used space area, taking into account the caller's space type (MySpaceType)
  // Certain obj types are allowed to collide with certain space types (enemies are allowed on spike space types, etc)
  // For objects that may overlap section into the other, set the _in_section in add_used_space to true/false based on if obj is in section or not. Objs that have this set will only check for conflict if obj is in the same section

  for (var _used_space_index = 0; _used_space_index < array_length(CURRENT_ROOM.used_space); _used_space_index++) {
    var _used_space = CURRENT_ROOM.used_space[_used_space_index];

    if (_used_space.is_in_section != _is_in_section)
      continue;

    if (rectangle_in_rectangle(_x1, _y1, _x2, _y2, _used_space.x1, _used_space.y1, _used_space.x2, _used_space.y2) != 0 ||
      rectangle_in_rectangle(_used_space.x1, _used_space.y1, _used_space.x2, _used_space.y2, _x1, _y1, _x2, _y2) != 0) {
      if (_used_space.space_type == USED_SPACE_TYPE.OBJ)
        return true; // Any obj colliding with an obj space returns true

      switch (_my_space_type) {
        case USED_SPACE_TYPE.OBJ:
          // Any obj space type colliding with any other type is a conflict
          return true;

        case USED_SPACE_TYPE.ENEMY:
          if (_used_space.space_type == USED_SPACE_TYPE.ENEMY)
            return true;
          break;

        case USED_SPACE_TYPE.IGNORE_ENEMY:
          if (_used_space.space_type == USED_SPACE_TYPE.ENEMY)
            continue;
          break;
      }
    }
  }

  return false;
}

/// @function used_space_del_inst_space(_room_index, _inst)
/// @desc Frees the area an instance was using.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Id.Instance} _inst Instance to look for
function used_space_del_inst_space(_room_index, _inst) {
  // Deletes space that instance _inst occupied.
  for (var i = 0; i < array_length(CURRENT_ROOM.used_space); i++) {
    if (CURRENT_ROOM.used_space[i].inst == _inst) {
      array_delete(CURRENT_ROOM.used_space, i, 1);
      break;
    }
  }
}

/// @function in_section_area(_room_index, _x, _y, _section_id, _relative_to_room)
/// @desc Checks whether a point is inside a section.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Real} _section_id Section ID from the room template
/// @param {Bool} _relative_to_room True if the point is in room pixels, false if it is relative to the
/// dungeon room
/// @return {Bool} True if it is
function in_section_area(_room_index, _x, _y, _section_id, _relative_to_room) {
  // Returns true if point is within a section area

  var _section_areas = array_length(CURRENT_ROOM.Template[$ "Sections"][_section_id][$ "SectionArea"]);
  for (var _section_area_index = 0; _section_area_index < _section_areas; _section_area_index++) {
    var _section_obj = CURRENT_ROOM.Template[$ "Sections"][_section_id][$ "SectionArea"][_section_area_index];

    var _section_x = (_relative_to_room ? CURRENT_ROOM.x : 0) + _section_obj.x;
    var _section_y = (_relative_to_room ? CURRENT_ROOM.y : 0) + _section_obj.y;
    if (point_in_rectangle(_x, _y, _section_x, _section_y, _section_x + _section_obj.width - 1, _section_y + _section_obj.height - 1))
      return true;
  }

  return false;
}

/// @function in_zone(_room_index, _obj)
/// @desc Finds the zone a template object overlaps.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Struct} _obj Object from the template
/// @return {Real} Index of the zone, or -1
function in_zone(_room_index, _obj) {
  // Returns Zone index if obj is within or overlapping a zone, otherwise returns -1

  var _zones = array_length(CURRENT_ROOM.Template[$ "Sections"][CURRENT_ROOM.Section_ID][$ "Zones"]);

  for (var _zone_index = 0; _zone_index < _zones; _zone_index++) {
    var _zone = CURRENT_ROOM.Template[$ "Sections"][CURRENT_ROOM.Section_ID][$ "Zones"][_zone_index];

    if (rectangle_in_rectangle(_obj.x, _obj.y, _obj.x + _obj.width - 1, _obj.y + _obj.height - 1, _zone.x, _zone.y, _zone.x + _zone.width - 1, _zone.y + _zone.height - 1) > 0)
      return _zone_index;
  }

  return -1;
}

/// @function in_unused_zone(_room_index, _unused_zone, _obj)
/// @desc Checks whether a template object is in the zone it must be placed in.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _unused_zone Index of the zone the object must be placed in, or -1 for anywhere
/// @param {Struct} _obj Object from the template
/// @return {Enum.OBJ_IN_UNUSED_ZONE} The result
function in_unused_zone(_room_index, _unused_zone, _obj) {
  if (_unused_zone == -1)
    return OBJ_IN_UNUSED_ZONE.NO_UNUSED_ZONE;

  var _zone_index = in_zone(_room_index, _obj);

  if (_zone_index == _unused_zone)
    return OBJ_IN_UNUSED_ZONE.INSIDE;

  return OBJ_IN_UNUSED_ZONE.OUTSIDE;
}

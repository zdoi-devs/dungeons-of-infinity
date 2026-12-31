// Feather disable GM2064

/// @function transform_obj(_room_index, _obj, _xywh_list)
/// @desc Shifts, resizes and rotates a template object to fit its room, such as next to a railing.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Struct} _obj Object from the template
/// @param {Id.DsList} _xywh_list Position and size as x, y, w, h. It is changed in place
function transform_obj(_room_index, _obj, _xywh_list) {
  // to-do: change using list to using array

  // Apply SBShift/SBResize codes and rotations if they apply using the x/y/w/h in the passed list.
  // Some objects need to be shifted or resized if in the Room template they are against a rail, but that rail becomes a Switchbox.
  // You can't pass a variable by reference, which is why we store all 4 values in a list and pass that to this function

  var _x = _xywh_list[| 0];
  var _y = _xywh_list[| 1];
  var _w = _xywh_list[| 2];
  var _h = _xywh_list[| 3];

  if (CURRENT_ROOM[$ "Section_WallType"] == SECTION_WALL_TYPE.SWITCH_BLOCK) {
    var _properties = _obj[$ "properties"];
    var _room_transform = CURRENT_ROOM.Template[$ "RoomTransformation"];

    var _sb_shift_code = get_property_value(_properties, "SBShift");
    if (_sb_shift_code != -1) {
      var _l = real_to_bool(string_pos("L", _sb_shift_code));
      var _r = real_to_bool(string_pos("R", _sb_shift_code));
      var _u = real_to_bool(string_pos("U", _sb_shift_code));
      var _d = real_to_bool(string_pos("D", _sb_shift_code));
      if (_l && (_room_transform == OBJ_TRANSFORMATION.FLIP_H || _room_transform == OBJ_TRANSFORMATION.FLIP_HV)) {
        _l = false;
        _r = true;
      } else if (_r && (_room_transform == OBJ_TRANSFORMATION.FLIP_H || _room_transform == OBJ_TRANSFORMATION.FLIP_HV)) {
        _r = false;
        _l = true;
      }
      if (_l)
        _x -= 8;
      if (_r)
        _x += 8;
      if (_u)
        _y -= 8;
      if (_d)
        _y += 8;
    }

    _sb_shift_code = get_property_value(_properties, "SBResize");
    if (_sb_shift_code != -1) {
      var _l = real_to_bool(string_pos("L", _sb_shift_code));
      var _r = real_to_bool(string_pos("R", _sb_shift_code));
      var _u = real_to_bool(string_pos("U", _sb_shift_code));
      var _d = real_to_bool(string_pos("D", _sb_shift_code));
      if (_l && (_room_transform == OBJ_TRANSFORMATION.FLIP_H || _room_transform == OBJ_TRANSFORMATION.FLIP_HV)) {
        _l = false;
        _r = true;
      } else if (_r && (_room_transform == OBJ_TRANSFORMATION.FLIP_H || _room_transform == OBJ_TRANSFORMATION.FLIP_HV)) {
        _r = false;
        _l = true;
      }
      if (_l) {
        _x += 8;
        _w -= 8;
      }
      if (_r)
        _w -= 8;
      if (_u) {
        _y += 8;
        _h -= 8;
      }
      if (_d)
        _h -= 8;
    }
  }

  _xywh_list[| 0] = _x;
  _xywh_list[| 1] = _y;
  _xywh_list[| 2] = _w;
  _xywh_list[| 3] = _h;
}

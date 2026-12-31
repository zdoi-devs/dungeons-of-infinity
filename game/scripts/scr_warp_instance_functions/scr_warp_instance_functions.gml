// Feather disable GM2064

/// @function warp_create(_room_index, _x, _y, _floor_level)
/// @desc Creates a warp tile.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
/// @return {Id.Instance} The warp
function warp_create(_room_index, _x, _y, _floor_level) {
  var _warp_inst = instance_create_layer(_x, _y, "ObjsFloor_" + get_floor_level_string(_floor_level), obj_warp, { room_index: _room_index, floor_level: _floor_level });
  if (global.switch_add) {
    CURRENT_ROOM.switch_inst.hidden_obj_inst = _warp_inst;
    _warp_inst.visible = false;
    _warp_inst.is_switch_warp = true;
    for (var i = 0; i < 3; i++) {
      lighting_update_light_visible(_room_index, _warp_inst.light_index[i], false);
    }
  } else {
    // Add warp to large map items so we can draw the icon if Link has a compass
    ds_list_add(global.large_map_items, _warp_inst);
  }

  return _warp_inst;
}

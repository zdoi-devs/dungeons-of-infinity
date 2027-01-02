/// @function pickup_obj_check_explosions(_x, _y, _floor_level, _blast_radius, _collision_list)
/// @desc Breaks the pots and other liftable objects inside an explosion.
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
/// @param {Real} _blast_radius Radius of the explosion
/// @param {Id.DsList} _collision_list List to reuse for the collision check
function pickup_obj_check_explosions(_x, _y, _floor_level, _blast_radius, _collision_list) {
  ds_list_clear(_collision_list);
  obj_collision_circle_list(_collision_list, _x, _y, _blast_radius, obj_pickup_obj, _floor_level);
  var _pickup_objs = ds_list_size(_collision_list);
  if (_pickup_objs > 0) {
    for (var _pickup_obj_index = 0; _pickup_obj_index < _pickup_objs; _pickup_obj_index++) {
      var _pickup_obj_inst = _collision_list[| _pickup_obj_index];

      if (_pickup_obj_inst.destroyed_by_projectile && _pickup_obj_inst.state == PICKUP_OBJ_STATE.IDLE && !_pickup_obj_inst.hidden) {
        _pickup_obj_inst.state = PICKUP_OBJ_STATE.DESTROYED;
      }
    }
  }
}

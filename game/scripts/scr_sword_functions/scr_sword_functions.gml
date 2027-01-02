/// @function sword_level(_sword_index)
/// @desc Checks whether Link's sword is at least a given level.
/// @param {Real} _sword_index Level to compare with
/// @return {Bool} True if it is
function sword_level(_sword_index) {
  return global.inventory.ItemData[ITEM_CLASS.SWORD].Index >= _sword_index;
}

/// @function sword_can_destroy(_pickup_obj_inst)
/// @desc Checks whether Link's sword is good enough to destroy an object that he can lift.
/// @param {Id.Instance} _pickup_obj_inst The object
/// @return {Bool} True if it is
function sword_can_destroy(_pickup_obj_inst) {
  if (_pickup_obj_inst.object_index == obj_pot && !sword_level(SWORDS.STEEL) && obj_link.state != LINK_STATE.STAR)
    return false;

  return _pickup_obj_inst.destroyed_by_sword;
}

/// @function sword_do_sword_poke()
/// @desc Makes Link poke with his sword if he is charging it. A dash just goes on.
/// @return {Bool} True if he did
function sword_do_sword_poke() {
  with (obj_link) {
    if (sword_charge > 0 && state != LINK_STATE.DASH) {
      link_update_state(LINK_STATE.SWORD_POKE);
      return true;
    }
  }

  return false;
}

/// @function sword_get_hit_box()
/// @desc Returns the area in which Link's sword hits with the "ALttP Hitbox" option, for his current state and image.
/// @return {Array<Real>} Left, top, right and bottom edge in room pixels, or undefined if the sword hits nothing
function sword_get_hit_box() {
  var _img_index = floor(obj_link.image_index);
  var _facing = obj_link.facing;
  var _offset_y = 0;
  var _area;

  if (obj_link.state == LINK_STATE.SWORD_SPIN) {
    _area = global.sword_spin_hit_box;
  } else if (obj_link.state == LINK_STATE.SWORD) {
    if (_img_index < 3 || _img_index > 9)
      return undefined;

    var _step = (_img_index == 9 ? 3 : min(_img_index - 3, 2));
    var _is_basic = (global.inventory.ItemData[ITEM_CLASS.SWORD].Index == SWORDS.BASIC);
    var _areas = (_is_basic ? global.sword_basic_swing_hit_boxes : global.sword_swing_hit_boxes);
    _area = _areas[_facing][_step];
  } else if (obj_link.sword_charge == 0) {
    return undefined;
  } else if (obj_link.wall_poke_frame != -1) {
    if (obj_link.wall_poke_frame >= WALL_POKE_IMAGE_FRAMES)
      return undefined;

    _area = global.sword_poke_hit_boxes[_facing];
  } else {
    _area = global.sword_charge_hit_boxes[_facing];
    if (obj_link.state == LINK_STATE.WALKING || obj_link.state == LINK_STATE.DASH)
      _offset_y = (_img_index + 1) mod 3; // The sword moves with his steps, see sword_charge_place()
  }

  var _left = floor(obj_link.x) + _area[0];
  var _top = floor(obj_link.y) + _area[1] + _offset_y;
  return [_left, _top, _left + _area[2], _top + _area[3]];
}

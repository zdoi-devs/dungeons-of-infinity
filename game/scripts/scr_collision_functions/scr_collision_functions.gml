/// @function collision_check_floor_level(_floor_level, _inst)
/// @desc Checks whether an instance is on the given floor. Instances on UPPER_LOWER match both.
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
/// @param {Id.Instance} _inst Instance to work on
/// @return {Bool} True if the instance is on that floor
function collision_check_floor_level(_floor_level, _inst) {
  return _floor_level == _inst.floor_level || _inst.floor_level == UPPER_LOWER;
}

/// @function hit_boxes_touch(_box1, _box2)
/// @desc Checks whether two areas of the "ALttP Hitbox" option touch. Like in A Link to the Past, touching at the
/// edges counts as well.
/// @param {Array<Real>} _box1 Left, top, right and bottom edge, or undefined if nothing can touch it
/// @param {Array<Real>} _box2 Left, top, right and bottom edge, or undefined if nothing can touch it
/// @return {Bool} True if they do
function hit_boxes_touch(_box1, _box2) {
  if (_box1 == undefined || _box2 == undefined)
    return false;

  return _box1[0] <= _box2[2] && _box1[2] >= _box2[0] && _box1[1] <= _box2[3] && _box1[3] >= _box2[1];
}

/// @function obj_collision_hit_box_list(_collided_obj_list, _box, _obj, _floor_level)
/// @desc Fills a list with every object that touches an area of the "ALttP Hitbox" option, on the same floor.
/// @param {Id.DsList} _collided_obj_list List that receives the instances found (cleared first)
/// @param {Array<Real>} _box Left, top, right and bottom edge, or undefined if it touches nothing
/// @param {Asset.GMObject} _obj Object to test against
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
function obj_collision_hit_box_list(_collided_obj_list, _box, _obj, _floor_level) {
  ds_list_clear(_collided_obj_list);

  with (_obj) {
    var _obj_box;
    if (_obj == obj_enemy)
      _obj_box = enemy_get_hit_box();
    else
      _obj_box = projectile_get_hit_box(x, y) ?? [bbox_left, bbox_top, bbox_right, bbox_bottom];

    if (collision_check_floor_level(_floor_level, id) && hit_boxes_touch(_box, _obj_box))
      ds_list_add(_collided_obj_list, id);
  }
}

/// @function obj_collision(_x, _y, _obj, _floor_level)
/// @desc Finds an object that would touch the caller at a position, on the same floor.
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Asset.GMObject} _obj Object to test against
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
/// @return {Id.Instance} The instance found, or noone
function obj_collision(_x, _y, _obj, _floor_level) {
  var _obj_inst = instance_place(_x, _y, _obj);

  if (_obj_inst != noone) {
    if (collision_check_floor_level(_floor_level, _obj_inst))
      return _obj_inst;
  }

  return noone;
}

/// @function obj_collision_position(_x, _y, _obj, _floor_level)
/// @desc Finds an object at a single point, on the same floor.
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Asset.GMObject} _obj Object to test against
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
/// @return {Id.Instance} The instance found, or noone
function obj_collision_position(_x, _y, _obj, _floor_level) {
  var _obj_inst = instance_position(_x, _y, _obj);

  if (_obj_inst != noone) {
    if (collision_check_floor_level(_floor_level, _obj_inst))
      return _obj_inst;
  }

  return noone;
}

/// @function obj_collision_list(_collided_obj_list, _x, _y, _obj, _floor_level)
/// @desc Fills a list with every object that would touch the caller at a position, on the same floor.
/// @param {Id.DsList} _collided_obj_list List that receives the instances found (cleared first)
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Asset.GMObject} _obj Object to test against
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
function obj_collision_list(_collided_obj_list, _x, _y, _obj, _floor_level) {
  // Detects all objects in collision and stores them in collided_obj_list
  ds_list_clear(_collided_obj_list);

  if (_obj == obj_enemy && global.alttp_hitbox) {
    var _own_box = projectile_get_hit_box(_x, _y);
    if (_own_box != undefined) {
      obj_collision_hit_box_list(_collided_obj_list, _own_box, obj_enemy, _floor_level);
      exit;
    }

    with (obj_enemy) {
      var _box = enemy_get_hit_box();
      if (_box != undefined && collision_check_floor_level(_floor_level, id)) {
        // The caller stays where it is, so the area moves the other way
        var _move_x = other.x - _x;
        var _move_y = other.y - _y;
        if (collision_rectangle(_box[0] + _move_x, _box[1] + _move_y, _box[2] + _move_x, _box[3] + _move_y, other.id, true, false) != noone)
          ds_list_add(_collided_obj_list, id);
      }
    }
    exit;
  }

  var _obj_list = ds_list_create();

  var _obj_insts = instance_place_list(_x, _y, _obj, _obj_list, false);

  for (var i = 0; i < _obj_insts; i++) {
    var _obj_inst = _obj_list[| i];
    if (collision_check_floor_level(_floor_level, _obj_inst)) {
      ds_list_add(_collided_obj_list, _obj_inst);
    }
  }

  ds_list_destroy(_obj_list);
}

/// @function obj_collision_circle(_x, _y, _radius, _obj, _floor_level)
/// @desc Finds an object inside a circle, on the same floor.
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Real} _radius Radius in pixels
/// @param {Asset.GMObject} _obj Object to test against
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
/// @return {Id.Instance} The instance found, or noone
function obj_collision_circle(_x, _y, _radius, _obj, _floor_level) {
  var _obj_inst = collision_circle(_x, _y, _radius, _obj, false, true);

  return _obj_inst != noone && collision_check_floor_level(_floor_level, _obj_inst) ? _obj_inst : noone;
}

/// @function obj_collision_circle_list(_collided_obj_list, _x, _y, _radius, _obj, _floor_level)
/// @desc Fills a list with every object inside a circle, on the same floor.
/// @param {Id.DsList} _collided_obj_list List that receives the instances found (cleared first)
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Real} _radius Radius in pixels
/// @param {Asset.GMObject} _obj Object to test against
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
function obj_collision_circle_list(_collided_obj_list, _x, _y, _radius, _obj, _floor_level) {
  // Detects all objects in collision and stores them in collided_obj_list
  ds_list_clear(_collided_obj_list);

  if (_obj == obj_enemy && global.alttp_hitbox) {
    with (obj_enemy) {
      var _box = enemy_get_hit_box();
      if (_box != undefined && collision_check_floor_level(_floor_level, id) &&
        rectangle_in_circle(_box[0], _box[1], _box[2], _box[3], _x, _y, _radius) > 0)
        ds_list_add(_collided_obj_list, id);
    }
    exit;
  }

  var _obj_list = ds_list_create();

  var _obj_insts = collision_circle_list(_x, _y, _radius, _obj, false, true, _obj_list, false);

  for (var i = 0; i < _obj_insts; i++) {
    var _obj_inst = _obj_list[| i];
    if (collision_check_floor_level(_floor_level, _obj_inst)) {
      ds_list_add(_collided_obj_list, _obj_inst);
    }
  }

  ds_list_destroy(_obj_list);
}

/// @function obj_collision_rectangle_list(_collided_obj_list, _x1, _y1, _x2, _y2, _obj, _floor_level)
/// @desc Fills a list with every object inside a rectangle, on the same floor.
/// @param {Id.DsList} _collided_obj_list List that receives the instances found (cleared first)
/// @param {Real} _x1 Left edge in room pixels
/// @param {Real} _y1 Top edge in room pixels
/// @param {Real} _x2 Right edge in room pixels
/// @param {Real} _y2 Bottom edge in room pixels
/// @param {Asset.GMObject} _obj Object to test against
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
function obj_collision_rectangle_list(_collided_obj_list, _x1, _y1, _x2, _y2, _obj, _floor_level) {
  ds_list_clear(_collided_obj_list);

  if (_obj == obj_enemy && global.alttp_hitbox) {
    with (obj_enemy) {
      var _box = enemy_get_hit_box();
      if (_box != undefined && collision_check_floor_level(_floor_level, id) &&
        rectangle_in_rectangle(_box[0], _box[1], _box[2], _box[3], _x1, _y1, _x2, _y2) > 0)
        ds_list_add(_collided_obj_list, id);
    }
    exit;
  }

  var _obj_list = ds_list_create();

  var _obj_insts = collision_rectangle_list(_x1, _y1, _x2, _y2, _obj, false, true, _obj_list, false);

  for (var i = 0; i < _obj_insts; i++) {
    var _obj_inst = _obj_list[| i];
    if (collision_check_floor_level(_floor_level, _obj_inst)) {
      ds_list_add(_collided_obj_list, _obj_inst);
    }
  }

  ds_list_destroy(_obj_list);
}

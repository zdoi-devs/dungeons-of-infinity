// Feather disable GM2064

/// @function lanmola_spawn(_id)
/// @desc Makes a Lanmola come out of the ground at a random spot.
/// @param {Real} _id Which Lanmola
function lanmola_spawn(_id) {
  var _x = global.current_room.x + 64 + irandom(global.current_room.width - 128);
  var _y = global.current_room.y + 64 + irandom(global.current_room.height - 128);

  if (obj_boss_lanmola_c.is_alttp) {
    var _spot = obj_boss_lanmola_c.has_appeared[_id] ? lanmola_random_spot() : lanmola_start_spot(_id);
    _x = _spot.x;
    _y = _spot.y;
    obj_boss_lanmola_c.has_appeared[_id] = true;
  }

  var _inst = instance_create_layer(_x, _y, "Objs_Upper", obj_boss_lanmola_dirt1);
  _inst.section_index = _id;
}

/// @function lanmola_spawn_delay()
/// @desc Picks how long a Lanmola stays underground.
/// @return {Real} Number of frames
function lanmola_spawn_delay() {
  return irandom_range(30, 60);
}

/// @function lanmola_start_spot(_id)
/// @desc Returns where a Lanmola comes up for the first time, as in A Link to the Past.
/// @param {Real} _id Which Lanmola
/// @return {Struct} Position in the room, as x and y
function lanmola_start_spot(_id) {
  return {
    x: global.current_room.x + (global.current_room.width div 2) + global.lanmola_start_x[_id],
    y: global.current_room.y + (global.current_room.height div 2) + global.lanmola_start_y[_id]
  };
}

/// @function lanmola_random_spot()
/// @desc Picks a spot to come up at or to leap to, as in A Link to the Past.
/// @return {Struct} Position in the room, as x and y
function lanmola_random_spot() {
  return {
    x: global.current_room.x + (global.current_room.width div 2) + global.lanmola_spots_x[irandom(7)],
    y: global.current_room.y + (global.current_room.height div 2) + global.lanmola_spots_y[irandom(7)]
  };
}

/// @function lanmola_steer(_distance_x, _distance_y)
/// @desc Returns the speed towards a point like A Link to the Past does: full speed along the longer axis,
/// and a whole number along the other. This is why Lanmolas do not fly in perfectly straight lines.
/// @param {Real} _distance_x Whole pixels to the target
/// @param {Real} _distance_y Whole pixels to the target
/// @return {Struct} Speed in 1/16 pixels per frame, as vx and vy
function lanmola_steer(_distance_x, _distance_y) {
  var _w = abs(_distance_x);
  var _h = abs(_distance_y);
  var _longer = max(_w, _h);

  // On the exact spot, the original moves at full speed along both axes
  var _slower = _longer == 0 ? LANMOLA_LEAP_SPEED : (LANMOLA_LEAP_SPEED * min(_w, _h)) div _longer;

  return {
    vx: (_w >= _h ? LANMOLA_LEAP_SPEED : _slower) * (_distance_x < 0 ? -1 : 1),
    vy: (_w >= _h ? _slower : LANMOLA_LEAP_SPEED) * (_distance_y < 0 ? -1 : 1)
  };
}

/// @function lanmola_get_angle(_vx, _vy)
/// @desc Returns which of the 16 angles of A Link to the Past belongs to a speed. The steps are uneven, as in
/// the original.
/// @param {Real} _vx Horizontal speed in 1/16 pixels per frame
/// @param {Real} _vy Vertical speed on the screen in 1/16 pixels per frame
/// @return {Real} Angle from 0 to 15, clockwise. 0 is right, 4 is down
function lanmola_get_angle(_vx, _vy) {
  static _steps = [0, 0, 1, 1, 1, 2, 2, 2];

  var _is_horizontal = abs(_vx) >= abs(_vy);
  var _step = _steps[min(min(abs(_vx), abs(_vy)) div 4, 7)];

  // Turn from the closest straight direction towards the other axis
  var _angle;
  if (_is_horizontal)
    _angle = (_vx < 0 ? 8 : 0) + ((_vx < 0) == (_vy < 0) ? _step : -_step);
  else
    _angle = (_vy < 0 ? 12 : 4) - ((_vx < 0) == (_vy < 0) ? _step : -_step);

  return (_angle + 16) mod 16;
}

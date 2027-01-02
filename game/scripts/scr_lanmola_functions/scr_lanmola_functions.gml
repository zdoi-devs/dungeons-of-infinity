// Feather disable GM2064

/// @function lanmola_spawn(_id)
/// @desc Makes a Lanmola come out of the ground at a random spot.
/// @param {Real} _id Which Lanmola
function lanmola_spawn(_id) {
  var _x = global.current_room.x + 64 + irandom(global.current_room.width - 128);
  var _y = global.current_room.y + 64 + irandom(global.current_room.height - 128);

  if (obj_boss_lanmola_c.alttp_logic) {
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

// Feather disable GM2064

/// @function lanmola_spawn(_id)
/// @desc Makes a Lanmola come out of the ground at a random spot.
/// @param {Real} _id Which Lanmola
function lanmola_spawn(_id) {
  var _x = global.current_room.x + 64 + irandom(global.current_room.width - 128);
  var _y = global.current_room.y + 64 + irandom(global.current_room.height - 128);
  var _inst = instance_create_layer(_x, _y, "Objs_Upper", obj_boss_lanmola_dirt1);
  _inst.section_index = _id;
}

/// @function lanmola_spawn_delay()
/// @desc Picks how long a Lanmola stays underground.
/// @return {Real} Number of frames
function lanmola_spawn_delay() {
  return irandom_range(30, 60);
}

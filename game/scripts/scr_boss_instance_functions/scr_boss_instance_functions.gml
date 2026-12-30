// Feather disable GM2064

/// @function spawn_boss(_room_index)
/// @desc Creates the level's boss if this is the boss room.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function spawn_boss(_room_index) {
  if (!global.level.is_boss_level || _room_index != global.level.room_index_boss)
    exit;

  var _var_struct = { floor_level: UPPER, item_holding: -1, section_id: 0, room_index: _room_index };

  var _inst;
  switch (global.level.Index) {
    case DUNGEON_LEVEL.CASTLE_JAILS:
      _inst = instance_create_layer(CURRENT_ROOM.x + 20, CURRENT_ROOM.y + 20, "System", obj_boss_armos_c, _var_struct);
      break;

    case DUNGEON_LEVEL.LANMOLAS_LAIR:
      _inst = instance_create_layer(CURRENT_ROOM.x + 20, CURRENT_ROOM.y + 20, "System", obj_boss_lanmola_c, _var_struct);
      break;

    case DUNGEON_LEVEL.MOLDORMS_LAIR:
      _inst = instance_create_layer(CURRENT_ROOM.x + 128, CURRENT_ROOM.y + 80, "ObjsHigher_Upper", obj_boss_moldorm, _var_struct);
      break;
  }
}

/// @function error_spawn(_room_index, _item_str, [_game_end])
/// @desc Reports that something could not be placed in a room, with the details needed to reproduce it.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {String} _item_str Name of the thing that could not be placed
/// @param {Bool} [_game_end] True to close the game afterwards
function error_spawn(_room_index, _item_str, _game_end = false) {
  error_report("Can't spawn " + _item_str + " dungeon level " + string(global.level.Index) + " for dungeon index " + string(global.level.dungeon_template_index) + ", Room index " + string(_room_index) + ", template id " + string(CURRENT_ROOM.Template[$ "id"]), _game_end);
}

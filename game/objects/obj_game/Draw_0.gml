/// @description obj_game Draw Event

if (DEBUG) {
  if (global.show_used_spaces) {
    draw_set_color(#FFFFFF);
    var _rooms = array_length(global.level.Rooms);

    for (var _room_index = 0; _room_index < _rooms; _room_index++) {
      for (var _space_index = 0; _space_index < array_length(CURRENT_ROOM.used_space); _space_index++) {
        var _space = CURRENT_ROOM.used_space[_space_index];
        draw_rectangle(_space.x1, _space.y1, _space.x2, _space.y2, true);
      }
    }
  }
}

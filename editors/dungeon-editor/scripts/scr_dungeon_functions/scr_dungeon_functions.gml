/// @function dungeons_save()
/// @desc Works out the warp destinations of all dungeons, then saves the data file.
function dungeons_save() {
  // Set warp dest room indexes. Doing this here since room indexes can change as rooms get deleted. Using the absolute values of the WarpDest to figure out that room's index
  for (var _dungeon_type_index = 0; _dungeon_type_index < 7; _dungeon_type_index++) {
    var _dungeon_type = global.data_dungeons[_dungeon_type_index];

    var _dungeons = array_length(_dungeon_type);

    for (var _dungeon_index = 0; _dungeon_index < _dungeons; _dungeon_index++) {
      var _dungeon = _dungeon_type[_dungeon_index];

      var _rooms = array_length(_dungeon.Rooms);

      // Reset all Warp variables first
      for (var _room_index = 0; _room_index < _rooms; _room_index++) {
        var _room = _dungeon.Rooms[_room_index];
        _room.Warp_DestRoomIndex = -1;
        _room.WarpDest_WarpRoomIndex = -1;
      }

      for (var _warp_room_index = 0; _warp_room_index < _rooms; _warp_room_index++) {
        var _warp_room = _dungeon.Rooms[_warp_room_index];

        if (_warp_room.Warp_DestGridPosition != -1) {
          var _warp_dest_x = _warp_room.Warp_DestGridPosition mod 8;
          var _warp_dest_y = _warp_room.Warp_DestGridPosition div 8;

          for (var _dest_room_index = 0; _dest_room_index < _rooms; _dest_room_index++) {
            var _dest_room = _dungeon.Rooms[_dest_room_index];
            if (_dest_room.GridX == _warp_dest_x && _dest_room.GridY == _warp_dest_y) {
              _warp_room.Warp_DestRoomIndex = _dest_room_index;
              _dest_room.WarpDest_WarpRoomIndex = _warp_room_index;
              break;
            }
          }
        }
      }
    }
  }

  var _file = file_text_open_write(TEMPLATESFILE);
  file_text_write_string(_file, convert_to_json(global.data_dungeons));
  file_text_close(_file);
}

/// @function dungeon_new()
/// @desc Adds an empty dungeon to the open dungeon class and opens it.
function dungeon_new() {
  var _dungeons = array_length(global.data_dungeons[global.dungeon_class]);
  array_push(global.data_dungeons[global.dungeon_class], new dungeon_create_struct());
  global.dungeon_index = _dungeons;
  global.active_room = 0;
  room_buttons_grid_create();
  room_button_activate();
}

/// @function dungeon_create_struct()
/// @desc Data of a dungeon.
/// @constructor
function dungeon_create_struct() constructor {
  Rooms = array_create(0);
}

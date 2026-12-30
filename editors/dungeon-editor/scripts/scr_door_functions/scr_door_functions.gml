/// @function door_create_struct(_room_size, _position, _connected_room_index, _connected_door_pos)
/// @desc Data of a door of a room.
/// @constructor
/// @param {Enum.ROOM_SIZE} _room_size Size of the room
/// @param {Real} _position Door position, from 1 to 24
/// @param {Real} _connected_room_index Index of the room behind the door, or -1
/// @param {Real} _connected_door_pos Door position in that room, or -1
function door_create_struct(_room_size, _position, _connected_room_index, _connected_door_pos) constructor {
  x = global.door_coordinates[_room_size][_position].x;
  y = global.door_coordinates[_room_size][_position].y;
  Position = _position;
  Level = global.door_coordinates[_room_size][_position].Level;
  Location = global.door_coordinates[_room_size][_position].Location;
  Status = 0;

  ConnectedRoomIndex = _connected_room_index;
  ConnectedDoorPos = _connected_door_pos;
}

/// @function data_init_door_coordinates()
/// @desc Fills the table with the 24 door positions of every room size.
function data_init_door_coordinates() {
  global.door_coordinates = array_create_2d(24, 4);

  xy_array[ROOM_SIZE._1X1] = [168, 16, // 1
    216, 56,
    216, 112,
    216, 168,
    168, 216,
    112, 216, // 6
    56, 216,
    16, 168,
    16, 112,
    16, 56,
    56, 16,
    112, 16, // 12
    152, 40, // 13
    192, 72,
    192, 112,
    192, 152,
    152, 192,
    112, 192, // 18
    72, 192,
    40, 152,
    40, 112,
    40, 72,
    72, 40,
    112, 40]; // 24

  xy_array[ROOM_SIZE._1X2] = [168, 16, // 1
    216, 112,
    216, 240,
    216, 368,
    168, 472,
    112, 472, // 6
    56, 472,
    16, 368,
    16, 240,
    16, 112,
    56, 16,
    112, 16, // 12
    152, 40, // 13
    192, 112,
    192, 240,
    192, 368,
    152, 448,
    112, 448, // 18
    72, 448,
    40, 368,
    40, 240,
    40, 112,
    72, 40,
    112, 40]; // 24

  xy_array[ROOM_SIZE._2X1] = [368, 16, // 1
    472, 56,
    472, 112,
    472, 168,
    368, 216,
    240, 216, // 6
    112, 216,
    16, 168,
    16, 112,
    16, 56,
    112, 16,
    240, 16, // 12
    368, 40, // 13
    448, 72,
    448, 112,
    448, 152,
    368, 192,
    240, 192, // 18
    112, 192,
    40, 152,
    40, 112,
    40, 72,
    112, 40,
    240, 40]; // 24

  xy_array[ROOM_SIZE._2X2] = [368, 16, // 1
    472, 112,
    472, 240,
    472, 368,
    368, 472,
    240, 472, // 6
    112, 472,
    16, 368,
    16, 240,
    16, 112,
    112, 16,
    240, 16, // 12
    368, 40, // 13
    448, 112,
    448, 240,
    448, 368,
    368, 448,
    240, 448, // 18
    112, 448,
    40, 368,
    40, 240,
    40, 112,
    112, 40,
    240, 40]; // 24

  for (var _room_size = 0; _room_size < 4; _room_size++) {
    for (var _position = 0; _position < 24; _position++) {
      var _x = xy_array[_room_size][_position * 2];
      var _y = xy_array[_room_size][(_position * 2) + 1];
      global.door_coordinates[_room_size][_position + 1] = new data_create_struct_door_coordinate(_x, _y, _position + 1);
    }
  }
}

/// @function data_create_struct_door_coordinate(_x, _y, _position)
/// @desc One possible door position: where it is, which wall it is on and which floor it is for.
/// @constructor
/// @param {Real} _x X position inside the room
/// @param {Real} _y Y position inside the room
/// @param {Real} _position Door position, from 1 to 24
function data_create_struct_door_coordinate(_x, _y, _position) constructor {
  x = _x;
  y = _y;

  Level = (_position <= 12 ? "Upper" : "Lower");

  switch (_position) {
    case 11:
    case 12:
    case 1:
    case 23:
    case 24:
    case 13:
      Location = "Top";
      break;
    case 2:
    case 3:
    case 4:
    case 14:
    case 15:
    case 16:
      Location = "Right";
      break;
    case 5:
    case 6:
    case 7:
    case 17:
    case 18:
    case 19:
      Location = "Bottom";
      break;
    case 8:
    case 9:
    case 10:
    case 20:
    case 21:
    case 22:
      Location = "Left";
      break;
  }
}

/// @function door_get_index(_room_index, _position)
/// @desc Finds a door of a room by its position.
/// @param {Real} _room_index Index of the room, or -1 for none
/// @param {Real} _position Door position, from 1 to 24
/// @return {Real} Index of the door, or -1
function door_get_index(_room_index, _position) {
  var _door_array = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[_room_index].Doors;
  var _doors = array_length(_door_array);

  for (var _door_index = 0; _door_index < _doors; _door_index++) {
    var _pos = _door_array[_door_index].Position;
    if (_pos == _position)
      return _door_index;
  }
  return -1;
}

/// @function doors_refresh()
/// @desc Updates the door instances to match the doors of the active room.
function doors_refresh() {
  var _rooms = array_length(global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms);
  if (_rooms > 0) {
    var _room = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[global.active_room];
    var _room_size = room_size_index(_room.GridW, _room.GridH);

    with (obj_room_door) {
      Enabled = false;
      Status = 0;
      x = obj_dungeon_room.x + global.door_coordinates[_room_size][Position].x - 16;
      y = obj_dungeon_room.y + global.door_coordinates[_room_size][Position].y - 16;
    }

    var _door_array = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[global.active_room].Doors;
    var _doors = array_length(_door_array);
    for (var _door_index = 0; _door_index < _doors; _door_index++) {
      var _pos = _door_array[_door_index].Position;
      if (_pos == global.door_instances[_pos].Position) {
        global.door_instances[_pos].Enabled = true;
        global.door_instances[_pos].Status = _door_array[_door_index].Status;
      }
    }
  } else {
    with (obj_room_door) {
      Enabled = false;
      Status = 0;
    }
  }
}

/// @function door_get_connected_pos(_ar_grid_x, _ar_grid_y, _ar_size, _cr_grid_x, _cr_grid_y, _cr_size, _ar_door_pos)
/// @desc Works out which door position of the next room touches a door of the active room. In the names,
/// ar is the active room and cr the connected room.
/// @param {Real} _ar_grid_x Grid x of the active room
/// @param {Real} _ar_grid_y Grid y of the active room
/// @param {String} _ar_size Size of the active room, such as "1x2"
/// @param {Real} _cr_grid_x Grid x of the connected room
/// @param {Real} _cr_grid_y Grid y of the connected room
/// @param {String} _cr_size Size of the connected room, such as "1x2"
/// @param {Real} _ar_door_pos Door position in the active room, from 1 to 24
/// @return {Real} Door position in the connected room, or -1 when the doors can't connect
function door_get_connected_pos(_ar_grid_x, _ar_grid_y, _ar_size, _cr_grid_x, _cr_grid_y, _cr_size, _ar_door_pos) {
  // AR = active room
  // CR = Connected room

  var _a = (_ar_door_pos > 12 ? 12 : 0); // A stands for 'Add 12'

  switch (_ar_size) {
    case "1x1":

      return door_get_connected_pos_1x1(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x);

      break;

    case "1x2":

      return door_get_connected_pos_1x2(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x);

      break;

    case "2x1":

      return door_get_connected_pos_2x1(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x);

      break;

    case "2x2":

      return door_get_connected_pos_2x2(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x);

      break;
  }
}

/// @function door_get_connected_pos_1x1(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x)
/// @desc Works out the connected door position when the active room is 1x1.
/// @param {Real} _a 12 for the doors of the lower floor, otherwise 0
/// @param {Real} _ar_door_pos Door position in the active room, from 1 to 24
/// @param {String} _cr_size Size of the connected room, such as "1x2"
/// @param {Real} _ar_grid_y Grid y of the active room
/// @param {Real} _cr_grid_y Grid y of the connected room
/// @param {Real} _ar_grid_x Grid x of the active room
/// @param {Real} _cr_grid_x Grid x of the connected room
/// @return {Real} Door position in the connected room, or -1
function door_get_connected_pos_1x1(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x) {
  switch (_cr_size) {
    case "1x1":

      switch (_ar_door_pos) {
        case 1:
        case 13:
          return 5 + _a;
        case 2:
        case 14:
          return 10 + _a;
        case 3:
        case 15:
          return 9 + _a;
        case 4:
        case 16:
          return 8 + _a;
        case 5:
        case 17:
          return 1 + _a;
        case 6:
        case 18:
          return 12 + _a;
        case 7:
        case 19:
          return 11 + _a;
        case 8:
        case 20:
          return 4 + _a;
        case 9:
        case 21:
          return 3 + _a;
        case 10:
        case 22:
          return 2 + _a;
        case 11:
        case 23:
          return 7 + _a;
        case 12:
        case 24:
          return 6 + _a;
        default:
          return -1;
      }
      break;

    case "1x2":

      switch (_ar_door_pos) {
        case 1:
        case 13:
          return 5 + _a;
        case 3:
        case 15:
          if (_ar_grid_y == _cr_grid_y)
            return 10 + _a;
          else
            return 8 + _a;
        case 5:
        case 17:
          return 1 + _a;
        case 6:
        case 18:
          return 12 + _a;
        case 7:
        case 19:
          return 11 + _a;
        case 9:
        case 21:
          if (_ar_grid_y == _cr_grid_y)
            return 2 + _a;
          else
            return 4 + _a;
        case 11:
        case 23:
          return 7 + _a;
        case 12:
        case 24:
          return 6 + _a;
        default:
          return -1;
      }
      break;

    case "2x1":

      switch (_ar_door_pos) {
        case 2:
        case 14:
          return 10 + _a;
        case 3:
        case 15:
          return 9 + _a;
        case 4:
        case 16:
          return 8 + _a;
        case 6:
        case 18:
          if (_ar_grid_x == _cr_grid_x)
            return 11 + _a;
          else
            return 1 + _a;
        case 8:
        case 20:
          return 4 + _a;
        case 9:
        case 21:
          return 3 + _a;
        case 10:
        case 22:
          return 2 + _a;
        case 12:
        case 24:
          if (_ar_grid_x == _cr_grid_x)
            return 7 + _a;
          else
            return 5 + _a;
        default:
          return -1;
      }
      break;

    case "2x2":

      switch (_ar_door_pos) {
        case 3:
        case 15:
          if (_ar_grid_y == _cr_grid_y)
            return 10 + _a;
          else
            return 8 + _a;
        case 6:
        case 18:
          if (_ar_grid_x == _cr_grid_x)
            return 11 + _a;
          else
            return 1 + _a;
        case 9:
        case 21:
          if (_ar_grid_y == _cr_grid_y)
            return 2 + _a;
          else
            return 4 + _a;
        case 12:
        case 24:
          if (_ar_grid_x == _cr_grid_x)
            return 7 + _a;
          else
            return 5 + _a;
        default:
          return -1;
      }
      break;
  }
}

/// @function door_get_connected_pos_1x2(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x)
/// @desc Works out the connected door position when the active room is 1x2.
/// @param {Real} _a 12 for the doors of the lower floor, otherwise 0
/// @param {Real} _ar_door_pos Door position in the active room, from 1 to 24
/// @param {String} _cr_size Size of the connected room, such as "1x2"
/// @param {Real} _ar_grid_y Grid y of the active room
/// @param {Real} _cr_grid_y Grid y of the connected room
/// @param {Real} _ar_grid_x Grid x of the active room
/// @param {Real} _cr_grid_x Grid x of the connected room
/// @return {Real} Door position in the connected room, or -1
function door_get_connected_pos_1x2(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x) {
  switch (_cr_size) {
    case "1x1":

      switch (_ar_door_pos) {
        case 1:
        case 13:
          return 5 + _a;
        case 2:
        case 14:
          return 9 + _a;
        case 4:
        case 16:
          return 9 + _a;
        case 5:
        case 17:
          return 1 + _a;
        case 6:
        case 18:
          return 12 + _a;
        case 7:
        case 19:
          return 11 + _a;
        case 8:
        case 20:
          return 3 + _a;
        case 10:
        case 22:
          return 3 + _a;
        case 11:
        case 23:
          return 7 + _a;
        case 12:
        case 24:
          return 6 + _a;
        default:
          return -1;
      }
      break;

    case "1x2":

      switch (_ar_door_pos) {
        case 1:
        case 13:
          return 5 + _a;
        case 2:
        case 14:
          if (_ar_grid_y == _cr_grid_y)
            return 10 + _a;
          else
            return 8 + _a;
        case 3:
        case 15:
          if (_ar_grid_y == _cr_grid_y)
            return 9 + _a;
          else
            return -1;
        case 4:
        case 16:
          if (_ar_grid_y == _cr_grid_y)
            return 8 + _a;
          else
            return 10 + _a;
        case 5:
        case 17:
          return 1 + _a;
        case 6:
        case 18:
          return 12 + _a;
        case 7:
        case 19:
          return 11 + _a;
        case 8:
        case 20:
          if (_ar_grid_y == _cr_grid_y)
            return 4 + _a;
          else
            return 2 + _a;
        case 9:
        case 21:
          if (_ar_grid_y == _cr_grid_y)
            return 3 + _a;
          else
            return -1;
        case 10:
        case 22:
          if (_ar_grid_y == _cr_grid_y)
            return 2 + _a;
          else
            return 4 + _a;
        case 11:
        case 23:
          return 7 + _a;
        case 12:
        case 24:
          return 6 + _a;
        default:
          return -1;
      }
      break;

    case "2x1":

      switch (_ar_door_pos) {
        case 2:
        case 14:
          return 9 + _a;
        case 4:
        case 16:
          return 9 + _a;
        case 6:
        case 18:
          if (_ar_grid_x == _cr_grid_x)
            return 11 + _a;
          else
            return 1 + _a;
        case 8:
        case 20:
          return 3 + _a;
        case 10:
        case 22:
          return 3 + _a;
        case 12:
        case 24:
          if (_ar_grid_x == _cr_grid_x)
            return 7 + _a;
          else
            return 5 + _a;
        default:
          return -1;
      }
      break;

    case "2x2":

      switch (_ar_door_pos) {
        case 2:
        case 14:
          if (_ar_grid_y == _cr_grid_y)
            return 10 + _a;
          else
            return 8 + _a;
        case 3:
        case 15:
          if (_ar_grid_y == _cr_grid_y)
            return 9 + _a;
          else
            return -1;
        case 4:
        case 16:
          if (_ar_grid_y == _cr_grid_y)
            return 8 + _a;
          else
            return 10 + _a;
        case 6:
        case 18:
          if (_ar_grid_x == _cr_grid_x)
            return 11 + _a;
          else
            return 1 + _a;
        case 8:
        case 20:
          if (_ar_grid_y == _cr_grid_y)
            return 4 + _a;
          else
            return 2 + _a;
        case 9:
        case 21:
          if (_ar_grid_y == _cr_grid_y)
            return 3 + _a;
          else
            return -1;
        case 10:
        case 22:
          if (_ar_grid_y == _cr_grid_y)
            return 2 + _a;
          else
            return 4 + _a;
        case 12:
        case 24:
          if (_ar_grid_x == _cr_grid_x)
            return 7 + _a;
          else
            return 5 + _a;
        default:
          return -1;
      }
      break;
  }
}

/// @function door_get_connected_pos_2x1(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x)
/// @desc Works out the connected door position when the active room is 2x1.
/// @param {Real} _a 12 for the doors of the lower floor, otherwise 0
/// @param {Real} _ar_door_pos Door position in the active room, from 1 to 24
/// @param {String} _cr_size Size of the connected room, such as "1x2"
/// @param {Real} _ar_grid_y Grid y of the active room
/// @param {Real} _cr_grid_y Grid y of the connected room
/// @param {Real} _ar_grid_x Grid x of the active room
/// @param {Real} _cr_grid_x Grid x of the connected room
/// @return {Real} Door position in the connected room, or -1
function door_get_connected_pos_2x1(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x) {
  switch (_cr_size) {
    case "1x1":

      switch (_ar_door_pos) {
        case 1:
        case 13:
          return 6 + _a;
        case 2:
        case 14:
          return 10 + _a;
        case 3:
        case 15:
          return 9 + _a;
        case 4:
        case 16:
          return 8 + _a;
        case 5:
        case 17:
          return 12 + _a;
        case 7:
        case 19:
          return 12 + _a;
        case 8:
        case 20:
          return 4 + _a;
        case 9:
        case 21:
          return 3 + _a;
        case 10:
        case 22:
          return 2 + _a;
        case 11:
        case 23:
          return 6 + _a;
        default:
          return -1;
      }
      break;

    case "1x2":

      switch (_ar_door_pos) {
        case 1:
        case 13:
          return 6 + _a;
        case 3:
        case 15:
          if (_ar_grid_y == _cr_grid_y)
            return 10 + _a;
          else
            return 8 + _a;
        case 5:
        case 17:
          return 12 + _a;
        case 7:
        case 19:
          return 12 + _a;
        case 9:
        case 21:
          if (_ar_grid_y == _cr_grid_y)
            return 2 + _a;
          else
            return 4 + _a;
        case 11:
        case 23:
          return 6 + _a;
        default:
          return -1;
      }
      break;

    case "2x1":

      switch (_ar_door_pos) {
        case 1:
        case 13:
          if (_ar_grid_x == _cr_grid_x)
            return 5 + _a;
          else
            return 7 + _a;
        case 2:
        case 14:
          return 10 + _a;
        case 3:
        case 15:
          return 9 + _a;
        case 4:
        case 16:
          return 8 + _a;
        case 5:
        case 17:
          if (_ar_grid_x == _cr_grid_x)
            return 1 + _a;
          else
            return 11 + _a;
        case 6:
        case 18:
          return 12 + _a;
        case 7:
        case 19:
          if (_ar_grid_x == _cr_grid_x)
            return 11 + _a;
          else
            return 1 + _a;
        case 8:
        case 20:
          return 4 + _a;
        case 9:
        case 21:
          return 3 + _a;
        case 10:
        case 22:
          return 2 + _a;
        case 11:
        case 23:
          if (_ar_grid_x == _cr_grid_x)
            return 7 + _a;
          else
            return 5 + _a;
        case 12:
        case 24:
          return 6 + _a;
        default:
          return -1;
      }
      break;

    case "2x2":

      switch (_ar_door_pos) {
        case 1:
        case 13:
          if (_ar_grid_x == _cr_grid_x)
            return 5 + _a;
          else
            return 7 + _a;
        case 3:
        case 15:
          if (_ar_grid_y == _cr_grid_y)
            return 10 + _a;
          else
            return 8 + _a;
        case 5:
        case 17:
          if (_ar_grid_x == _cr_grid_x)
            return 1 + _a;
          else
            return 11 + _a;
        case 6:
        case 18:
          if (_ar_grid_x == _cr_grid_x)
            return 12 + _a;
          else
            return -1;
        case 7:
        case 19:
          if (_ar_grid_x == _cr_grid_x)
            return 11 + _a;
          else
            return 1 + _a;
        case 9:
        case 21:
          if (_ar_grid_y == _cr_grid_y)
            return 2 + _a;
          else
            return 4 + _a;
        case 11:
        case 23:
          if (_ar_grid_x == _cr_grid_x)
            return 7 + _a;
          else
            return 5 + _a;
        case 12:
        case 24:
          if (_ar_grid_x == _cr_grid_x)
            return 6 + _a;
          else
            return -1;
        default:
          return -1;
      }
      break;
  }
}

/// @function door_get_connected_pos_2x2(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x)
/// @desc Works out the connected door position when the active room is 2x2.
/// @param {Real} _a 12 for the doors of the lower floor, otherwise 0
/// @param {Real} _ar_door_pos Door position in the active room, from 1 to 24
/// @param {String} _cr_size Size of the connected room, such as "1x2"
/// @param {Real} _ar_grid_y Grid y of the active room
/// @param {Real} _cr_grid_y Grid y of the connected room
/// @param {Real} _ar_grid_x Grid x of the active room
/// @param {Real} _cr_grid_x Grid x of the connected room
/// @return {Real} Door position in the connected room, or -1
function door_get_connected_pos_2x2(_a, _ar_door_pos, _cr_size, _ar_grid_y, _cr_grid_y, _ar_grid_x, _cr_grid_x) {
  switch (_cr_size) {
    case "1x1":

      switch (_ar_door_pos) {
        case 1:
        case 13:
          return 6 + _a;
        case 2:
        case 14:
          return 9 + _a;
        case 4:
        case 16:
          return 9 + _a;
        case 5:
        case 17:
          return 12 + _a;
        case 7:
        case 19:
          return 12 + _a;
        case 8:
        case 20:
          return 3 + _a;
        case 10:
        case 22:
          return 3 + _a;
        case 11:
        case 23:
          return 6 + _a;
        default:
          return -1;
      }
      break;

    case "1x2":

      switch (_ar_door_pos) {
        case 1:
        case 13:
          return 6 + _a;
        case 2:
        case 14:
          if (_ar_grid_y == _cr_grid_y)
            return 10 + _a;
          else
            return 8 + _a;
        case 3:
        case 15:
          if (_ar_grid_y == _cr_grid_y)
            return 9 + _a;
          else
            return -1;
        case 4:
        case 16:
          if (_ar_grid_y == _cr_grid_y)
            return 8 + _a;
          else
            return 10 + _a;
        case 5:
        case 17:
          return 12 + _a;
        case 7:
        case 19:
          return 12 + _a;
        case 8:
        case 20:
          if (_ar_grid_y == _cr_grid_y)
            return 4 + _a;
          else
            return 2 + _a;
        case 9:
        case 21:
          if (_ar_grid_y == _cr_grid_y)
            return 3 + _a;
          else
            return -1;
        case 10:
        case 22:
          if (_ar_grid_y == _cr_grid_y)
            return 2 + _a;
          else
            return 4 + _a;
        case 11:
        case 23:
          return 6 + _a;
        default:
          return -1;
      }
      break;

    case "2x1":

      switch (_ar_door_pos) {
        case 1:
        case 13:
          if (_ar_grid_x == _cr_grid_x)
            return 5 + _a;
          else
            return 7 + _a;
        case 2:
        case 14:
          return 9 + _a;
        case 4:
        case 16:
          return 9 + _a;
        case 5:
        case 17:
          if (_ar_grid_x == _cr_grid_x)
            return 1 + _a;
          else
            return 11 + _a;
        case 6:
        case 18:
          if (_ar_grid_x == _cr_grid_x)
            return 12 + _a;
          else
            return -1;
        case 7:
        case 19:
          if (_ar_grid_x == _cr_grid_x)
            return 11 + _a;
          else
            return 1 + _a;
        case 8:
        case 20:
          return 3 + _a;
        case 10:
        case 22:
          return 3 + _a;
        case 11:
        case 23:
          if (_ar_grid_x == _cr_grid_x)
            return 7 + _a;
          else
            return 5 + _a;
        case 12:
        case 24:
          if (_ar_grid_x == _cr_grid_x)
            return 6 + _a;
          else
            return -1;
        default:
          return -1;
      }
      break;

    case "2x2":

      switch (_ar_door_pos) {
        case 1:
        case 13:
          if (_ar_grid_x == _cr_grid_x)
            return 5 + _a;
          else
            return 7 + _a;
        case 2:
        case 14:
          if (_ar_grid_y == _cr_grid_y)
            return 10 + _a;
          else
            return 8 + _a;
        case 3:
        case 15:
          if (_ar_grid_y == _cr_grid_y)
            return 9 + _a;
          else
            return -1;
        case 4:
        case 16:
          if (_ar_grid_y == _cr_grid_y)
            return 8 + _a;
          else
            return 10 + _a;
        case 5:
        case 17:
          if (_ar_grid_x == _cr_grid_x)
            return 1 + _a;
          else
            return 11 + _a;
        case 6:
        case 18:
          if (_ar_grid_x == _cr_grid_x)
            return 12 + _a;
          else
            return -1;
        case 7:
        case 19:
          if (_ar_grid_x == _cr_grid_x)
            return 11 + _a;
          else
            return 1 + _a;
        case 8:
        case 20:
          if (_ar_grid_y == _cr_grid_y)
            return 4 + _a;
          else
            return 2 + _a;
        case 9:
        case 21:
          if (_ar_grid_y == _cr_grid_y)
            return 3 + _a;
          else
            return -1;
        case 10:
        case 22:
          if (_ar_grid_y == _cr_grid_y)
            return 2 + _a;
          else
            return 4 + _a;
        case 11:
        case 23:
          if (_ar_grid_x == _cr_grid_x)
            return 7 + _a;
          else
            return 5 + _a;
        case 12:
        case 24:
          if (_ar_grid_x == _cr_grid_x)
            return 6 + _a;
          else
            return -1;
        default:
          return -1;
      }
      break;
  }
}

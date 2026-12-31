enum DOOR_STATUS {
  OPEN,
  CLOSED,
  LOCKED,
  ENTRANCE,
  EXIT,
  MAIN_ENTRANCE,
  CLOSED_HALF,
  LOCKED_HALF,
  SECRET_CLOSED,
  SECRET_OPEN,
  CURTAIN,
  UNUSED
}

enum SECRET_DOOR {
  CRACK,
  BLANK,
  ILLUSION
}

enum OPEN_DOOR_SPRITE {
  LIGHT_CURRENT_LIGHT_NEXT,
  LIGHT_CURRENT_DARK_NEXT,
  DARK_CURRENT_LIGHT_NEXT,
  DARK_CURRENT_DARK_NEXT
}

/// @function data_init_door_coordinates()
/// @desc Fills the table with the 24 door positions of every room size.
/// @self Id.Instance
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
/// @param {Real} _position Door position inside the room, from 1 to 24 (clockwise; above 12 means the
/// lower floor)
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

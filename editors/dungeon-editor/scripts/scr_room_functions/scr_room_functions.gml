/// @function room_create_struct(_grid_x, _grid_y, _grid_w, _grid_h)
/// @desc Data of a room of a dungeon.
/// @constructor
/// @param {Real} _grid_x Grid x
/// @param {Real} _grid_y Grid y
/// @param {Real} _grid_w Width in grid cells
/// @param {Real} _grid_h Height in grid cells
function room_create_struct(_grid_x, _grid_y, _grid_w, _grid_h) constructor {
  GridX = _grid_x;
  GridY = _grid_y;
  GridW = _grid_w;
  GridH = _grid_h;
  x = GridX * 256;
  y = GridY * 256;
  width = GridW * 256;
  height = GridH * 256;
  Doors = array_create(0);
  Warp_DestGridPosition = -1;
  Warp_DestRoomIndex = -1;
  WarpDest_WarpRoomIndex = -1;
  Template = -1;
  Lighting = false;
  Section_ID = 0;
  Section_WallType = SECTION_WALL_TYPE.RAIL;
  Section_Color = 0;
  SpecialObj = 0;
  SpecialObjSection = 0;
}

/// @function room_size_index(_grid_w, _grid_h)
/// @desc Gets the room size for a width and height in grid cells.
/// @param {Real} _grid_w Width in grid cells
/// @param {Real} _grid_h Height in grid cells
/// @return {Enum.ROOM_SIZE} Size of the room
function room_size_index(_grid_w, _grid_h) {
  if (_grid_w == 1 && _grid_h == 1)
    return ROOM_SIZE._1X1;
  if (_grid_w == 1 && _grid_h == 2)
    return ROOM_SIZE._1X2;
  if (_grid_w == 2 && _grid_h == 1)
    return ROOM_SIZE._2X1;
  if (_grid_w == 2 && _grid_h == 2)
    return ROOM_SIZE._2X2;
}

/// @function room_get_index(_grid_x, _grid_y)
/// @desc Finds the room whose top left cell is at a grid position.
/// @param {Real} _grid_x Grid x
/// @param {Real} _grid_y Grid y
/// @return {Real} Index of the room, or -1
function room_get_index(_grid_x, _grid_y) {
  var _room_array = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms;
  var _rooms = array_length(_room_array);

  for (var _room_index = 0; _room_index < _rooms; _room_index++) {
    var _room_grid_x = _room_array[_room_index].GridX;
    var _room_grid_y = _room_array[_room_index].GridY;

    if (_room_grid_x == _grid_x && _room_grid_y == _grid_y)
      return _room_index;
  }

  return -1;
}

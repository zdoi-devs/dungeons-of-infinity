/// @function room_button_create_struct(_inst, _room_index, _grid_x, _grid_y, _grid_w, _grid_h)
/// @desc Data of a room button.
/// @constructor
/// @param {Id.Instance} _inst Button on the grid
/// @param {Real} _room_index Index of the room, or -1 for none
/// @param {Real} _grid_x Grid x
/// @param {Real} _grid_y Grid y
/// @param {Real} _grid_w Width in grid cells
/// @param {Real} _grid_h Height in grid cells
function room_button_create_struct(_inst, _room_index, _grid_x, _grid_y, _grid_w, _grid_h) constructor {
  button_inst = _inst;
  room_index = _room_index;
  GridX = _grid_x;
  GridY = _grid_y;
  GridW = _grid_w;
  GridH = _grid_h;
  LowerFloor = false;
}

/// @function room_button_create(_room_index, _grid_x, _grid_y, _grid_w, _grid_h)
/// @desc Creates the button that stands for a room, or for a free cell of the grid.
/// @param {Real} _room_index Index of the room, or -1 for none
/// @param {Real} _grid_x Grid x
/// @param {Real} _grid_y Grid y
/// @param {Real} _grid_w Width in grid cells
/// @param {Real} _grid_h Height in grid cells
function room_button_create(_room_index, _grid_x, _grid_y, _grid_w, _grid_h) {
  var _xpos = obj_dungeon_grid.x + (_grid_x * global.room_button_w);
  var _y_pos = obj_dungeon_grid.y + (_grid_y * global.room_button_w);
  var _button_inst = button_create(_xpos, _y_pos, false, _grid_w * global.room_button_w, _grid_h * global.room_button_w);
  _button_inst.color = make_color_rgb(40, 40, 40);
  _button_inst.mask_index = asset_get_index("spr_grid_room_" + string(_grid_w) + "x" + string(_grid_h) + "_mask");
  var _rooms = array_length(obj_dungeon_grid.room_buttons);
  array_insert(obj_dungeon_grid.room_buttons, _rooms, new room_button_create_struct(_button_inst, _room_index, _grid_x, _grid_y, _grid_w, _grid_h));
}

/// @function room_button_add_room(_room_index, _new_room, _button_grid_x, _button_grid_y, _room_grid_w, _room_grid_h)
/// @desc Links a room to its button. Larger rooms get one large button in place of the small ones they
/// cover.
/// @param {Real} _room_index Index of the room, or -1 for none
/// @param {Bool} _new_room True to add a new room to the dungeon as well
/// @param {Real} _button_grid_x Grid x of the button
/// @param {Real} _button_grid_y Grid y of the button
/// @param {Real} _room_grid_w Width of the room in grid cells
/// @param {Real} _room_grid_h Height of the room in grid cells
function room_button_add_room(_room_index, _new_room, _button_grid_x, _button_grid_y, _room_grid_w, _room_grid_h) {
  var _room_array = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms;
  var _rooms = array_length(_room_array);
  var _button_index = get_room_button_index_from_grid(_button_grid_x, _button_grid_y);

  if (_new_room)
    array_insert(_room_array, _rooms, new room_create_struct(_button_grid_x, _button_grid_y, _room_grid_w, _room_grid_h));

  // Delete any buttons that overlap new resized button
  if (_room_grid_w != 1 || _room_grid_h != 1) {
    var _delete_buttons = ds_list_create();
    for (var i = 0; i < array_length(obj_dungeon_grid.room_buttons); i++) {
      var _b2x = obj_dungeon_grid.room_buttons[i].GridX;
      var _b2y = obj_dungeon_grid.room_buttons[i].GridY;
      if (point_in_rectangle(_b2x, _b2y, _button_grid_x, _button_grid_y, _button_grid_x + _room_grid_w - 1, _button_grid_y + _room_grid_h - 1))
        ds_list_add(_delete_buttons, i);
    }
    for (var _b = 0; _b < ds_list_size(_delete_buttons); _b++)
      room_button_delete(_delete_buttons[| _b] - _b);

    ds_list_destroy(_delete_buttons);

    // Create new button
    room_button_create(_room_index, _button_grid_x, _button_grid_y, _room_grid_w, _room_grid_h);
  } else {
    obj_dungeon_grid.room_buttons[_button_index].room_index = _room_index;
  }
}

/// @function room_buttons_grid_create()
/// @desc Removes every room button and fills the grid with free cells.
function room_buttons_grid_create() {
  // Destroy all existing buttons first
  var _room_buttons = array_length(obj_dungeon_grid.room_buttons);
  for (var i = 0; i < _room_buttons; i++) {
    room_button_delete(0);
  }
  obj_dungeon_grid.room_buttons = 0;
  obj_dungeon_grid.room_buttons = array_create(0);

  // Create new grid
  for (var _grid_y = 0; _grid_y < DUNGEON_GRID_MAX; _grid_y++) {
    for (var _grid_x = 0; _grid_x < DUNGEON_GRID_MAX; _grid_x++) {
      room_button_create(-1, _grid_x, _grid_y, 1, 1);
    }
  }
}

/// @function room_buttons_load_from_dungeon()
/// @desc Rebuilds the room buttons for the dungeon that is open, and opens its first room.
function room_buttons_load_from_dungeon() {
  room_buttons_grid_create();

  // Load room buttons
  var _rooms = array_length(global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms);
  for (var _room_index = 0; _room_index < _rooms; _room_index++) {
    var _grid_x = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[_room_index].GridX;
    var _grid_y = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[_room_index].GridY;
    var _grid_w = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[_room_index].GridW;
    var _grid_h = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[_room_index].GridH;
    room_button_add_room(_room_index, false, _grid_x, _grid_y, _grid_w, _grid_h);
  }

  global.active_room = 0;

  room_button_activate();
}

/// @function room_button_delete(_button_index)
/// @desc Removes a room button.
/// @param {Real} _button_index Index of the room button
function room_button_delete(_button_index) {
  instance_destroy(obj_dungeon_grid.room_buttons[_button_index].button_inst);
  delete obj_dungeon_grid.room_buttons[_button_index];
  array_delete(obj_dungeon_grid.room_buttons, _button_index, 1);
}

/// @function room_button_activate()
/// @desc Refreshes the doors and section buttons after another room was opened.
function room_button_activate() {
  obj_dungeon_room.selected_door = noone;

  doors_refresh();

  global.section_active = false;

  section_buttons_refresh();
}

/// @function get_room_button_index_from_room_index(_room_index)
/// @desc Finds the button of a room.
/// @param {Real} _room_index Index of the room, or -1 for none
/// @return {Real} Index of the button, or -1
function get_room_button_index_from_room_index(_room_index) {
  var _room_buttons = array_length(obj_dungeon_grid.room_buttons);
  for (var _button_index = 0; _button_index < _room_buttons; _button_index++) {
    var _button = obj_dungeon_grid.room_buttons[_button_index];

    if (_button.room_index == _room_index)
      return _button_index;
  }

  return -1;
}

/// @function get_room_button_index_from_grid(_grid_x, _grid_y)
/// @desc Finds the button at a grid position.
/// @param {Real} _grid_x Grid x
/// @param {Real} _grid_y Grid y
/// @return {Real} Index of the button, or -1
function get_room_button_index_from_grid(_grid_x, _grid_y) {
  var _room_buttons = array_length(obj_dungeon_grid.room_buttons);
  for (var _button_index = 0; _button_index < _room_buttons; _button_index++) {
    var _button = obj_dungeon_grid.room_buttons[_button_index];
    if (_button.GridX == _grid_x && _button.GridY == _grid_y)
      return _button_index;
  }

  return -1;
}

/// @function get_room_button_index_from_button_inst(_button_inst)
/// @desc Finds the room button that uses a button instance.
/// @param {Id.Instance} _button_inst Button instance
/// @return {Real} Index of the button, or -1
function get_room_button_index_from_button_inst(_button_inst) {
  var _room_buttons = array_length(obj_dungeon_grid.room_buttons);
  for (var _button_index = 0; _button_index < _room_buttons; _button_index++) {
    var _button = obj_dungeon_grid.room_buttons[_button_index];

    if (_button.button_inst == _button_inst)
      return _button_index;
  }

  return -1;
}

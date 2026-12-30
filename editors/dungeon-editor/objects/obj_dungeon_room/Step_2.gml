/// @description obj_dungeon_room End Step Event - Adds, changes and removes doors

var _room_array = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms;
if (array_length(_room_array) == 0) {
  chk_lower_floor.visible = false;
  exit;
} else {
  chk_lower_floor.visible = true;
}

var _door_array = _room_array[global.active_room].Doors;
var _rooms = array_length(_room_array);
var _doors = array_length(_door_array);

var _active_room_grid_x = _room_array[global.active_room].GridX;
var _active_room_grid_y = _room_array[global.active_room].GridY;
var _active_room_grid_w = _room_array[global.active_room].GridW;
var _active_room_grid_h = _room_array[global.active_room].GridH;

sprite_index = asset_get_index("spr_room_" + string(_active_room_grid_w) + "x" + string(_active_room_grid_h) + "_upper");

chk_lower_floor.y = y + sprite_height + 8;

with (obj_room_door) {
  if (Position > 12 && !obj_dungeon_room.chk_lower_floor.chk_status)
    continue;

  if (clicked_l || clicked_r) {
    // Collect data before executing actions

    // Check surrounding rooms and get their sizes so we can figure out which door position this door is next to

    var _active_room_button_index = get_room_button_index_from_room_index(global.active_room);
    var _active_room_button = obj_dungeon_grid.room_buttons[_active_room_button_index];

    // Coordinates of the small doors on the room button
    var _active_room_button_door_x = global.door_coordinates[room_size_index(_active_room_button.GridW, _active_room_button.GridH)][Position].x / 4;
    var _active_room_button_door_y = global.door_coordinates[room_size_index(_active_room_button.GridW, _active_room_button.GridH)][Position].y / 4;

    var _door_types = 5;

    switch (Position) {
      case 1:
      case 11:
      case 12:
      case 13:
      case 23:
      case 24:
        // Check Up
        var _connected_room_button_inst = instance_position(_active_room_button.button_inst.x + _active_room_button_door_x, _active_room_button.button_inst.y + _active_room_button_door_y - 16, obj_button);
        break;

      case 5:
      case 6:
      case 7:
      case 17:
      case 18:
      case 19:
        // Check Down
        var _connected_room_button_inst = instance_position(_active_room_button.button_inst.x + _active_room_button_door_x, _active_room_button.button_inst.y + _active_room_button_door_y + 16, obj_button);
        break;

      case 8:
      case 9:
      case 10:
      case 20:
      case 21:
      case 22:
        // Check Left
        var _connected_room_button_inst = instance_position(_active_room_button.button_inst.x + _active_room_button_door_x - 16, _active_room_button.button_inst.y + _active_room_button_door_y, obj_button);
        break;

      case 2:
      case 3:
      case 4:
      case 14:
      case 15:
      case 16:
        // Check Right
        var _connected_room_button_inst = instance_position(_active_room_button.button_inst.x + _active_room_button_door_x + 16, _active_room_button.button_inst.y + _active_room_button_door_y, obj_button);
        break;
    }

    var _connected_room_button_index = get_room_button_index_from_button_inst(_connected_room_button_inst);
    var _connected_room_index = -1;
    var _connected_door_pos = -1;
    if (_connected_room_button_index != -1) {
      var _connected_room_button = obj_dungeon_grid.room_buttons[_connected_room_button_index];

      var _active_room_size = string(_active_room_button.GridW) + "x" + string(_active_room_button.GridH);
      var _connected_room_size = string(_connected_room_button.GridW) + "x" + string(_connected_room_button.GridH);

      _connected_door_pos = door_get_connected_pos(_active_room_button.GridX, _active_room_button.GridY, _active_room_size, _connected_room_button.GridX, _connected_room_button.GridY, _connected_room_size, Position);

      if (_connected_door_pos == -1)
        continue; // Door can't be connected

      _connected_room_index = room_get_index(_connected_room_button.GridX, _connected_room_button.GridY);
    }
  }

  // Execute mouse actions
  if (clicked_l) {
    if (other.selected_door == id) {
      other.selected_door.Status = (other.selected_door.Status + 1) mod _door_types;
      _door_array = _room_array[global.active_room].Doors;
      _door_array[door_get_index(global.active_room, other.selected_door.Position)].Status = other.selected_door.Status;
    }

    other.selected_door = id;

    if (!Enabled) {
      Enabled = true;

      if (Position > 12)
        _active_room_button.LowerFloor = true;

      var _rsi_a = room_size_index(_active_room_button.GridW, _active_room_button.GridH);

      if (_connected_room_button_index != -1 && !keyboard_check(vk_control)) { // If there's no adjacent room button, or control is held, then don't create an adjacent room

        var _rsi_c = room_size_index(_connected_room_button.GridW, _connected_room_button.GridH);

        if (_connected_room_index == -1) {
          // No adjacent room found and there's a button at that position, so create a room so we can put adjacent door
          var _room_index = _rooms;
          array_insert(_room_array, _room_index, new room_create_struct(_connected_room_button.GridX, _connected_room_button.GridY, _connected_room_button.GridW, _connected_room_button.GridH));
          array_insert(_room_array[_room_index].Doors, 0, new door_create_struct(_rsi_c, _connected_door_pos, global.active_room, other.selected_door.Position));
          _connected_room_index = _room_index;
          _connected_room_button.room_index = _connected_room_index;
          var _rooms = array_length(_room_array);
          if (_connected_door_pos > 12)
            _connected_room_button.LowerFloor = true;
        } else {
          // Check to see if there's already a door at the connected door position. If so, don't add door
          var _add_connected_door = true;
          var _connected_door_array = _room_array[_connected_room_index].Doors;
          for (var _door_index = 0; _door_index < array_length(_connected_door_array); _door_index++) {
            var _door = _connected_door_array[_door_index];
            if (_door.Position == _connected_door_pos) {
              _door.ConnectedRoomIndex = global.active_room;
              _add_connected_door = false;
              break;
            }
          }
          if (_add_connected_door)
            array_insert(_room_array[_connected_room_index].Doors, 0, new door_create_struct(_rsi_c, _connected_door_pos, global.active_room, other.selected_door.Position));
        }
      }

      _doors = array_length(_door_array);
      array_insert(_door_array, _doors, new door_create_struct(_rsi_a, Position, _connected_room_index, _connected_door_pos));
    }

    doors_refresh();
  }

  if (clicked_r && Enabled) {
    // Delete door
    Enabled = false;
    other.selected_door = noone;
    var _d_index = door_get_index(global.active_room, Position);
    if (_d_index != -1)
      array_delete(_door_array, _d_index, 1);

    if (_connected_room_index != -1) {
      var _d_index = door_get_index(_connected_room_index, _connected_door_pos);
      if (_d_index != -1)
        array_delete(_room_array[_connected_room_index].Doors, _d_index, 1);
    }

    doors_refresh();
  }
}


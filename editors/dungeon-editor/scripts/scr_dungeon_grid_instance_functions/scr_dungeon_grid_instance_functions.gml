

/// @function dungeon_grid_step_select_dungeon(_reset_view)
/// @desc Opens another dungeon when a class or arrow button is clicked.
/// @self Id.Instance
/// @param {Bool} _reset_view True when the view has to be reset
/// @return {Bool} True when the view has to be reset
function dungeon_grid_step_select_dungeon(_reset_view) {
  var _old_dungeon_index = global.dungeon_index;
  var _old_dungeon_class = global.dungeon_class;
  var _set_dungeon_index = _old_dungeon_index;
  var _set_dungeon_class = _old_dungeon_class;

  var _last_dungeon = array_length(global.data_dungeons[global.dungeon_class]) - 1;

  if (chk_dungeon_class[DUNGEON_CLASS.CASTLE].clicked_l) {
    _set_dungeon_index = 0;
    _set_dungeon_class = DUNGEON_CLASS.CASTLE;
  }
  if (chk_dungeon_class[DUNGEON_CLASS.CASTLE_BASEMENT].clicked_l) {
    _set_dungeon_index = 0;
    _set_dungeon_class = DUNGEON_CLASS.CASTLE_BASEMENT;
  }
  if (chk_dungeon_class[DUNGEON_CLASS.CASTLE_JAILS].clicked_l) {
    _set_dungeon_index = 0;
    _set_dungeon_class = DUNGEON_CLASS.CASTLE_JAILS;
  }
  if (chk_dungeon_class[DUNGEON_CLASS.CATACOMBS_SEWERS].clicked_l) {
    _set_dungeon_index = 0;
    _set_dungeon_class = DUNGEON_CLASS.CATACOMBS_SEWERS;
  }
  if (chk_dungeon_class[DUNGEON_CLASS.BOSSES_RUINS].clicked_l) {
    _set_dungeon_index = 0;
    _set_dungeon_class = DUNGEON_CLASS.BOSSES_RUINS;
  }
  if (chk_dungeon_class[DUNGEON_CLASS.AGHANIM].clicked_l) {
    _set_dungeon_index = 0;
    _set_dungeon_class = DUNGEON_CLASS.AGHANIM;
  }
  if (chk_dungeon_class[DUNGEON_CLASS.SPECIAL].clicked_l) {
    _set_dungeon_index = 0;
    _set_dungeon_class = DUNGEON_CLASS.SPECIAL;
  }

  if (btn_dungeon_start.clicked_l) {
    _set_dungeon_index = 0;
  }
  if (btn_dungeon_prev10.clicked_l) {
    _set_dungeon_index -= 10;
    _set_dungeon_index = clamp(_set_dungeon_index, 0, _last_dungeon);
  }
  if (btn_dungeon_prev1.clicked_l) {
    _set_dungeon_index = clamp(--_set_dungeon_index, 0, _last_dungeon);
  }
  if (btn_dungeon_next1.clicked_l) {
    _set_dungeon_index = clamp(++_set_dungeon_index, 0, _last_dungeon);
  }
  if (btn_dungeon_next10.clicked_l) {
    _set_dungeon_index += 10;
    _set_dungeon_index = clamp(_set_dungeon_index, 0, _last_dungeon);
  }
  if (btn_dungeon_end.clicked_l) {
    _set_dungeon_index = _last_dungeon;
  }

  if (_set_dungeon_index != _old_dungeon_index || _set_dungeon_class != _old_dungeon_class) {
    global.dungeon_index = _set_dungeon_index;
    global.dungeon_class = _set_dungeon_class;
    chk_dungeon_class[DUNGEON_CLASS.CASTLE].chk_status = false;
    chk_dungeon_class[DUNGEON_CLASS.CASTLE_BASEMENT].chk_status = false;
    chk_dungeon_class[DUNGEON_CLASS.CASTLE_JAILS].chk_status = false;
    chk_dungeon_class[DUNGEON_CLASS.CATACOMBS_SEWERS].chk_status = false;
    chk_dungeon_class[DUNGEON_CLASS.BOSSES_RUINS].chk_status = false;
    chk_dungeon_class[DUNGEON_CLASS.AGHANIM].chk_status = false;
    chk_dungeon_class[DUNGEON_CLASS.SPECIAL].chk_status = false;
    chk_dungeon_class[global.dungeon_class].chk_status = true;
    room_buttons_load_from_dungeon();
    special_object_buttons_refresh();
    _reset_view = true;
  }

  return _reset_view;
}

/// @function dungeon_grid_step_room_size()
/// @desc Picks the size of new rooms.
/// @self Id.Instance
function dungeon_grid_step_room_size() {
  for (var _btn_room_size_x = 1; _btn_room_size_x <= 2; _btn_room_size_x++) {
    for (var _btn_room_size_y = 1; _btn_room_size_y <= 2; _btn_room_size_y++) {
      if (btn_room[_btn_room_size_x][_btn_room_size_y].clicked_l) {
        btn_room[btn_room_last_active_x][btn_room_last_active_y].active = false;
        btn_room[_btn_room_size_x][_btn_room_size_y].active = true;
        btn_room_last_active_x = _btn_room_size_x;
        btn_room_last_active_y = _btn_room_size_y;
        room_set_grid_w = _btn_room_size_x;
        room_set_grid_h = _btn_room_size_y;
      }
    }
  }
}

/// @function dungeon_grid_step_delete_room()
/// @desc Deletes the open room, its doors and its button.
/// @self Id.Instance
/// @return {Bool} True if the caller has to stop here
function dungeon_grid_step_delete_room() {
  if (btn_room_del.clicked_l) {
    var _room_array = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms;
    var _rooms = array_length(_room_array);
    if (_rooms == 0)
      return true;

    var _room_button_index = get_room_button_index_from_room_index(global.active_room);

    // Delete all connected doors
    var _door_array = _room_array[global.active_room].Doors;
    var _doors = array_length(_door_array);
    for (var _door_index = 0; _door_index < _doors; _door_index++) {
      var _door = _door_array[_door_index];
      var _connected_room_index = _door.ConnectedRoomIndex;

      if (_connected_room_index == -1)
        continue;

      var _connected_room_door_array = _room_array[_connected_room_index].Doors;
      var _connected_doors = array_length(_connected_room_door_array);

      for (var _connected_door_index = 0; _connected_door_index < _connected_doors; _connected_door_index++) {
        var _connected_door = _connected_room_door_array[_connected_door_index];
        if (_connected_door.Position == _door.ConnectedDoorPos) {
          var _d_index = door_get_index(_connected_room_index, _connected_door.Position);
          if (_d_index != -1)
            array_delete(_connected_room_door_array, _d_index, 1);
          break;
        }
      }
    }

    // All ConnectedRoomIndex of doors need to have their ConnectedRoomIndex subtracted by 1 if it's larger than the deleted room
    for (var _room_index = 0; _room_index < _rooms; _room_index++) {
      _door_array = _room_array[_room_index].Doors;
      _doors = array_length(_door_array);
      for (var _door_index = 0; _door_index < _doors; _door_index++) {
        if (_door_array[_door_index].ConnectedRoomIndex > global.active_room)
          _door_array[_door_index].ConnectedRoomIndex--;
      }
    }

    var _rx = room_buttons[_room_button_index].GridX;
    var _ry = room_buttons[_room_button_index].GridY;
    var _rw = room_buttons[_room_button_index].GridW;
    var _rh = room_buttons[_room_button_index].GridH;

    room_button_delete(_room_button_index);

    if (_rw == 1 && _rh == 1) {
      room_button_create(-1, _rx, _ry, 1, 1);
    } else if (_rw == 1 && _rh == 2) {
      room_button_create(-1, _rx, _ry, 1, 1);
      room_button_create(-1, _rx, _ry + 1, 1, 1);
    } else if (_rw == 2 && _rh == 1) {
      room_button_create(-1, _rx, _ry, 1, 1);
      room_button_create(-1, _rx + 1, _ry, 1, 1);
    } else if (_rw == 2 && _rh == 2) {
      room_button_create(-1, _rx, _ry, 1, 1);
      room_button_create(-1, _rx + 1, _ry, 1, 1);
      room_button_create(-1, _rx, _ry + 1, 1, 1);
      room_button_create(-1, _rx + 1, _ry + 1, 1, 1);
    }

    // All room buttons with index above active room index must be subtracted by 1
    var _buttons = array_length(room_buttons);
    for (var _button_index = 0; _button_index < _buttons; _button_index++) {
      if (room_buttons[_button_index].room_index > global.active_room)
        room_buttons[_button_index].room_index--;
    }

    global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[global.active_room].Doors = 0;

    doors_refresh();

    array_delete(global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms, global.active_room, 1);

    global.active_room = 0;

    room_button_activate();
  }

  return false;
}

/// @function dungeon_grid_step_click_room()
/// @desc Opens the room that was clicked, or adds one to a free cell.
/// @self Id.Instance
function dungeon_grid_step_click_room() {
  var _buttons = array_length(room_buttons);
  for (var _button_index = 0; _button_index < _buttons; _button_index++) {
    if (room_buttons[_button_index].button_inst.clicked_l) {
      var _room_array = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms;
      var _rooms = array_length(_room_array);

      var _bx = room_buttons[_button_index].GridX;
      var _by = room_buttons[_button_index].GridY;

      // Check if clicking on an existing room
      var _add_room = true;
      if (room_buttons[_button_index].room_index != -1) {
        // Button has a room index, so there's a room associated with it.
        _add_room = false;
        global.active_room = room_buttons[_button_index].room_index;
      } else {
        // No room exists in that button, so check to see if it's possible to create one

        // Check if new room would go out of bounds
        if (_bx + room_set_grid_w > DUNGEON_GRID_MAX || _by + room_set_grid_h > DUNGEON_GRID_MAX) {
          break;
        } else {
          // Room is in bound, so perform more checks
          for (var _room_index = 0; _room_index < _rooms; _room_index++) {
            var _rx = _room_array[_room_index].GridX;
            var _ry = _room_array[_room_index].GridY;
            var _rw = _room_array[_room_index].GridW;
            var _rh = _room_array[_room_index].GridH;

            if (point_in_rectangle(_bx, _by, _rx, _ry, _rx + _rw - 1, _ry + _rh - 1)) {
              // Clicked on a room, set active room to this one, don't create new room
              global.active_room = _room_index;
              _add_room = false;
              break;
            }

            if (rectangle_in_rectangle(_bx, _by, _bx + room_set_grid_w - 1, _by + room_set_grid_h - 1, _rx, _ry, _rx + _rw - 1, _ry + _rh - 1)) {
              // New room would overlap, don't create new room
              _add_room = false;
              break;
            }
          }
        }
      }

      if (_add_room) {
        room_button_add_room(_rooms, true, _bx, _by, room_set_grid_w, room_set_grid_h);
        global.active_room = _rooms;
      }

      room_button_activate();

      if (warp_set) {
        var _from_room = _room_array[warp_room_index];
        var _to_room = _room_array[room_buttons[_button_index].room_index];
        _from_room.Warp_DestGridPosition = (_to_room.GridY * 8) + _to_room.GridX;
        warp_set = false;
      }

      break;
    }
  }
}

/// @function dungeon_grid_step_set_section(_active_room)
/// @desc Puts the clicked section in the open room.
/// @self Id.Instance
/// @param {Struct} _active_room Room that is open
function dungeon_grid_step_set_section(_active_room) {
  // Section Buttons
  for (var i = 1; i <= 30; i++) {
    if (btn_section[i].clicked_l) {
      _active_room[$ "Section_ID"] = i;

      global.section_active = true;

      section_buttons_refresh();

      break;
    }
  }
}

/// @function dungeon_grid_step_section_type(_active_room)
/// @desc Changes or removes the section of the open room.
/// @self Id.Instance
/// @param {Struct} _active_room Room that is open
function dungeon_grid_step_section_type(_active_room) {
  // Selected Section buttons
  if (_active_room[$ "Section_ID"] > 0) {
    if (btn_section_rail.clicked_l)
      _active_room[$ "Section_WallType"] = SECTION_WALL_TYPE.RAIL;

    for (var i = 0; i < 2; i++) {
      if (btn_section_switch_block[i].clicked_l) {
        _active_room[$ "Section_WallType"] = SECTION_WALL_TYPE.SWITCH_BLOCK;
        _active_room[$ "Section_Color"] = i;
      }
    }

    if (btn_section_delete.clicked_l) {
      _active_room[$ "Section_ID"] = 0;
      _active_room[$ "SpecialObjSection"] = 0;
      _active_room[$ "Section_WallType"] = SECTION_WALL_TYPE.RAIL;

      global.section_active = false;

      section_buttons_refresh();
    }
  }
}

/// @function dungeon_grid_step_special_object(_active_room)
/// @desc Adds or removes the special object that was clicked.
/// @self Id.Instance
/// @param {Struct} _active_room Room that is open
function dungeon_grid_step_special_object(_active_room) {
  if (btn_section_key.clicked_l) {
    _active_room[$ "SpecialObj"] = (_active_room[$ "SpecialObj"] != SPECIAL_OBJECT.KEY ? SPECIAL_OBJECT.KEY : 0);
    _active_room[$ "SpecialObjSection"] = (global.section_active ? _active_room[$ "Section_ID"] : 0);
  }

  if (btn_section_special_room.clicked_l) {
    _active_room[$ "SpecialObj"] = (_active_room[$ "SpecialObj"] != SPECIAL_OBJECT.SPECIAL_ROOM ? SPECIAL_OBJECT.SPECIAL_ROOM : 0);
    _active_room[$ "SpecialObjSection"] = (global.section_active ? _active_room[$ "Section_ID"] : 0);
  }

  if (btn_section_crystal.clicked_l) {
    _active_room[$ "SpecialObj"] = (_active_room[$ "SpecialObj"] != SPECIAL_OBJECT.CRYSTAL ? SPECIAL_OBJECT.CRYSTAL : 0);
    _active_room[$ "SpecialObjSection"] = (global.section_active ? _active_room[$ "Section_ID"] : 0);
  }

  if (btn_section_door_switch.clicked_l) {
    _active_room[$ "SpecialObj"] = (_active_room[$ "SpecialObj"] != SPECIAL_OBJECT.DOOR_SWITCH ? SPECIAL_OBJECT.DOOR_SWITCH : 0);
    _active_room[$ "SpecialObjSection"] = (global.section_active ? _active_room[$ "Section_ID"] : 0);
  }

  if (btn_section_enemy_trap.clicked_l) {
    _active_room[$ "SpecialObj"] = (_active_room[$ "SpecialObj"] != SPECIAL_OBJECT.ENEMY_TRAP ? SPECIAL_OBJECT.ENEMY_TRAP : 0);
    _active_room[$ "SpecialObjSection"] = (global.section_active ? _active_room[$ "Section_ID"] : 0);
  }

  if (btn_section_warp.clicked_l) {
    _active_room[$ "SpecialObj"] = (_active_room[$ "SpecialObj"] != SPECIAL_OBJECT.WARP ? SPECIAL_OBJECT.WARP : 0);
    _active_room[$ "SpecialObjSection"] = (global.section_active ? _active_room[$ "Section_ID"] : 0);
  }

  if (btn_section_boss.clicked_l) {
    _active_room[$ "SpecialObj"] = (_active_room[$ "SpecialObj"] != SPECIAL_OBJECT.BOSS ? SPECIAL_OBJECT.BOSS : 0);
    _active_room[$ "SpecialObjSection"] = (global.section_active ? _active_room[$ "Section_ID"] : 0);
  }

  if (btn_section_house.clicked_l) {
    _active_room[$ "SpecialObj"] = (_active_room[$ "SpecialObj"] != SPECIAL_OBJECT.HOUSE ? SPECIAL_OBJECT.HOUSE : 0);
    _active_room[$ "SpecialObjSection"] = (global.section_active ? _active_room[$ "Section_ID"] : 0);
  }

  if (btn_section_jail.clicked_l) {
    _active_room[$ "SpecialObj"] = (_active_room[$ "SpecialObj"] != SPECIAL_OBJECT.JAIL ? SPECIAL_OBJECT.JAIL : 0);
    _active_room[$ "SpecialObjSection"] = (global.section_active ? _active_room[$ "Section_ID"] : 0);
  }

  if (btn_section_jail_key.clicked_l) {
    _active_room[$ "SpecialObj"] = (_active_room[$ "SpecialObj"] != SPECIAL_OBJECT.JAIL_KEY ? SPECIAL_OBJECT.JAIL_KEY : 0);
    _active_room[$ "SpecialObjSection"] = (global.section_active ? _active_room[$ "Section_ID"] : 0);
  }
}

/// @function dungeon_grid_step_shift(_reset_view)
/// @desc Moves all rooms of the dungeon by one cell.
/// @self Id.Instance
/// @param {Bool} _reset_view True when the view has to be reset
/// @return {Bool} True when the view has to be reset
function dungeon_grid_step_shift(_reset_view) {
  var _shift_x = 0;
  var _shift_y = 0;

  if (btn_shift_up.clicked_l)
    _shift_y = -1;
  if (btn_shift_down.clicked_l)
    _shift_y = 1;
  if (btn_shift_left.clicked_l)
    _shift_x = -1;
  if (btn_shift_right.clicked_l)
    _shift_x = 1;

  if (_shift_x != 0 || _shift_y != 0) {
    var _dungeon_rooms = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms;
    var _rooms = array_length(_dungeon_rooms);

    // Check if edges are reached
    for (var i = 0; i < _rooms; i++) {
      var _room = _dungeon_rooms[i];
      if ((_room.GridX == 0 && _shift_x = -1) || (_room.GridX == 7 && _shift_x = 1))
        _shift_x = 0;
      if ((_room.GridY == 0 && _shift_y = -1) || (_room.GridY == 7 && _shift_y = 1))
        _shift_y = 0;
    }

    var _shift = _shift_x != 0 || _shift_y != 0;

    for (var i = 0; i < _rooms && _shift; i++) {
      var _room = _dungeon_rooms[i];

      _room.x += (_shift_x * 256);
      _room.y += (_shift_y * 256);

      _room.GridX += _shift_x;
      _room.GridY += _shift_y;

      if (_room.Warp_DestGridPosition != -1) {
        _room.Warp_DestGridPosition += _shift_x;
        _room.Warp_DestGridPosition += (_shift_y * 8);
      }
    }

    if (_shift) {
      room_buttons_load_from_dungeon();
      _reset_view = true;
    }
  }

  return _reset_view;
}

/// @function dungeon_grid_step_zoom()
/// @desc Zooms the grid with the mouse wheel.
/// @self Id.Instance
function dungeon_grid_step_zoom() {
  var _cam_new_w = cam_current_w;
  if (mouse_wheel_up()) {
    _cam_new_w = cam_current_w * 0.8;
    if (_cam_new_w < original_cam_w / 8)
      _cam_new_w = original_cam_w / 8;
    update_zoom = true;
  }
  if (mouse_wheel_down()) {
    _cam_new_w = cam_current_w * 1.2;
    if (_cam_new_w > original_cam_w)
      _cam_new_w = original_cam_w;

    update_zoom = true;
  }

  if (update_zoom) {
    var _cam_new_h = _cam_new_w * cam_ratio;

    var _mx_ratio = (mouse_x - camera_get_view_x(view_camera[1])) / cam_current_w;
    var _my_ratio = (mouse_y - camera_get_view_y(view_camera[1])) / cam_current_h;

    var _cam_new_x = round(mouse_x - (_mx_ratio * _cam_new_w));
    var _cam_new_y = round(mouse_y - (_my_ratio * _cam_new_h));

    camera_set_view_size(view_camera[1], _cam_new_w, _cam_new_h);
    camera_set_view_pos(view_camera[1], _cam_new_x, _cam_new_y);

    cam_current_w = _cam_new_w;
    cam_current_h = _cam_new_h;

    update_zoom = false;
  }
}

/// @function dungeon_grid_step_pan()
/// @desc Moves the grid while the middle mouse button is held.
/// @self Id.Instance
function dungeon_grid_step_pan() {
  if (mouse_check_button_pressed(mb_middle)) {
    win_move_mx = mouse_x;
    win_move_my = mouse_y;
  }

  panning = false;
  if (mouse_check_button(mb_middle)) {
    panning = true;
    var _cam_x = camera_get_view_x(view_camera[1]);
    var _cam_y = camera_get_view_y(view_camera[1]);
    var _cam_w = camera_get_view_width(view_camera[1]);
    var _cam_h = camera_get_view_height(view_camera[1]);

    if (window_view_mouse_get_x(1) >= _cam_x && window_view_mouse_get_x(1) < _cam_x + _cam_w - 1 && window_view_mouse_get_y(1) >= _cam_y && window_view_mouse_get_y(1) < _cam_y + _cam_h - 1) {
      win_move_pos_x = win_move_mx - window_view_mouse_get_x(1);
      win_move_pos_y = win_move_my - window_view_mouse_get_y(1);
      var _new_x = camera_get_view_x(view_camera[1]) + win_move_pos_x;
      var _new_y = camera_get_view_y(view_camera[1]) + win_move_pos_y;
      camera_set_view_pos(view_camera[1], _new_x, _new_y);
    }
  }
}

/// @function dungeon_grid_draw_labels()
/// @desc Draws the dungeon number, the grid coordinates and the warp destination.
/// @self Id.Instance
/// @return {Real} Number of rooms in the dungeon
function dungeon_grid_draw_labels() {
  // Draw Dungeon No
  draw_set_font(fnt_button);
  draw_set_color(#0064c8);
  draw_set_halign(fa_center);

  var _dungeons = array_length(global.data_dungeons[global.dungeon_class]);
  var _str = string(global.dungeon_index) + (_dungeons < 10 ? " / " : "/") + string(_dungeons - 1);

  draw_text(global.dungeon_grid_x_2 + 96, 8, _str);
  draw_set_halign(fa_left);

  // Coordinates
  draw_set_color(#AAAAAA);
  for (var _x = 0; _x < 8; _x++) {
    draw_text(global.dungeon_grid_x - 166 + (_x * 32), global.dungeon_grid_y - 60, string(_x));
  }
  for (var _y = 0; _y < 8; _y++) {
    draw_text(global.dungeon_grid_x - 190, global.dungeon_grid_y - 37 + (_y * 32), string(_y));
  }

  var _rooms = array_length(global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms);

  // Warp Dest Coordinate
  if (_rooms > 0) {
    var _warp_dest = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[global.active_room].Warp_DestGridPosition;

    var _dest_str;
    if (_warp_dest == -1) {
      _dest_str = warp_set ? "Select" : "none";
    } else {
      var _x = _warp_dest mod 8;
      var _y = _warp_dest div 8;
      _dest_str = "(" + string(_x) + "," + string(_y) + ")";
    }
    draw_text(8, 282, "Warp Dest: " + _dest_str);
  }

  return _rooms;
}

/// @function dungeon_grid_draw_doors(_room_index, _rsi, _room_x, _room_y)
/// @desc Draws the doors of a room on the grid.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room
/// @param {Enum.ROOM_SIZE} _rsi Size of the room
/// @param {Real} _room_x X position of the room on the grid
/// @param {Real} _room_y Y position of the room on the grid
function dungeon_grid_draw_doors(_room_index, _rsi, _room_x, _room_y) {
  // Draw doors
  var _doors = array_length(global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[_room_index].Doors);

  for (var _door_index = 0; _door_index < _doors; _door_index++) {
    var _door_status = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[_room_index].Doors[_door_index].Status;
    var _door_position = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[_room_index].Doors[_door_index].Position;
    var _door_location = global.data_dungeons[global.dungeon_class][global.dungeon_index].Rooms[_room_index].Doors[_door_index].Location;
    var _door_pos_x = _room_x + (global.door_coordinates[_rsi][_door_position].x / 4);
    var _door_pos_y = _room_y + (global.door_coordinates[_rsi][_door_position].y / 4);

    var _door_color = door_status_colors[_door_status];

    draw_sprite_ext(_door_location == "Top" || _door_location == "Bottom" ? spr_door_grid_tb : spr_door_grid_lr, 0, _door_pos_x, _door_pos_y, 1, 1, 0, _door_color, 1);
  }
}

/// @function dungeon_grid_init_button_positions()
/// @desc Sets where each group of buttons starts.
/// @self Id.Instance
function dungeon_grid_init_button_positions() {
  // Button positions
  btn_pos_x[BUTTON_POS.TOP_LEFT] = 4;
  btn_pos_y[BUTTON_POS.TOP_LEFT] = 4;

  btn_pos_x[BUTTON_POS.DUNGEON_GRID_TOP] = global.dungeon_grid_x_2;
  btn_pos_y[BUTTON_POS.DUNGEON_GRID_TOP] = btn_pos_y[BUTTON_POS.TOP_LEFT];

  btn_pos_x[BUTTON_POS.DUNGEON_GRID_BELOW] = global.dungeon_grid_x_2;
  btn_pos_y[BUTTON_POS.DUNGEON_GRID_BELOW] = (global.dungeon_grid_y + global.dungeon_grid_h + 10) / 2;

  btn_pos_x[BUTTON_POS.SPECIAL_OBJS] = global.dungeon_grid_x_2;
  btn_pos_y[BUTTON_POS.SPECIAL_OBJS] = btn_pos_y[BUTTON_POS.DUNGEON_GRID_BELOW] + 24;

  btn_pos_x[BUTTON_POS.SECTIONS] = global.dungeon_grid_x_2;
  btn_pos_y[BUTTON_POS.SECTIONS] = btn_pos_y[BUTTON_POS.SPECIAL_OBJS] + 27;

  btn_pos_x[BUTTON_POS.SECTION_TYPE] = global.dungeon_grid_x_2;
  btn_pos_y[BUTTON_POS.SECTION_TYPE] = btn_pos_y[BUTTON_POS.SECTIONS] + 142;

  btn_pos_x[BUTTON_POS.WARPS] = 960; // btn_pos_x[BUTTON_POS.TOP_LEFT];
  btn_pos_y[BUTTON_POS.WARPS] = 10; // btn_pos_y[BUTTON_POS.DUNGEON_GRID_BELOW];

  btn_pos_warp_clear_x = btn_pos_x[BUTTON_POS.TOP_LEFT];
  btn_pos_warp_clear_y = btn_pos_y[BUTTON_POS.DUNGEON_GRID_BELOW];

  btn_pos_x[BUTTON_POS.SHIFT] = 120;
  btn_pos_y[BUTTON_POS.SHIFT] = 4;
}

/// @function dungeon_grid_create_dungeon_buttons()
/// @desc Creates the buttons for dungeons and rooms.
/// @self Id.Instance
function dungeon_grid_create_dungeon_buttons() {
  var _btn_x = btn_pos_x[BUTTON_POS.TOP_LEFT];
  var _btn_y = btn_pos_y[BUTTON_POS.TOP_LEFT];
  btn_dungeon_new = button_create(_btn_x, _btn_y, false, "New Dungeon", fnt_button);
  _btn_y += 20;
  btn_dungeon_del = button_create(_btn_x, _btn_y, false, "Del Dungeon", fnt_button);
  _btn_y += 20;
  btn_reset_grid = button_create(_btn_x, _btn_y, false, "Reset View", fnt_button);
  _btn_y += 20;
  chk_show_room_indexes = button_create(_btn_x, _btn_y, true, "Indexes", fnt_button);
  _btn_y += 40;

  chk_dungeon_class[DUNGEON_CLASS.CASTLE] = button_create(_btn_x, _btn_y, true, "    Castle", fnt_button);
  _btn_y += 20;
  chk_dungeon_class[DUNGEON_CLASS.CASTLE_BASEMENT] = button_create(_btn_x, _btn_y, true, "  Basement", fnt_button);
  _btn_y += 20;
  chk_dungeon_class[DUNGEON_CLASS.CASTLE_JAILS] = button_create(_btn_x, _btn_y, true, "     Jails", fnt_button);
  _btn_y += 20;
  chk_dungeon_class[DUNGEON_CLASS.CATACOMBS_SEWERS] = button_create(_btn_x, _btn_y, true, "   Cat/Sew", fnt_button);
  _btn_y += 20;
  chk_dungeon_class[DUNGEON_CLASS.BOSSES_RUINS] = button_create(_btn_x, _btn_y, true, "Boss/Ruins", fnt_button);
  _btn_y += 20;
  chk_dungeon_class[DUNGEON_CLASS.AGHANIM] = button_create(_btn_x, _btn_y, true, "   Aghanim", fnt_button);
  _btn_y += 20;
  chk_dungeon_class[DUNGEON_CLASS.SPECIAL] = button_create(_btn_x, _btn_y, true, "   Special", fnt_button);
  _btn_y += 20;
  chk_dungeon_class[DUNGEON_CLASS.CASTLE].chk_status = true;

  _btn_x = btn_pos_x[BUTTON_POS.DUNGEON_GRID_TOP];
  _btn_y = btn_pos_y[BUTTON_POS.DUNGEON_GRID_TOP];
  btn_dungeon_start = button_create(_btn_x, _btn_y, false, "|<", fnt_button);
  _btn_x += 24;
  btn_dungeon_prev10 = button_create(_btn_x, _btn_y, false, "<<", fnt_button);
  _btn_x += 24;
  btn_dungeon_prev1 = button_create(_btn_x, _btn_y, false, "<", fnt_button);
  _btn_x += 82;
  btn_dungeon_next1 = button_create(_btn_x, _btn_y, false, ">", fnt_button);
  _btn_x += 15;
  btn_dungeon_next10 = button_create(_btn_x, _btn_y, false, ">>", fnt_button);
  _btn_x += 24;
  btn_dungeon_end = button_create(_btn_x, _btn_y, false, ">|", fnt_button);
  _btn_x += 36;

  _btn_x = btn_pos_x[BUTTON_POS.DUNGEON_GRID_BELOW];
  _btn_y = btn_pos_y[BUTTON_POS.DUNGEON_GRID_BELOW];
  for (var _btn_room_size_x = 1; _btn_room_size_x <= 2; _btn_room_size_x++) {
    for (var _btn_room_size_y = 1; _btn_room_size_y <= 2; _btn_room_size_y++) {
      btn_room[_btn_room_size_x][_btn_room_size_y] = button_create(_btn_x, _btn_y, false, string(_btn_room_size_x) + "x" + string(_btn_room_size_y), fnt_button);
      _btn_x += btn_room[_btn_room_size_x][_btn_room_size_y].W + 8;
    }
  }
  btn_room[1][1].active = true;
  btn_room_last_active_x = 1;
  btn_room_last_active_y = 1;

  btn_room_del = button_create(_btn_x, _btn_y, false, "Del Room", fnt_button);
  _btn_x += btn_room_del.W + 8;
}

/// @function dungeon_grid_create_special_object_buttons()
/// @desc Creates the buttons for the special objects.
/// @self Id.Instance
function dungeon_grid_create_special_object_buttons() {
  // Special Objs
  var _btn_x = btn_pos_x[BUTTON_POS.SPECIAL_OBJS];
  var _btn_y = btn_pos_y[BUTTON_POS.SPECIAL_OBJS];
  btn_section_key = button_create(_btn_x, _btn_y, false, spr_buttons_room_section_key);
  btn_w = btn_section_key.W;
  _btn_x += btn_w + 5;
  btn_section_crystal = button_create(_btn_x, _btn_y, false, spr_buttons_room_section_crystal);
  _btn_x += btn_w + 5;
  btn_section_door_switch = button_create(_btn_x, _btn_y, false, spr_buttons_room_section_door_switch);
  _btn_x += btn_w + 5;
  btn_section_enemy_trap = button_create(_btn_x, _btn_y, false, spr_buttons_room_section_enemy_trap);
  _btn_x += btn_w + 5;
  btn_section_warp = button_create(_btn_x, _btn_y, false, spr_buttons_room_section_warp);
  _btn_x += btn_w + 5;
  btn_section_special_room = button_create(_btn_x, _btn_y, false, spr_buttons_room_section_special_room);
  _btn_x += btn_w + 5;
  btn_section_boss = button_create(_btn_x, _btn_y, false, spr_buttons_room_section_boss);
  _btn_x += btn_w + 5;
  btn_section_house = button_create(_btn_x, _btn_y, false, spr_buttons_room_section_house);
  _btn_x += btn_w + 5;
  btn_section_jail = button_create(_btn_x, _btn_y, false, spr_buttons_room_section_jail);
  _btn_x += btn_w + 5;
  btn_section_jail_key = button_create(_btn_x, _btn_y, false, spr_buttons_room_section_jail_key);
  _btn_x += btn_w + 5;
  special_object_buttons_refresh();
}

/// @function dungeon_grid_create_section_buttons()
/// @desc Creates the buttons for the sections and their walls.
/// @self Id.Instance
function dungeon_grid_create_section_buttons() {
  // Sections
  var _btn_x = btn_pos_x[BUTTON_POS.SECTIONS];
  var _btn_y = btn_pos_y[BUTTON_POS.SECTIONS];
  btn_section = array_create(31);
  var _pos_x = _btn_x;
  var _pos_y = _btn_y;
  for (var i = 0; i < 30; i++) {
    _pos_x = _btn_x + ((i mod 8) * 36);
    _pos_y = _btn_y + ((i div 8) * 34);
    var _section_index = i + 1;
    btn_section[_section_index] = button_create(_pos_x, _pos_y, false, spr_buttons_room_sections_off);
    btn_section[_section_index].button_sprite_index = _section_index;
    btn_section[_section_index].Enabled = true;
  }
  btn_section_delete = button_create(_pos_x + 40, _pos_y + 8, false, "Del Sct", fnt_button);

  global.section_active = false;

  // Section Types
  _btn_x = btn_pos_x[BUTTON_POS.SECTION_TYPE];
  _btn_y = btn_pos_y[BUTTON_POS.SECTION_TYPE];
  btn_section_rail = button_create(_btn_x, _btn_y, false, spr_buttons_room_section_rail);
  _btn_x += btn_w + 5;
  btn_section_switch_block = array_create(2);
  btn_section_switch_block[0] = button_create(_btn_x, _btn_y, false, spr_buttons_room_section_switch_block_color0);
  _btn_x += btn_w + 5;
  btn_section_switch_block[1] = button_create(_btn_x, _btn_y, false, spr_buttons_room_section_switch_block_color1);
  _btn_x += btn_w + 5;

  section_buttons_toggle_active(false, false);
}

/// @function dungeon_grid_create_warp_and_shift_buttons()
/// @desc Creates the buttons that set warps and move the dungeon.
/// @self Id.Instance
function dungeon_grid_create_warp_and_shift_buttons() {
  // Warps
  btn_warp_clear = button_create(btn_pos_warp_clear_x, btn_pos_warp_clear_y, false, "Clear Warp", fnt_button);
  btn_warp_set = button_create(btn_pos_warp_clear_x, btn_pos_warp_clear_y + 24, false, "Set Warp", fnt_button);
  warp_set = false;
  warp_room_index = 0;

  // Dungeon Shift
  btn_shift_up = button_create(btn_pos_x[BUTTON_POS.SHIFT] + 16, btn_pos_y[BUTTON_POS.SHIFT], false, "^", fnt_button);
  btn_shift_left = button_create(btn_pos_x[BUTTON_POS.SHIFT], btn_pos_y[BUTTON_POS.SHIFT] + 16, false, "<", fnt_button);
  btn_shift_right = button_create(btn_pos_x[BUTTON_POS.SHIFT] + 32, btn_pos_y[BUTTON_POS.SHIFT] + 16, false, ">", fnt_button);
  btn_shift_down = button_create(btn_pos_x[BUTTON_POS.SHIFT] + 16, btn_pos_y[BUTTON_POS.SHIFT] + 32, false, "v", fnt_button);
}

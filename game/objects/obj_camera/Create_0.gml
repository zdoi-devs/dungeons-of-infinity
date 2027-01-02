/// @description obj_camera Create Event - Follows Link, moves between rooms and shakes the screen

room_transition = DIR_NONE;
room_transition_init = false;

global.current_room_index = -1;
global.transition_room_index = -1;

transition_end_x = 0;
transition_end_y = 0;

open_transition = false; // Set to true if in village with full-screen transition

X = 0;
Y = 0;
w_2 = CAM_W / 2;
h_2 = CAM_H / 2;
X2 = 0;
Y2 = 0;

dungeon_grid_x = -1;
dungeon_grid_y = -1;

move_speed = 8;

shake_amount = 0;

// Shake after Link dashed into a wall
bonk_shake_frames = 0;
bonk_shake_amount = 0;
bonk_shake_horizontal = false;
bonk_shake_x = 0;
bonk_shake_y = 0;

override = false;

reset_enemies = false;

/// @function set_to_room_index(_room_index, [_activate_room], [_enemy_reset], [_x], [_y])
/// @desc Moves the game to another room and deactivates the previous one.
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Bool} [_activate_room] True to activate the new room first
/// @param {Bool} [_enemy_reset] True to reset the enemies of the new room
/// @param {Real} [_x] X position of the camera, or undefined to keep it
/// @param {Real} [_y] Y position of the camera, or undefined to keep it
function set_to_room_index(_room_index, _activate_room = false, _enemy_reset = true, _x = undefined, _y = undefined) {
  if (_activate_room)
    dungeon_room_activate(_room_index);

  // optional: _X & _Y can set the camera at that location
  if (_x != undefined && _y != undefined) {
    X = _x;
    Y = _y;
  }

  if (_enemy_reset)
    enemy_reset(_room_index);

  if (global.level.Index != DUNGEON_LEVEL.START)
    dungeon_room_deactivate(global.current_room_index);

  set_current_room(_room_index);
  rain_update(_room_index);
}

/// @function set_current_room(_room_index)
/// @desc Stores a room as the current one, with its position and size.
/// @param {Real} _room_index Index of the room in global.level.Rooms
function set_current_room(_room_index) {
  global.current_room = DUNGEON_ROOM;
  global.current_room_index = _room_index;

  global.current_room_x = global.current_room.x;
  global.current_room_y = global.current_room.y;
  global.current_room_w = global.current_room.width;
  global.current_room_h = global.current_room.height;
}

/// @function in_view(_x, _y)
/// @desc Checks whether a position is on screen.
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @return {Bool} True if it is
function in_view(_x, _y) {
  return point_in_rectangle(_x, _y, X, Y, X2, Y2);
}

/// @function cam_update_pos()
/// @desc Centers the camera on Link, without leaving the room.
function cam_update_pos() {
  cam_set_pos(obj_link.x - w_2, obj_link.y - h_2 - 22);

  if (DEBUG) {
    if (!global.clip) {
      if (X < global.current_room.x)
        X = global.current_room.x;
      if (Y < global.current_room.y)
        Y = global.current_room.y;
      if (X + CAM_W > global.current_room.x + global.current_room.width)
        X = global.current_room.x + global.current_room.width - CAM_W;
      if (Y + CAM_H > global.current_room.y + global.current_room.height - 16)
        Y = global.current_room.y + global.current_room.height - CAM_H - 16;
    }
  } else {
    if (X < global.current_room.x)
      X = global.current_room.x;
    if (Y < global.current_room.y)
      Y = global.current_room.y;
    if (X + CAM_W > global.current_room.x + global.current_room.width)
      X = global.current_room.x + global.current_room.width - CAM_W;
    if (Y + CAM_H > global.current_room.y + global.current_room.height - 16)
      Y = global.current_room.y + global.current_room.height - CAM_H - 16;
  }

  dungeon_grid_x = round(X / 256);
  dungeon_grid_y = round(Y / 256);
}

/// @function cam_start_level()
/// @desc Shows the start of a new level, so that the camera and the lighting are right in the very first frame.
function cam_start_level() {
  cam_update_pos();
  camera_set_view_pos(view_camera[1], X, Y);
  lighting_start_frame(X, Y);
}

/// @function cam_init_transition_room(_dir, [_open])
/// @desc Starts scrolling the camera to the next room.
/// @param {Real} _dir Direction macro (DIR_UP, DIR_DOWN, DIR_LEFT or DIR_RIGHT)
/// @param {Bool} [_open] True for the opening scene, which scrolls faster
function cam_init_transition_room(_dir, _open = false) {
  if (_open) {
    move_speed = 8;
    obj_camera.open_transition = true;
  } else {
    // Allgin Link to nearest even number to prevent pixels from unlit rooms being seen while transitioning
    obj_link.x = round(obj_link.x / 2) * 2;
    obj_link.y = round(obj_link.y / 2) * 2;
    move_speed = 4;
  }

  cam_update_pos();

  var _dir_x = 0;
  var _dir_y = 0;

  switch (_dir) {
    case DIR_LEFT:
      _dir_x = -1;
      break;
    case DIR_RIGHT:
      _dir_x = 1;
      break;
    case DIR_UP:
      _dir_y = -1;
      break;
    case DIR_DOWN:
      _dir_y = 1;
      break;
  }

  transition_end_x = X + (_dir_x * 256);
  transition_end_y = Y + (_dir_y * 240);

  // From or to a dark room, both fades together take as long as the scrolling
  global.lighting_fade_frames = ceil(max(abs(transition_end_x - X), abs(transition_end_y - Y)) / move_speed / 2);

  dungeon_grid_x += _dir_x;
  dungeon_grid_y += _dir_y;

  obj_link.auto_move_dir_x = _dir_x;
  obj_link.auto_move_dir_y = _dir_y;

  room_transition = _dir;

  global.transition_room_index = global.level.map_room_index[dungeon_grid_y][dungeon_grid_x];
  if (global.transition_room_index == -1) {
    room_transition = DIR_NONE;
    exit;
  }
  global.transition_room = global.level.dungeon_template.Rooms[global.transition_room_index];

  with (obj_link) {
    stop_star();

    // The spin attack can't be charged in one room and released in the next. A dash goes on with the sword held out
    if (state != LINK_STATE.DASH)
      sword_reset_charge();

    link_set_auto_move(_dir_x, _dir_y, auto_move_speed);
  }

  var _next_room_song_index = global.level.Rooms[global.transition_room_index].room_song_index;
  music_change_song(_next_room_song_index);
  rain_update(global.transition_room_index);
}

/// @function cam_set_pos(_x, _y)
/// @desc Moves the camera.
/// @param {Real} _x Left edge of the camera
/// @param {Real} _y Top edge of the camera
function cam_set_pos(_x, _y) {
  X = _x;
  Y = _y;
  X2 = X + CAM_W - 1;
  Y2 = Y + CAM_H - 1;
}

/// @function start_bonk_shake(_horizontal, [_frames], [_amount])
/// @desc Shakes the screen back and forth, like when Link dashes into a wall.
/// @param {Bool} _horizontal True to shake it left and right, false for up and down
/// @param {Real} [_frames] How long it shakes
/// @param {Real} [_amount] Pixels to each side
function start_bonk_shake(_horizontal, _frames = DASH_BONK_SHAKE_FRAMES, _amount = DASH_BONK_SHAKE) {
  bonk_shake_frames = _frames;
  bonk_shake_amount = _amount;
  bonk_shake_horizontal = _horizontal;
}

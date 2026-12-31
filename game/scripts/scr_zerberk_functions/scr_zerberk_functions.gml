/// @function zerberk_level_create(_grid_x_current, _grid_y_current, _level_grid)
/// @desc Carves a path through the walls of a Zerberk level, moving from section to section.
/// @param {Real} _grid_x_current Column of the current section
/// @param {Real} _grid_y_current Row of the current section
/// @param {Array} _level_grid Grid of open walls
function zerberk_level_create(_grid_x_current, _grid_y_current, _level_grid) {
  var _dir_list = ds_list_create();
  ds_list_add(_dir_list, 0, 1, 2, 3);
  ds_list_shuffle(_dir_list);

  for (var _dir_index = 0; _dir_index < 4; _dir_index++) {
    var _dir = _dir_list[| _dir_index];

    var _grid_x_next = _grid_x_current + global.grid_dir_x[_dir];
    var _grid_y_next = _grid_y_current + global.grid_dir_y[_dir];

    if (_grid_x_next >= 0 && _grid_x_next < 3 && _grid_y_next >= 0 && _grid_y_next < 3 && _level_grid[_grid_y_next][_grid_x_next] == 0) {
      _level_grid[_grid_y_current][_grid_x_current] |= power(2, _dir);
      _level_grid[_grid_y_next][_grid_x_next] |= power(2, global.grid_dir_opposite[_dir]);
      zerberk_level_create(_grid_x_next, _grid_y_next, _level_grid);
    }
  }

  ds_list_destroy(_dir_list);
}

/// @function zerberk_level_pick_end_door(_start_door)
/// @desc Picks an exit that is not close to the entrance.
/// @param {Real} _start_door Door position of the entrance
/// @return {Real} Door position from 1 to 12
function zerberk_level_pick_end_door(_start_door) {
  var _min_door = _start_door + 3;
  var _max_door = _min_door + 6;
  return ((irandom_range(_min_door, _max_door) - 1) mod 12) + 1;
}

/// @function zerberk_hero_death()
/// @desc Kills the hero and continues after a moment.
function zerberk_hero_death() {
  with (obj_zerberk_hero) {
    sprite_index = spr_zerberk_hero_dead;
    dead = true;
  }
  global.arcade_active_inst.alarm[2] = 150;
  audio_play_sound(snd_zerberk_hero_dead, 1, false);
}

/// @function zerberk_level_get_opposite_door(_door_position)
/// @desc Returns the door on the opposite side, where the hero enters the next level.
/// @param {Real} _door_position Door position from 1 to 12
/// @return {Real} Door position from 1 to 12
function zerberk_level_get_opposite_door(_door_position) {
  switch (_door_position) {
    case 1:
      return 5;
    case 2:
      return 10;
    case 3:
      return 9;
    case 4:
      return 8;
    case 5:
      return 1;
    case 6:
      return 12;
    case 7:
      return 11;
    case 8:
      return 4;
    case 9:
      return 3;
    case 10:
      return 2;
    case 11:
      return 7;
    case 12:
      return 6;
  }
}

/// @function zerberk_in_level(_x, _y)
/// @desc Checks whether a position is on the arcade screen.
/// @param {Real} _x X position on the arcade screen
/// @param {Real} _y Y position on the arcade screen
/// @return {Bool} True if it is
function zerberk_in_level(_x, _y) {
  return point_in_rectangle(_x, _y, global.arcade_active_inst.cam_x, global.arcade_active_inst.cam_y, global.arcade_active_inst.cam_x + global.arcade_active_inst.cam_w, global.arcade_active_inst.cam_y + global.arcade_active_inst.cam_h);
}

/// @function zerberk_wall_collision_x(_inst)
/// @desc Checks whether an instance touches a horizontal wall.
/// @param {Id.Instance} _inst Instance to check
/// @return {Bool} True if it does
function zerberk_wall_collision_x(_inst) {
  for (var _wall_x = 0; _wall_x < 12; _wall_x++) {
    if (global.arcade_active_inst.wall_status_x[_wall_x] == 0)
      continue;

    var _corner_index_x = _wall_x mod 3;
    var _corner_index_y = _wall_x div 3;

    var _wall_x1 = global.arcade_active_inst.level_corners_x[_corner_index_x];
    var _wall_y1 = global.arcade_active_inst.level_corners_y[_corner_index_y];
    var _wall_x2 = _wall_x1 + global.arcade_active_inst.wall_width[_corner_index_x] - 1;
    var _wall_y2 = _wall_y1 + 3;

    if (collision_rectangle(_wall_x1, _wall_y1, _wall_x2, _wall_y2, _inst, false, false) != noone)
      return true;
  }

  return false;
}

/// @function zerberk_wall_collision_y(_inst)
/// @desc Checks whether an instance touches a vertical wall.
/// @param {Id.Instance} _inst Instance to check
/// @return {Bool} True if it does
function zerberk_wall_collision_y(_inst) {
  for (var _wall_y = 0; _wall_y < 12; _wall_y++) {
    if (global.arcade_active_inst.wall_status_y[_wall_y] == 0)
      continue;

    var _corner_index_x = _wall_y mod 4;
    var _corner_index_y = _wall_y div 4;

    var _wall_x1 = global.arcade_active_inst.level_corners_x[_corner_index_x];
    var _wall_y1 = global.arcade_active_inst.level_corners_y[_corner_index_y];
    var _wall_x2 = _wall_x1 + 3;
    var _wall_y2 = _wall_y1 + global.arcade_active_inst.wall_height[_corner_index_y] - 1;

    if (collision_rectangle(_wall_x1, _wall_y1, _wall_x2, _wall_y2, _inst, false, false) != noone)
      return true;
  }

  return false;
}

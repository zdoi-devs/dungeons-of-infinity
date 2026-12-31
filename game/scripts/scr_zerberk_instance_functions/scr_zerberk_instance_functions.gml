/// @function zerberk_level_reset()
/// @desc Builds a new level with its walls, robots and hero.
/// @self Id.Instance
function zerberk_level_reset() {
  zerberk_level_destroy();

  level_grid = array_create(3);
  for (var _grid_y = 0; _grid_y < 3; _grid_y++) {
    level_grid[_grid_y] = array_create(3);
  }

  var _spawn_arcade = (!spawned_arcade && score_points >= spawn_arcade_score);

  if (state == ARCADE_STATE.ATTRACT_SCREEN || _spawn_arcade) {
    wall_status_x = array_create(12);
    wall_status_y = array_create(12);

    wall_status_x[0] = 1;
    wall_status_x[1]  = 1;
    wall_status_x[2]  = 1;
    wall_status_x[9]  = 1;
    wall_status_x[10] = 1;
    wall_status_x[11] = 1;
    wall_status_y[0] = 1;
    wall_status_y[3] = 1;
    wall_status_y[4] = 1;
    wall_status_y[7] = 1;
    wall_status_y[8] = 1;
    wall_status_y[11] = 1;
  } else {
    zerberk_level_create(irandom(2), irandom(2), level_grid);

    wall_status_x = array_create(12, 1);
    wall_status_y = array_create(12, 1);

    for (var _grid_y = 0; _grid_y < 3; _grid_y++) {
      for (var _grid_x = 0; _grid_x < 3; _grid_x++) {
        var _walls = level_grid[_grid_y][_grid_x];
        var _wall_n = (_walls & 1) != 1;
        var _wall_s = (_walls & 2) != 2;
        var _wall_e = (_walls & 4) != 4;
        var _wall_w = (_walls & 8) != 8;

        var _grid_index = (_grid_y * 3) + _grid_x;

        wall_status_x[_grid_index] = _wall_n ? 1 : 0;
        wall_status_x[_grid_index + 3] = _wall_s ? 1 : 0;
        wall_status_y[_grid_index + _grid_y] = _wall_w ? 1 : 0;
        wall_status_y[_grid_index + _grid_y + 1] = _wall_e ? 1 : 0;
      }
    }

    // Sometimes remove some centre walls for variety, creates more space
    var _prob_keep_wall = 0.8;
    wall_status_x[4] = (wall_status_x[4] == 1 ? (chance_roll(_prob_keep_wall) ? 1 : 0) : 0);
    wall_status_x[7] = (wall_status_x[7] == 1 ? (chance_roll(_prob_keep_wall) ? 1 : 0) : 0);
    wall_status_y[5] = (wall_status_y[5] == 1 ? (chance_roll(_prob_keep_wall) ? 1 : 0) : 0);
    wall_status_y[6] = (wall_status_y[6] == 1 ? (chance_roll(_prob_keep_wall) ? 1 : 0) : 0);
  }

  door_start = next_door_start;
  door_end = zerberk_level_pick_end_door(door_start);

  zerberk_level_set_doors(door_start, door_end);

  next_door_start = zerberk_level_get_opposite_door(door_end);

  start_wall_data = zerberk_level_get_wall_index(door_start);
  end_wall_data = zerberk_level_get_wall_index(door_end);

  hero = instance_create_layer(0, 0, "System", obj_zerberk_hero);
  zerberk_set_hero_start_pos(hero, door_start);

  if (_spawn_arcade) {
    mini_arcade = instance_create_layer(level_corners_x[1] + (wall_width[1] / 2), cam_h / 2, "System", obj_zerberk_mini_arcade);
    end_wall_data[0][end_wall_data[1]] = 0;
    spawned_arcade = true;
  } else if (state != ARCADE_STATE.ATTRACT_SCREEN) {
    Level++;

    var _section_list = ds_list_create_sequence_shuffled(0, 8);
    var _hero_section = zerberk_get_section(hero.x, hero.y);
    var _robots = min(2 + ceil(Level / 4), 8);
    while (_robots > 0) {
      var _section_index = _section_list[| 0];
      ds_list_delete(_section_list, 0);

      if (_section_index == _hero_section)
        continue;

      var _x_index = _section_index mod 3;
      var _y_index = _section_index div 3;

      var _pos_x = level_corners_x[_x_index] + irandom_range(16, wall_width[_x_index] - 16);
      var _pos_y = level_corners_y[_y_index] + irandom_range(24, wall_height[_y_index] - 12);

      var _robot_inst = instance_create_layer(_pos_x, _pos_y, "System", obj_zerberk_robot);
      _robot_inst.alarm[0] = irandom_range(100, 200);
      _robot_inst.alarm[1] = irandom_range(50, 70);

      _robots--;
    }
    ds_list_destroy(_section_list);

    if (array_length(global.zerberk_robot_phrase_indexes) == 0) {
      global.zerberk_robot_phrase_indexes = array_create_sequence_shuffled(0, ZERBERK_ROBOT_PHRASES - 1);
    }
    var _phrase_index = array_pop(global.zerberk_robot_phrase_indexes);
    audio_play_sound(global.zerberk_robot_phrase_array[_phrase_index], 1, false);
  }
}

/// @function zerberk_level_set_doors(_position_start, _position_end)
/// @desc Opens the walls at the entrance and the exit.
/// @self Id.Instance
/// @param {Real} _position_start Door position of the entrance
/// @param {Real} _position_end Door position of the exit
function zerberk_level_set_doors(_position_start, _position_end) {
  positions[0] = _position_start;
  positions[1] = _position_end;

  for (var _position_index = 0; _position_index < 2; _position_index++) {
    wall_data = zerberk_level_get_wall_index(positions[_position_index]);
    wall_data[0][wall_data[1]] = 2;
  }
}

/// @function zerberk_set_hero_start_pos(_hero_inst, _start_pos)
/// @desc Places the hero at the entrance.
/// @self Id.Instance
/// @param {Id.Instance} _hero_inst The hero
/// @param {Real} _start_pos Door position of the entrance
function zerberk_set_hero_start_pos(_hero_inst, _start_pos) {
  var _corner_index_x, _corner_index_y, _wall_x, _wall_y, _wall_w, _wall_h;
  switch (_start_pos) {
    case 11:
    case 12:
    case 1:
      _corner_index_x = start_wall_data[1] mod 3;
      _corner_index_y = start_wall_data[1] div 3;
      _wall_x = level_corners_x[_corner_index_x];
      _wall_y = level_corners_y[_corner_index_y];
      _wall_w = wall_width[_corner_index_x];
      _hero_inst.x = _wall_x + (_wall_w / 2) - 1;
      _hero_inst.y = _wall_y + 26;
      break;

    case 5:
    case 6:
    case 7:
      _corner_index_x = start_wall_data[1] mod 3;
      _corner_index_y = start_wall_data[1] div 3;
      _wall_x = level_corners_x[_corner_index_x];
      _wall_y = level_corners_y[_corner_index_y];
      _wall_w = wall_width[_corner_index_x];
      _hero_inst.x = _wall_x + (_wall_w / 2) - 1;
      _hero_inst.y = _wall_y - 6;
      break;

    case 2:
    case 3:
    case 4:
      _corner_index_x = start_wall_data[1] mod 4;
      _corner_index_y = start_wall_data[1] div 4;
      _wall_x = level_corners_x[_corner_index_x];
      _wall_y = level_corners_y[_corner_index_y];
      _wall_h = wall_height[_corner_index_y];
      _hero_inst.x = _wall_x - 12;
      _hero_inst.y = _wall_y + (_wall_h / 2) + 4;
      _hero_inst.dir = -1;
      break;

    case 8:
    case 9:
    case 10:
      _corner_index_x = start_wall_data[1] mod 4;
      _corner_index_y = start_wall_data[1] div 4;
      _wall_x = level_corners_x[_corner_index_x];
      _wall_y = level_corners_y[_corner_index_y];
      _wall_h = wall_height[_corner_index_y];
      _hero_inst.x = _wall_x + 13;
      _hero_inst.y = _wall_y + (_wall_h / 2) + 4;
      _hero_inst.dir = 1;
      break;
  }
}

/// @function zerberk_level_get_wall_index(_position)
/// @desc Returns the wall a door position belongs to.
/// @self Id.Instance
/// @param {Real} _position Door position from 1 to 12
/// @return {Array} [wall status array, index in it]
function zerberk_level_get_wall_index(_position) {
  // return an aray containing the wall status array and index to use for the given position
  switch (_position) {
    case 1:
      return [wall_status_x, 2];
    case 2:
      return [wall_status_y, 3];
    case 3:
      return [wall_status_y, 7];
    case 4:
      return [wall_status_y, 11];
    case 5:
      return [wall_status_x, 11];
    case 6:
      return [wall_status_x, 10];
    case 7:
      return [wall_status_x, 9];
    case 8:
      return [wall_status_y, 8];
    case 9:
      return [wall_status_y, 4];
    case 10:
      return [wall_status_y, 0];
    case 11:
      return [wall_status_x, 0];
    case 12:
      return [wall_status_x, 1];
  }
}

/// @function zerberk_level_destroy()
/// @desc Removes everything in the current level.
/// @self Id.Instance
function zerberk_level_destroy() {
  with (obj_zerberk_hero)
    instance_destroy(id);
  with (obj_zerberk_robot)
    instance_destroy(id);
  with (obj_zerberk_robot_destroyed)
    instance_destroy(id);
  with (obj_zerberk_laser)
    instance_destroy(id);
  with (obj_zerberk_mini_arcade)
    instance_destroy(id);
  audio_stop_sound(snd_zerberk_hero_dead);
  alarm[2] = -1;
}

/// @function zerberk_get_section(_x, _y)
/// @desc Returns the section of the level a position is in.
/// @self Id.Instance
/// @param {Real} _x X position on the arcade screen
/// @param {Real} _y Y position on the arcade screen
/// @return {Real} Index of the section
function zerberk_get_section(_x, _y) {
  var _section_index = 0;

  for (var _section_y = 0; _section_y < 3; _section_y++) {
    for (var _section_x = 0; _section_x < 3; _section_x++) {
      var _section_x1 = level_corners_x[_section_x];
      var _section_y1 = level_corners_y[_section_y];
      var _section_x2 = _section_x1 + wall_width[_section_x] - 1;
      var _section_y2 = _section_y1 + wall_height[_section_y] - 1;

      if (point_in_rectangle(_x, _y, _section_x1, _section_y1, _section_x2, _section_y2))
        return _section_index;

      _section_index++;
    }
  }

  return -1;
}

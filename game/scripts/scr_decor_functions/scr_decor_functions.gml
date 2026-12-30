// Feather disable GM2064

/// @function decor_wall_tile_len(_wall)
/// @desc Returns the length of a wall in tiles.
/// @param {Struct} _wall Wall segment struct from the room template
/// @return {Real} Width of a horizontal wall, or height of a vertical one
function decor_wall_tile_len(_wall) {
  switch (_wall.gid) {
    case TEMPLATE_OBJ_GID.WALL_SIDE_T:
    case TEMPLATE_OBJ_GID.WALL_SIDE_B:
      return _wall.tile_w;

    case TEMPLATE_OBJ_GID.WALL_SIDE_L:
    case TEMPLATE_OBJ_GID.WALL_SIDE_R:
      return _wall.tile_h;
  }
}

/// @function decor_wall_get_segment_status(_wall, _decor_type, _segment_x, _segments)
/// @desc Checks whether a decoration fits on part of a wall.
/// @param {Struct} _wall Wall segment struct from the room template
/// @param {Enum.DECOR_TYPE} _decor_type Kind of wall decoration
/// @param {Real} _segment_x First tile position along the wall
/// @param {Real} _segments Number of tiles along the wall
/// @return {Bool} True if every tile is free for this kind of decoration
function decor_wall_get_segment_status(_wall, _decor_type, _segment_x, _segments) {
  // Check if _segments elements at _segment_x are all valid
  // If any segment as code Invalid, the return false
  // If no invalid segment, but some Valid_NoColumn, return false if decortype is column, return true if mural/light
  // If no invalid segment, but some Valid_MuralOnly, return false if decortype isn't a mural
  // If all Valid codes, return true

  var _wall_tile_len = decor_wall_tile_len(_wall);

  for (var i = 0; i < _segments; i++) {
    var _segment_index = _segment_x + i;
    // Check if segments added at _segment_x will go over wall array width
    if (_segment_index >= _wall_tile_len || _segment_index < 0)
      return false;

    if (_wall.wall_segments[_segment_index] == WALL_SEGMENT_STATUS.INVALID)
      return false;

    if (_decor_type == DECOR_TYPE.COLUMN && _wall.wall_segments[_segment_index] == WALL_SEGMENT_STATUS.VALID_NO_COLUMN)
      return false;

    if (_decor_type != DECOR_TYPE.MURAL && _decor_type != DECOR_TYPE.LARGE_MURAL && _wall.wall_segments[_segment_index] == WALL_SEGMENT_STATUS.VALID_MURAL_ONLY)
      return false;
  }

  return true;
}

/// @function decor_wall_set_segment_status(_wall, _segment_x, _segments, _code)
/// @desc Marks part of a wall as used, so nothing else is placed there. Stops at the end of the wall.
/// @param {Struct} _wall Wall segment struct from the room template
/// @param {Real} _segment_x First tile position along the wall
/// @param {Real} _segments Number of tiles along the wall
/// @param {Enum.WALL_SEGMENT_STATUS} _code Status to set
function decor_wall_set_segment_status(_wall, _segment_x, _segments, _code) {
  var _wall_tile_len = decor_wall_tile_len(_wall);

  // Check if segments accessed at _segment_x will go over wall array width. If so, set _segments to be max that _wall can hold
  if ((_segment_x + _segments) > _wall_tile_len)
    _segments = _wall_tile_len - _segment_x;

  // Sets the _wall segments to _code starting at _segment_x for _segment elements
  for (var i = 0; i < _segments; i++) {
    _wall.wall_segments[_segment_x + i] = _code;
  }
}

/// @function decor_monuments_allowed_style(_monument_x, _monument_y, [_force_safe])
/// @desc Picks a monument style that fits at a position. Some styles need clear space below them.
/// @param {Real} _monument_x X position of the monument
/// @param {Real} _monument_y Y position of the monument
/// @param {Bool} [_force_safe] True to only allow styles that never block the way
/// @return {Real} The style
function decor_monuments_allowed_style(_monument_x, _monument_y, _force_safe = false) {
  var _style_list = ds_list_create_sequence(0, 3);

  // Make sure certain styles aren't picked if monument is below a certain y coordinate (chairs, certain statues)
  var _bottom_space_check = (collision_rectangle(_monument_x, _monument_y + 32, _monument_x + 31, _monument_y + 71, obj_wall, false, true));
  if (_bottom_space_check || _force_safe) { // Remove any stlye from list that shouldn't be too far below or close to a wall (chairs)
    switch (global.level.Index) {
      case DUNGEON_LEVEL.CASTLE:
        ds_list_find_delete(_style_list, 0);
        ds_list_find_delete(_style_list, 1);
        break;
      case DUNGEON_LEVEL.CATACOMBS:
        ds_list_find_delete(_style_list, 0);
        ds_list_find_delete(_style_list, 1);
        ds_list_find_delete(_style_list, 2);
        break;
      case DUNGEON_LEVEL.LANMOLAS_LAIR:
        ds_list_find_delete(_style_list, 0);
        ds_list_find_delete(_style_list, 1);
        break;
      case DUNGEON_LEVEL.RUINS:
        ds_list_find_delete(_style_list, 0);
        ds_list_find_delete(_style_list, 1);
        ds_list_find_delete(_style_list, 2);
        break;
      case DUNGEON_LEVEL.WATER_TEMPLE:
        ds_list_find_delete(_style_list, 0);
        ds_list_find_delete(_style_list, 1);
        ds_list_find_delete(_style_list, 2);
        break;
      case DUNGEON_LEVEL.MOLDORMS_LAIR:
        ds_list_find_delete(_style_list, 0);
        ds_list_find_delete(_style_list, 1);
        break;
      case DUNGEON_LEVEL.AGHANIM1:
        ds_list_find_delete(_style_list, 0);
        ds_list_find_delete(_style_list, 1);
        ds_list_find_delete(_style_list, 2);
        break;
    }
  }

  if (global.level.Index == DUNGEON_LEVEL.CATACOMBS && !global.level.catacomb_grave) {
    if (ds_list_find_index(_style_list, 2) != -1) {
      ds_list_destroy(_style_list);
      return 2; // Force grave if available and not used in level, as it's only used once and we want it every time
    }
  }

  if (global.level.Index == DUNGEON_LEVEL.AGHANIM1 && !global.gore) {
    ds_list_find_delete(_style_list, 3);
    if (ds_list_size(_style_list) == 0) {
      ds_list_add(_style_list, 1, 2); // Last resort, these are decent anywhere if none are available
    }
  }

  ds_list_shuffle(_style_list);
  var _style = _style_list[| 0];
  ds_list_destroy(_style_list);

  return _style;
}

/// @function cracks_max_amount()
/// @desc Rolls how many wall cracks a room of this level gets.
/// @return {Real} Number of cracks, possibly 0
function cracks_max_amount() {
  var _amount = 0;
  var _p = 0;

  switch (global.level.Index) {
    case DUNGEON_LEVEL.CASTLE_BASEMENT:
      _amount = 1;
      _p = 0.05;
      break;

    case DUNGEON_LEVEL.CASTLE_JAILS:
      _amount = choose(1, 1, 1, 1, 2, 2, 3);
      _p = 0.1;
      break;

    case DUNGEON_LEVEL.SEWERS:
    case DUNGEON_LEVEL.LANMOLAS_LAIR:
    case DUNGEON_LEVEL.WATER_TEMPLE:
    case DUNGEON_LEVEL.AGHANIM1:
      _amount = irandom_range(1, 5);
      _p = 0.15;
      break;

    case DUNGEON_LEVEL.CATACOMBS:
      _amount = irandom_range(1, 12);
      _p = 0.35;
      break;

    case DUNGEON_LEVEL.RUINS:
    case DUNGEON_LEVEL.MOLDORMS_LAIR:
      _amount = irandom_range(1, 20);
      _p = 0.6;
      break;
  }

  return chance_roll(_p) ? _amount : 0;
}

/// @function decor_monument_items(_tmid, _monument_x, _monument_y, _monument_style, _mirrored)
/// @desc Draws the small items that lie on top of a monument.
/// @param {Id.TileMapElement} _tmid Tilemap to work on
/// @param {Real} _monument_x X position of the monument
/// @param {Real} _monument_y Y position of the monument
/// @param {Real} _monument_style Style of the monument
/// @param {Bool} _mirrored True if the monument is mirrored
/// @return {Real} Style of the items drawn
function decor_monument_items(_tmid, _monument_x, _monument_y, _monument_style, _mirrored) {
  var _pos_x = _monument_x;
  var _pos_y = _monument_y + 8;
  var _tile_x = 116 + (_monument_style * 4);
  var _tile_w = 4;
  var _item_style = 0;

  switch (global.level.Index) {
    default:
      exit;

    case DUNGEON_LEVEL.CASTLE:
      if (chance_roll(0.85))
        exit;
      _pos_y = _monument_y;
      break;

    case DUNGEON_LEVEL.CASTLE_BASEMENT:
      if (chance_roll(0.75))
        exit;
      break;

    case DUNGEON_LEVEL.CASTLE_JAILS:

      if (chance_roll(0.6) && _monument_style != 2)
        exit; // Always put something on the metal/grey table

      if (!global.gore) {
        if (chance_roll(0.6))
          exit; // Exit more often if no gore, that way it's not full of hammers
      }

      var _item_list = ds_list_create_sequence(0, 3);

      if (global.level.jail_monument_item_dead_female || !global.gore)
        ds_list_find_delete(_item_list, 1);
      if (global.level.jail_monument_item_dead_male || !global.gore)
        ds_list_find_delete(_item_list, 2);
      if (!global.gore) {
        ds_list_find_delete(_item_list, 3);
      }

      if (_monument_style == 3)
        ds_list_find_delete(_item_list, 0); // Don't put the tools on the platform

      if (ds_list_size(_item_list) == 0)
        exit;

      ds_list_shuffle(_item_list);
      _item_style = _item_list[| 0];
      ds_list_destroy(_item_list);

      switch (_item_style) {
        case 0: // Hammer & pliers
          _tile_x = 116;
          break;
        case 1: // female
          _tile_x = 120;
          global.level.jail_monument_item_dead_female = true;
          break;
        case 2: // male
          _tile_x = 124;
          global.level.jail_monument_item_dead_male = true;
          break;
        case 3: // sword
          _tile_x = 128;
          break;
      }

      break;

    case DUNGEON_LEVEL.CATACOMBS:

      switch (_monument_style) {
        case 0:
          exit;
        case 1: // tomb
          _item_style = irandom(3);
          _pos_x = _monument_x + 8;
          _tile_x = 116 + (_item_style * 2);
          _tile_w = 2;
          break;
        case 2: // grave
          if (global.level.catacomb_grave) {
            _item_style = 0;
          } else {
            _item_style = 1;

            var _heading_index = dialogue_cycle(global.catacomb_grave_headings, global.users[global.user_index].UsedCatacombGraveHeadings);

            sign_create(_monument_x + 16, _monument_y + 32, text_get(global.catacomb_grave_headings[_heading_index]), true); // Grave sign

            global.level.catacomb_grave = true;
          }
          _pos_x = _monument_x + 8;
          _tile_x = 124 + (_item_style * 2);
          _tile_w = 2;
          break;
        case 3: // platform
          if (chance_roll(0.75))
            exit;
          _item_style = irandom(1);
          _pos_x = _monument_x + 8;
          _pos_y = _monument_y;
          _tile_x = 128 + (_item_style * 2);
          _tile_w = 2;
          break;
      }

      break;

    case DUNGEON_LEVEL.MINES:

      switch (_monument_style) {
        case 0: // blacksmith
          if (chance_roll(0.5))
            exit;
          break;
        case 1: // Gem table
          _item_style = irandom(2);
          _tile_x = 120 + (_item_style * 4);
          break;
        case 2: // rock
        case 3: // vase
          exit;
      }
      break;
  }

  draw_tile_block(_tmid, _pos_x, _pos_y, _tile_x, LEVEL_TILES_Y + 4, _tile_w, 2, _mirrored);

  return _item_style;
}

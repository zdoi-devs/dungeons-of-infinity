/// @function dungeon_create_doors(_room_index)
/// @desc Creates the doors of a room from its template, and draws them on the map sprite.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_create_doors(_room_index) {
  if (global.level.Index == DUNGEON_LEVEL.START)
    exit;

  // To draw sprite of all doors for oMapRoom
  var _doors_spr_surface = surface_create(CURRENT_ROOM.width / 8, CURRENT_ROOM.height / 8);
  surface_set_target(_doors_spr_surface);
  draw_clear_alpha(c_black, 0);

  var _tmid_walls, _wall_x, _wall_y, _wall_gid, _scale_x, _scale_y, _position, _dx, _dy, _dw, _dh;
  for (var _door_index = 0; _door_index < CURRENT_ROOM.door_count; _door_index++) {
    var _door = CURRENT_ROOM.Doors[_door_index];

    if (_door.Status == DOOR_STATUS.UNUSED) {
      continue;
    }

    var _tl_corner_x = CURRENT_ROOM.x + _door.x;
    var _tl_corner_y = CURRENT_ROOM.y + _door.y;

    var _floor_level_str = get_floor_level_string(_door.Level);

    var _door_inst = instance_create_layer(_tl_corner_x, _tl_corner_y, "ObjsDoors_" + _floor_level_str, obj_door);
    _door_inst.room_index = _room_index;
    _door_inst.floor_level = _door.Level;
    _door_inst.Location = _door.Location;
    _door_inst.Position = _door.Position;
    _door_inst.Status = _door.Status;

    if (_door_inst.Status == DOOR_STATUS.ENTRANCE)
      _door_inst.entrance = true;
    _door_inst.ConnectedRoomIndex = _door.ConnectedRoomIndex;

    door_init_secret(_door_inst, _room_index);

    if (global.level.Index == DUNGEON_LEVEL.MINES) {
      if (global.main_templates_mine[CURRENT_ROOM.GridY][CURRENT_ROOM.GridX] == 1 || global.main_templates_mine[CURRENT_ROOM.GridY][CURRENT_ROOM.GridX] >= 7) {
        _door_inst.Status = DOOR_STATUS.SECRET_CLOSED;
        _door_inst.secret_type = SECRET_DOOR.BLANK;
      }
    }

    // If we're on a boss level, make the inside doors of the boss Room closed. Otherwise, the outside doors of the boss Room are turned into stairwells, bypassing the boss Room
    if (global.level.is_boss_level && _room_index == global.level.room_index_boss) {
      _door_inst.Status = DOOR_STATUS.CLOSED; // Close all doors if we're in the boss Room
    }

    if (_door_inst.Status == DOOR_STATUS.LOCKED || _door_inst.Status == DOOR_STATUS.EXIT)
      ds_list_add(global.large_map_items, _door_inst); // Certain doors to large map items so we can draw the icon if Link has a compass

    // Clear walls for pathway

    if (_door_inst.floor_level == UPPER) {
      _tmid_walls = global.tmid_walls_upper;
      var _tmid_decor = global.tmid_decor_upper;
    } else {
      _tmid_walls = global.tmid_walls_lower;
      var _tmid_decor = global.tmid_decor_lower;
    }

    door_clear_wall_tiles(_tmid_walls, _tl_corner_x, _tl_corner_y, _door_inst);

    door_set_passage_area(_door_inst);

    // Place an enemy door blocker at every door to prevent enemies from going through them
    switch (_door_inst.Location) {
      case "Top":
        _wall_x = _tl_corner_x + 8;
        _wall_y = _tl_corner_y;
        _wall_gid = _door_inst.floor_level == UPPER ? TEMPLATE_OBJ_GID.WALL_SIDE_T : TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_T;
        _scale_x = 2;
        _scale_y = 3;
        _position = DIR_TOP;
        break;

      case "Left":
        _wall_x = _tl_corner_x;
        _wall_y = _tl_corner_y + 8;
        _wall_gid = _door_inst.floor_level == UPPER ? TEMPLATE_OBJ_GID.WALL_SIDE_L : TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_L;
        _scale_x = 3;
        _scale_y = 2;
        _position = DIR_LEFT;
        break;

      case "Bottom":
        _wall_x = _tl_corner_x + 8;
        _wall_y = _tl_corner_y;
        _wall_gid = _door_inst.floor_level == UPPER ? TEMPLATE_OBJ_GID.WALL_SIDE_B : TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_B;
        _scale_x = 2;
        _scale_y = 3;
        _position = DIR_BOTTOM;
        break;

      case "Right":
        _wall_x = _tl_corner_x;
        _wall_y = _tl_corner_y + 8;
        _wall_gid = _door_inst.floor_level == UPPER ? TEMPLATE_OBJ_GID.WALL_SIDE_R : TEMPLATE_OBJ_GID.WALL_LOWER_SIDE_R;
        _scale_x = 3;
        _scale_y = 2;
        _position = DIR_RIGHT;
        break;
    }
    var _inst = wall_obj_create("Objs_" + _floor_level_str, _wall_x, _wall_y, _scale_x, _scale_y, _door_inst.Location, _wall_gid);
    _inst.floor_level = _door_inst.floor_level;
    _inst.block_link = false;
    _inst.block_link_carry = (_door_inst.Status == DOOR_STATUS.EXIT);
    _inst.block_items = true;
    _inst.is_door_entrance = true;
    _inst.Position = _position;
    _door_inst.wall_inst = _inst;

    // Draw Map Doors onto MapRoomInst spr
    if (_door_inst.secret_type != -1)
      continue; // Don't draw the door on the map if it connects to a secret Room

    if (global.level.Index == DUNGEON_LEVEL.MINES) {
      if (CURRENT_ROOM.GridX == 4 && CURRENT_ROOM.GridY == 4 && _door_inst.Location != "Top" && _door_inst.Location != "Right")
        continue; // Secret doors in the mine caves entrance
      if (CURRENT_ROOM.GridX == 6 && CURRENT_ROOM.GridY == 0 && _door_inst.Location == "Left")
        continue; // Secret door at the entrance to the treasure map
    }

    var _map_door_x = (_tl_corner_x - CURRENT_ROOM.x) / 8;
    var _map_door_y = (_tl_corner_y - CURRENT_ROOM.y) / 8;
    switch (_door_inst.Location) {
      case "Top":
        _dx = _map_door_x;
        _dy = _map_door_y - 5;
        _dw = 4;
        _dh = 8;
        break;
      case "Bottom":
        _dx = _map_door_x;
        _dy = _map_door_y;
        _dw = 4;
        _dh = 8;
        break;
      case "Left":
        _dx = _map_door_x - 5;
        _dy = _map_door_y;
        _dw = 8;
        _dh = 4;
        break;
      case "Right":
        _dx = _map_door_x;
        _dy = _map_door_y;
        _dw = 8;
        _dh = 4;
        break;
    }

    draw_sprite_ext(spr_pixel, 0, _dx, _dy, _dw, _dh, 0, make_color_rgb(110, 110, 110), 1);
  }

  surface_reset_target();

  if (sprite_exists(CURRENT_ROOM.map_spr_doors))
    sprite_delete(CURRENT_ROOM.map_spr_doors);
  CURRENT_ROOM.map_spr_doors = sprite_create_from_surface(_doors_spr_surface, 0, 0, CURRENT_ROOM.map_w, CURRENT_ROOM.map_h, false, false, 0, 0);

  surface_free(_doors_spr_surface);
}

/// @function door_init_secret(_door_inst, _room_index)
/// @desc Covers a secret door so it looks like a wall.
/// @self Id.Instance
/// @param {Id.Instance} _door_inst Door to work on
/// @param {Real} _room_index Index of the room in global.level.Rooms
function door_init_secret(_door_inst, _room_index) {
  if (_door_inst.Status == DOOR_STATUS.SECRET_CLOSED) {
    _door_inst.secret_type = -1;

    // Secret door types for specific cases/levels
    switch (global.level.Index) {
      case DUNGEON_LEVEL.CASTLE:
        _door_inst.secret_type = SECRET_DOOR.CRACK;
        break;

      case DUNGEON_LEVEL.SEWERS:
        if (template_check(_door_inst.ConnectedRoomIndex, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.UNIQUE, "TMNT") ||
          template_check(_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.UNIQUE, "TMNT")) {
          _door_inst.secret_type = SECRET_DOOR.CRACK;
        }
        break;

      case DUNGEON_LEVEL.VILLAGE:
      case DUNGEON_LEVEL.MINES:
        _door_inst.secret_type = SECRET_DOOR.BLANK;
        break;
    }

    if (_door_inst.secret_type == -1) {
      if (template_check(_door_inst.ConnectedRoomIndex, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE_LARGE) ||
        template_check(_room_index, ROOM_TEMPLATE_CLASS.SPECIAL, ROOM_TEMPLATE_CLASS_SPECIAL.TREASURE_LARGE)) {
        _door_inst.secret_type = choose(SECRET_DOOR.BLANK, SECRET_DOOR.ILLUSION);
      } else {
        _door_inst.secret_type = chance_roll(CHANCE_SECRET_DOOR_CRACK) ? SECRET_DOOR.CRACK : choose(SECRET_DOOR.BLANK, SECRET_DOOR.ILLUSION);
      }
    }
  }
}

/// @function door_clear_wall_tiles(_tmid_walls, _tl_corner_x, _tl_corner_y, _door_inst)
/// @desc Clears the wall tiles behind a door.
/// @self Id.Instance
/// @param {Id.TileMapElement} _tmid_walls Wall tilemap of the door's floor
/// @param {Real} _tl_corner_x Left edge of the door
/// @param {Real} _tl_corner_y Top edge of the door
/// @param {Id.Instance} _door_inst Door to work on
function door_clear_wall_tiles(_tmid_walls, _tl_corner_x, _tl_corner_y, _door_inst) {
  switch (_door_inst.Location) {
    case "Top":
      if (global.level.Index == DUNGEON_LEVEL.AGHANIM2) {
        // Clear larger area for the large door frames
        clear_tile_block(_tmid_walls, _tl_corner_x, _tl_corner_y - 16, 4, 5);
      } else {
        clear_tile_block(_tmid_walls, _tl_corner_x + 8, _tl_corner_y + 8, 2, 2);
      }

      var _wall_obj_inst = collision_point(_tl_corner_x + 4, _tl_corner_y + 4, obj_wall, false, true);
      if (_wall_obj_inst != noone)
        wall_obj_cutout_h(_wall_obj_inst, _tl_corner_x + 8, _tl_corner_x + 23);

      break;

    case "Bottom":
      clear_tile_block(_tmid_walls, _tl_corner_x + 8, _tl_corner_y, 2, 2);

      _wall_obj_inst = collision_point(_tl_corner_x + 4, _tl_corner_y + 4, obj_wall, false, true);
      if (_wall_obj_inst != noone)
        wall_obj_cutout_h(_wall_obj_inst, _tl_corner_x + 8, _tl_corner_x + 23);

      break;

    case "Left":
    case "Right":
      clear_tile_block(_tmid_walls, _tl_corner_x + (_door_inst.Location == "Left" ? 8 : 0), _tl_corner_y + 8, 2, 2);
      _wall_obj_inst = collision_point(_tl_corner_x + 4, _tl_corner_y + 4, obj_wall, false, true);
      if (_wall_obj_inst != noone)
        wall_obj_cutout_v(_wall_obj_inst, _tl_corner_y + 8, _tl_corner_y + 23);
      break;
  }
}

/// @function door_update_lights()
/// @desc Turns a door's lights on or off depending on whether it is open.
/// @self Id.Instance
function door_update_lights() {
  var _light_status = (Status != DOOR_STATUS.CLOSED && Status != DOOR_STATUS.LOCKED && Status != DOOR_STATUS.SECRET_CLOSED && Status != DOOR_STATUS.CURTAIN);
  lighting_update_light_visible(room_index, floor_light, _light_status);
  lighting_update_light_visible(room_index, entrance_light, _light_status);
}

/// @function door_draw_top(_inst, _tmid_decor, _tmid_walls, _tmid_floor, _wall_level, _tiles_y, _tmid_beam)
/// @desc Draws the tiles of a door in the top wall.
/// @self Id.Instance
/// @param {Id.Instance} _inst Instance to work on
/// @param {Id.TileMapElement} _tmid_decor Decor tilemap of the door's floor
/// @param {Id.TileMapElement} _tmid_walls Wall tilemap of the door's floor
/// @param {Id.TileMapElement} _tmid_floor Floor tilemap of the door's floor
/// @param {Real} _wall_level 0 for the upper floor, 1 for the lower floor
/// @param {Real} _tiles_y Tile row of the door graphics for this level
/// @param {Id.TileMapElement} _tmid_beam Tilemap the door beam is drawn on
function door_draw_top(_inst, _tmid_decor, _tmid_walls, _tmid_floor, _wall_level, _tiles_y, _tmid_beam) {
  // Draw boss Room entrance
  if (!global.save_level && (global.level.is_boss_level && global.level.Index != DUNGEON_LEVEL.AGHANIM2) && ConnectedRoomIndex == global.level.room_index_boss) {
    draw_tile_block(_tmid_floor, x, y + 32, 52, 2, 2, 2);
    draw_tile_block(_tmid_floor, x + 16, y + 32, 52, 2, 2, 2);
    draw_tile_block(_tmid_floor, x, y + 48, 52, 2, 2, 2);
    draw_tile_block(_tmid_floor, x + 16, y + 48, 52, 2, 2, 2);
    draw_tile_block(_tmid_floor, x - 16, y + 32, 52, 2, 2, 2);
    draw_tile_block(_tmid_floor, x - 16, y + 48, 52, 2, 2, 2);
    draw_tile_block(_tmid_floor, x + 32, y + 32, 52, 2, 2, 2);
    draw_tile_block(_tmid_floor, x + 32, y + 48, 52, 2, 2, 2);

    // Skull emblem
    draw_tile_block(_tmid_decor, x, y + 40, 52, 0, 4, 2);

    // Add door frames
    var _tile_x = (global.level.Index == DUNGEON_LEVEL.CASTLE_JAILS ? 40 : (global.level.Index == DUNGEON_LEVEL.LANMOLAS_LAIR ? 44 : 48));
    draw_tile_block(_tmid_decor, x - 16, y, _tile_x, 0, 2, 4);
    draw_tile_block(_tmid_decor, x + 32, y, _tile_x + 2, 0, 2, 4);
  }

  if (Status != DOOR_STATUS.SECRET_CLOSED && Status != DOOR_STATUS.SECRET_OPEN) {
    // Sides
    draw_tile_block(_tmid_decor, x, y + 8, 70, _tiles_y, 1, 2);
    draw_tile_block(_tmid_decor, x + 24, y + 8, 71, _tiles_y, 1, 2);

    // Door beam
    switch (Status) {
      case DOOR_STATUS.EXIT:
        draw_tile_block(_tmid_beam, x, y, 58, _tiles_y, 4, 1);
        break;
      default:
        if (room_index == global.level.room_index_boss) {
          draw_tile_block(_tmid_decor, x, y, 50 + (floor_level == LOWER ? 4 : 0), _tiles_y, 4, 1); // Because bosses jump higher and the beams are above them. Link doesn't go through these doors anyways
        } else {
          draw_tile_block(_tmid_beam, x, y, 50 + (floor_level == LOWER ? 4 : 0), _tiles_y, 4, 1);
        }
    }
  }

  door_draw_top_status(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam);
}

/// @function door_draw_top_status(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam)
/// @desc Draws the opening of a door in the top wall for its status.
/// @self Id.Instance
/// @param {Id.Instance} _inst Instance to work on
/// @param {Id.TileMapElement} _tmid_decor Decor tilemap of the door's floor
/// @param {Id.TileMapElement} _tmid_walls Wall tilemap of the door's floor
/// @param {Real} _wall_level 0 for the upper floor, 1 for the lower floor
/// @param {Real} _tiles_y Tile row of the door graphics for this level
/// @param {Id.TileMapElement} _tmid_beam Tilemap the door beam is drawn on
function door_draw_top_status(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam) {
  switch (Status) {
    case DOOR_STATUS.OPEN:
    case DOOR_STATUS.CURTAIN:
      if (add_tracks) { // For mine level only
        draw_tile_block(_tmid_decor, x + 8, y + 8, 128, VILLAGE_TILES_Y, 2, 2);
        break;
      } else {
        switch (lighting_frame) {
          case OPEN_DOOR_SPRITE.LIGHT_CURRENT_LIGHT_NEXT:
          case OPEN_DOOR_SPRITE.DARK_CURRENT_LIGHT_NEXT:
            draw_tile_block(_tmid_decor, x + 8, y + 8, 72, 2, 2, 2);
            break;
          case OPEN_DOOR_SPRITE.LIGHT_CURRENT_DARK_NEXT:
            draw_tile_block(_tmid_decor, x + 8, y + 8, 70, 0, 2, 2);
            break;
          case OPEN_DOOR_SPRITE.DARK_CURRENT_DARK_NEXT:
            draw_tile_block(_tmid_decor, x + 8, y + 8, 74, _tiles_y, 2, 2);
            break;
        }
      }
      break;

    case DOOR_STATUS.CLOSED:
      draw_tile_block(_tmid_decor, x, y + 8, 70, _tiles_y + 4, 4, 2);
      break;

    case DOOR_STATUS.CLOSED_HALF:
      draw_tile_block(_tmid_decor, x, y + 8, 74, _tiles_y + 4, 4, 2);
      break;

    case DOOR_STATUS.LOCKED:
      draw_tile_block(_tmid_decor, x, y + 8, 86, _tiles_y, 4, 2);
      break;

    case DOOR_STATUS.LOCKED_HALF:
      draw_tile_block(_tmid_decor, x, y + 8, 86, _tiles_y + 2, 4, 2);
      break;

    case DOOR_STATUS.SECRET_CLOSED:
      switch (_inst.secret_type) {
        case SECRET_DOOR.CRACK:
          // Draw back wall
          draw_tile_block(_tmid_walls, x + 8, y, 6 + (_wall_level * 17), _tiles_y, 2, 3);

          // Crack
          draw_tile_block(_tmid_decor, x + 8, y + 8, 94, _tiles_y + 4, 2, 2);
          break;

        case SECRET_DOOR.BLANK:
          // Draw back wall
          draw_tile_block(_tmid_walls, x + 8, y, 6 + (_wall_level * 17), _tiles_y, 2, 3);
          break;
      }
      break;

    case DOOR_STATUS.SECRET_OPEN:
      switch (_inst.secret_type) {
        case SECRET_DOOR.BLANK:
        case SECRET_DOOR.CRACK:
          clear_tile_block(_tmid_walls, x + 8, y + 8, 2, 2);
          clear_tile_block(_tmid_decor, x + 8, y + 8, 2, 2);

          switch (_inst.floor_level) {
            case UPPER:
              // Sides
              draw_tile_block(_tmid_decor, x, y + 8, 98, _tiles_y, 1, 2);
              draw_tile_block(_tmid_decor, x + 24, y + 8, 99, _tiles_y, 1, 2);

              // Top
              draw_tile_block(_tmid_beam, x, y, 62, _tiles_y + 4, 4, 1);

              break;

            case LOWER:
              // Sides
              draw_tile_block(_tmid_decor, x, y + 8, 102, _tiles_y, 1, 2);
              draw_tile_block(_tmid_decor, x + 24, y + 8, 103, _tiles_y, 1, 2);

              // Top
              draw_tile_block(_tmid_beam, x, y, 66, _tiles_y + 4, 4, 1);

              break;
          }

          switch (lighting_frame) {
            case OPEN_DOOR_SPRITE.LIGHT_CURRENT_LIGHT_NEXT:
            case OPEN_DOOR_SPRITE.DARK_CURRENT_LIGHT_NEXT:
              draw_tile_block(_tmid_decor, x + 8, y + 8, 72, 2, 2, 2);
              break;
            case OPEN_DOOR_SPRITE.LIGHT_CURRENT_DARK_NEXT:
              draw_tile_block(_tmid_decor, x + 8, y + 8, 70, 0, 2, 2);
              break;
            case OPEN_DOOR_SPRITE.DARK_CURRENT_DARK_NEXT:
              draw_tile_block(_tmid_decor, x + 8, y + 8, 106, _tiles_y, 2, 2);
              break;
          }
          break;

        case SECRET_DOOR.ILLUSION:
          // Draw back wall
          for (var i = 0; i < 4; i++) {
            var _x = x + (i * 8);
            var _floor_tile_x = 6 + (_x mod 16 == 0 ? 1 : 0) + (_wall_level * 17);
            draw_tile_block(_tmid_beam, _x, y, _floor_tile_x, _tiles_y, 1, 1);
            draw_tile_block(_tmid_walls, _x, y + 8, _floor_tile_x, _tiles_y + 1, 1, 2);
          }
          break;
      }
      break;

    case DOOR_STATUS.EXIT:
      draw_tile_block(_tmid_decor, x + 8, y + 8, 60, _tiles_y + 2, 2, 2);
      break;
  }
}

/// @function door_draw_bottom(_inst, _tmid_decor, _tmid_walls, _tmid_floor, _wall_level, _tiles_y, _tmid_beam)
/// @desc Draws the tiles of a door in the bottom wall.
/// @self Id.Instance
/// @param {Id.Instance} _inst Instance to work on
/// @param {Id.TileMapElement} _tmid_decor Decor tilemap of the door's floor
/// @param {Id.TileMapElement} _tmid_walls Wall tilemap of the door's floor
/// @param {Id.TileMapElement} _tmid_floor Floor tilemap of the door's floor
/// @param {Real} _wall_level 0 for the upper floor, 1 for the lower floor
/// @param {Real} _tiles_y Tile row of the door graphics for this level
/// @param {Id.TileMapElement} _tmid_beam Tilemap the door beam is drawn on
function door_draw_bottom(_inst, _tmid_decor, _tmid_walls, _tmid_floor, _wall_level, _tiles_y, _tmid_beam) {
  if (Status == DOOR_STATUS.ENTRANCE && global.level.Index == DUNGEON_LEVEL.CASTLE) {
    // Draw entrance

    // floor
    draw_tile_block(_tmid_floor, x + 8, y, 63, 1, 2, 2);

    // Sides
    draw_tile_block(_tmid_decor, x, y, 62, 1, 1, 2);
    draw_tile_block(_tmid_decor, x + 24, y, 65, 1, 1, 2);

    // top
    draw_tile_block(_tmid_beam, x + 8, y + 16, 9, 8, 2, 1);

    obj_link.castle_entrance_wall_inst = wall_obj_create("Objs_Upper", x, y + 24, 4, 2);
    obj_link.castle_entrance_wall_inst.is_door_entrance = true;
  } else {
    if (Status != DOOR_STATUS.SECRET_CLOSED && Status != DOOR_STATUS.SECRET_OPEN) {
      // Door beam
      switch (Status) {
        case DOOR_STATUS.EXIT:
          draw_tile_block(_tmid_beam, x, y + 16, 58, _tiles_y, 4, 1);
          break;
        default:
          draw_tile_block(_tmid_beam, x, y + 16, 50 + (floor_level == LOWER ? 4 : 0), _tiles_y + 1, 4, 1);
      }

      // Sides
      draw_tile_block(_tmid_decor, x, y, 72, _tiles_y + 2, 1, 2);
      draw_tile_block(_tmid_decor, x + 24, y, 73, _tiles_y + 2, 1, 2);
    }

    door_draw_bottom_status(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam);
  }
}

/// @function door_draw_bottom_status(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam)
/// @desc Draws the opening of a door in the bottom wall for its status.
/// @self Id.Instance
/// @param {Id.Instance} _inst Instance to work on
/// @param {Id.TileMapElement} _tmid_decor Decor tilemap of the door's floor
/// @param {Id.TileMapElement} _tmid_walls Wall tilemap of the door's floor
/// @param {Real} _wall_level 0 for the upper floor, 1 for the lower floor
/// @param {Real} _tiles_y Tile row of the door graphics for this level
/// @param {Id.TileMapElement} _tmid_beam Tilemap the door beam is drawn on
function door_draw_bottom_status(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam) {
  switch (Status) {
    case DOOR_STATUS.OPEN:
    case DOOR_STATUS.CURTAIN:
      if (add_tracks) { // For mine level only
        draw_tile_block(_tmid_decor, x + 8, y, 130, VILLAGE_TILES_Y + 2, 2, 2);
        break;
      } else {
        switch (lighting_frame) {
          case OPEN_DOOR_SPRITE.LIGHT_CURRENT_LIGHT_NEXT:
          case OPEN_DOOR_SPRITE.DARK_CURRENT_LIGHT_NEXT:
            draw_tile_block(_tmid_decor, x + 8, y, 70, 0, 2, 2);
            break;
          case OPEN_DOOR_SPRITE.LIGHT_CURRENT_DARK_NEXT:
            draw_tile_block(_tmid_decor, x + 8, y, 72, 2, 2, 2);
            break;
          case OPEN_DOOR_SPRITE.DARK_CURRENT_DARK_NEXT:
            draw_tile_block(_tmid_decor, x + 8, y, 76, _tiles_y + 2, 2, 2);
            break;
        }
      }
      break;

    case DOOR_STATUS.CLOSED:
      draw_tile_block(_tmid_decor, x, y, 78, _tiles_y + 4, 4, 2);
      break;

    case DOOR_STATUS.CLOSED_HALF:
      draw_tile_block(_tmid_decor, x, y, 82, _tiles_y + 4, 4, 2);
      break;

    case DOOR_STATUS.LOCKED:
      draw_tile_block(_tmid_decor, x, y, 86, _tiles_y + 4, 4, 2);
      break;

    case DOOR_STATUS.LOCKED_HALF:
      draw_tile_block(_tmid_decor, x, y, 90, _tiles_y + 4, 4, 2);
      break;

    case DOOR_STATUS.SECRET_CLOSED:
      switch (_inst.secret_type) {
        case SECRET_DOOR.CRACK:
          // Draw back wall
          draw_tile_block(_tmid_walls, x + 8, y, 9 + (_wall_level * 17), _tiles_y + 2, 2, 3);

          // Crack
          draw_tile_block(_tmid_decor, x + 8, y, 96, _tiles_y + 4, 2, 2);

          break;

        case SECRET_DOOR.BLANK:
          // Draw back wall
          draw_tile_block(_tmid_walls, x + 8, y, 9 + (_wall_level * 17), _tiles_y + 2, 2, 3);
          break;
      }
      break;

    case DOOR_STATUS.SECRET_OPEN:
      switch (_inst.secret_type) {
        case SECRET_DOOR.BLANK:
        case SECRET_DOOR.CRACK:
          clear_tile_block(_tmid_walls, x + 8, y, 2, 2);
          clear_tile_block(_tmid_decor, x + 8, y, 2, 2);

          switch (_inst.floor_level) {
            case UPPER:
              // Sides
              draw_tile_block(_tmid_decor, x, y, 100, _tiles_y + 2, 1, 2);
              draw_tile_block(_tmid_decor, x + 24, y, 101, _tiles_y + 2, 1, 2);

              // Top
              draw_tile_block(_tmid_beam, x, y + 16, 62, _tiles_y + 5, 4, 1);

              break;

            case LOWER:
              // Sides
              draw_tile_block(_tmid_decor, x, y, 104, _tiles_y + 2, 1, 2);
              draw_tile_block(_tmid_decor, x + 24, y, 105, _tiles_y + 2, 1, 2);

              // Top
              draw_tile_block(_tmid_beam, x, y + 16, 66, _tiles_y + 5, 4, 1);

              break;
          }

          switch (lighting_frame) {
            case OPEN_DOOR_SPRITE.LIGHT_CURRENT_LIGHT_NEXT:
            case OPEN_DOOR_SPRITE.DARK_CURRENT_LIGHT_NEXT:
              draw_tile_block(_tmid_decor, x + 8, y, 70, 0, 2, 2);
              break;
            case OPEN_DOOR_SPRITE.LIGHT_CURRENT_DARK_NEXT:
              draw_tile_block(_tmid_decor, x + 8, y, 72, 2, 2, 2);
              break;
            case OPEN_DOOR_SPRITE.DARK_CURRENT_DARK_NEXT:
              draw_tile_block(_tmid_decor, x + 8, y, 108, _tiles_y + 2, 2, 2);
              break;
          }
          break;

        case SECRET_DOOR.ILLUSION:
          // Draw back wall
          for (var i = 0; i < 4; i++) {
            var _x = x + (i * 8);
            var _floor_tile_x = 9 + (_x mod 16 == 0 ? 1 : 0) + (_wall_level * 17);
            draw_tile_block(_tmid_walls, _x, y, _floor_tile_x, _tiles_y + 2, 1, 2);
            draw_tile_block(_tmid_beam, _x, y + 16, _floor_tile_x, _tiles_y + 4, 1, 1);
          }

          break;
      }
      break;

    case DOOR_STATUS.EXIT:
      draw_tile_block(_tmid_decor, x + 8, y, 58, _tiles_y + 4, 2, 2);
      break;
  }
}

/// @function door_draw_left(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam)
/// @desc Draws the tiles of a door in the left wall.
/// @self Id.Instance
/// @param {Id.Instance} _inst Instance to work on
/// @param {Id.TileMapElement} _tmid_decor Decor tilemap of the door's floor
/// @param {Id.TileMapElement} _tmid_walls Wall tilemap of the door's floor
/// @param {Real} _wall_level 0 for the upper floor, 1 for the lower floor
/// @param {Real} _tiles_y Tile row of the door graphics for this level
/// @param {Id.TileMapElement} _tmid_beam Tilemap the door beam is drawn on
function door_draw_left(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam) {
  if (Status != DOOR_STATUS.SECRET_CLOSED && Status != DOOR_STATUS.SECRET_OPEN) {
    // Door beam
    draw_tile_block(_tmid_beam, x, y, 62 + (floor_level == LOWER ? 2 : 0), _tiles_y, 1, 4);

    // Sides
    draw_tile_block(_tmid_decor, x + 8, y, 70, _tiles_y + 2, 2, 1);
    draw_tile_block(_tmid_decor, x + 8, y + 24, 70, _tiles_y + 3, 2, 1);
  }

  door_draw_left_status(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam);

  // Draw back ceilings above to cover any items Link is carrying while walking through
  for (var i = 0; i < 2; i++) {
    var _tile_y = y - 16 + (i * 8);
    draw_tile_block(_tmid_beam, x, _tile_y, 6 + (_wall_level * 17), _tiles_y + 3 + (_tile_y mod 16 == 0 ? 1 : 0), 1, 1);
  }
}

/// @function door_draw_left_status(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam)
/// @desc Draws the opening of a door in the left wall for its status.
/// @self Id.Instance
/// @param {Id.Instance} _inst Instance to work on
/// @param {Id.TileMapElement} _tmid_decor Decor tilemap of the door's floor
/// @param {Id.TileMapElement} _tmid_walls Wall tilemap of the door's floor
/// @param {Real} _wall_level 0 for the upper floor, 1 for the lower floor
/// @param {Real} _tiles_y Tile row of the door graphics for this level
/// @param {Id.TileMapElement} _tmid_beam Tilemap the door beam is drawn on
function door_draw_left_status(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam) {
  switch (Status) {
    case DOOR_STATUS.OPEN:
    case DOOR_STATUS.CURTAIN:
      if (add_tracks) { // For mine level only
        draw_tile_block(_tmid_decor, x + 8, y + 8, 128, VILLAGE_TILES_Y + 2, 2, 2);
        break;
      } else {
        switch (lighting_frame) {
          case OPEN_DOOR_SPRITE.LIGHT_CURRENT_LIGHT_NEXT:
          case OPEN_DOOR_SPRITE.DARK_CURRENT_LIGHT_NEXT:
            draw_tile_block(_tmid_decor, x + 8, y + 8, 72, 0, 2, 2);
            break;
          case OPEN_DOOR_SPRITE.LIGHT_CURRENT_DARK_NEXT:
            draw_tile_block(_tmid_decor, x + 8, y + 8, 70, 2, 2, 2);
            break;
          case OPEN_DOOR_SPRITE.DARK_CURRENT_DARK_NEXT:
            draw_tile_block(_tmid_decor, x + 8, y + 8, 74, _tiles_y + 2, 2, 2);
            break;
        }
      }
      break;

    case DOOR_STATUS.CLOSED:
      draw_tile_block(_tmid_decor, x + 8, y, 78, _tiles_y, 2, 4);
      break;

    case DOOR_STATUS.CLOSED_HALF:
      draw_tile_block(_tmid_decor, x + 8, y, 80, _tiles_y, 2, 4);
      break;

    case DOOR_STATUS.LOCKED:
      draw_tile_block(_tmid_decor, x + 8, y, 90, _tiles_y, 2, 4);
      break;

    case DOOR_STATUS.LOCKED_HALF:
      draw_tile_block(_tmid_decor, x + 8, y, 92, _tiles_y, 2, 4);
      break;

    case DOOR_STATUS.SECRET_CLOSED:
      switch (_inst.secret_type) {
        case SECRET_DOOR.CRACK:
          // Draw back wall
          draw_tile_block(_tmid_walls, x, y + 8, 6 + (_wall_level * 17), _tiles_y + 3, 3, 2);

          // Crack
          draw_tile_block(_tmid_decor, x + 8, y + 8, 98, _tiles_y + 4, 2, 2);
          break;

        case SECRET_DOOR.BLANK:
          // Draw back wall
          draw_tile_block(_tmid_walls, x, y + 8, 6 + (_wall_level * 17), _tiles_y + 3, 3, 2);

          break;
      }
      break;

    case DOOR_STATUS.SECRET_OPEN:
      switch (_inst.secret_type) {
        case SECRET_DOOR.BLANK:
        case SECRET_DOOR.CRACK:
          clear_tile_block(_tmid_walls, x + 8, y + 8, 2, 2);
          clear_tile_block(_tmid_decor, x + 8, y + 8, 2, 2);

          switch (_inst.floor_level) {
            case UPPER:
              // Sides
              draw_tile_block(_tmid_decor, x + 8, y, 98, _tiles_y + 2, 2, 1);
              draw_tile_block(_tmid_decor, x + 8, y + 24, 98, _tiles_y + 3, 2, 1);

              // Top
              draw_tile_block(_tmid_beam, x, y, 66, _tiles_y, 1, 4);

              break;

            case LOWER:
              // Sides
              draw_tile_block(_tmid_decor, x + 8, y, 102, _tiles_y + 2, 2, 1);
              draw_tile_block(_tmid_decor, x + 8, y + 24, 102, _tiles_y + 3, 2, 1);

              // Top
              draw_tile_block(_tmid_beam, x, y, 68, _tiles_y, 1, 4);

              break;
          }

          switch (lighting_frame) {
            case OPEN_DOOR_SPRITE.LIGHT_CURRENT_LIGHT_NEXT:
            case OPEN_DOOR_SPRITE.DARK_CURRENT_LIGHT_NEXT:
              draw_tile_block(_tmid_decor, x + 8, y + 8, 72, 0, 2, 2);
              break;
            case OPEN_DOOR_SPRITE.LIGHT_CURRENT_DARK_NEXT:
              draw_tile_block(_tmid_decor, x + 8, y + 8, 70, 2, 2, 2);
              break;
            case OPEN_DOOR_SPRITE.DARK_CURRENT_DARK_NEXT:
              draw_tile_block(_tmid_decor, x + 8, y + 8, 106, _tiles_y + 2, 2, 2);
              break;
          }
          break;

        case SECRET_DOOR.ILLUSION:
          // Draw back wall
          for (var i = 0; i < 4; i++) {
            var _y = y + (i * 8);
            var _tile_y = _tiles_y + 3 + (_y mod 16 == 0 ? 1 : 0);
            draw_tile_block(_tmid_beam, x, _y, 6 + (_wall_level * 17), _tile_y, 1, 1);
          }
          for (var i = 0; i < 2; i++) {
            var _y = y + 8 + (i * 8);
            var _tile_y = _tiles_y + 3 + (_y mod 16 == 0 ? 1 : 0);
            draw_tile_block(_tmid_walls, x + 8, _y, 7 + (_wall_level * 17), _tile_y, 2, 1);
          }

          break;
      }
      break;
  }
}

/// @function door_draw_right(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam)
/// @desc Draws the tiles of a door in the right wall.
/// @self Id.Instance
/// @param {Id.Instance} _inst Instance to work on
/// @param {Id.TileMapElement} _tmid_decor Decor tilemap of the door's floor
/// @param {Id.TileMapElement} _tmid_walls Wall tilemap of the door's floor
/// @param {Real} _wall_level 0 for the upper floor, 1 for the lower floor
/// @param {Real} _tiles_y Tile row of the door graphics for this level
/// @param {Id.TileMapElement} _tmid_beam Tilemap the door beam is drawn on
function door_draw_right(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam) {
  if (Status != DOOR_STATUS.SECRET_CLOSED && Status != DOOR_STATUS.SECRET_OPEN) {
    // Door beam
    draw_tile_block(_tmid_beam, x + 16, y, 63 + (floor_level == LOWER ? 2 : 0), _tiles_y, 1, 4);

    // Sides
    draw_tile_block(_tmid_decor, x, y, 72, _tiles_y, 2, 1);
    draw_tile_block(_tmid_decor, x, y + 24, 72, _tiles_y + 1, 2, 1);
  }

  door_draw_right_status(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam);

  // Draw back ceilings above to cover any items Link is carrying while walking through
  for (var i = 0; i < 2; i++) {
    var _tile_y = y - 16 + (i * 8);
    draw_tile_block(_tmid_beam, x + 16, _tile_y, 10 + (_wall_level * 17), _tiles_y + (_tile_y mod 16 == 0 ? 1 : 0), 1, 1);
  }
}

/// @function door_draw_right_status(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam)
/// @desc Draws the opening of a door in the right wall for its status.
/// @self Id.Instance
/// @param {Id.Instance} _inst Instance to work on
/// @param {Id.TileMapElement} _tmid_decor Decor tilemap of the door's floor
/// @param {Id.TileMapElement} _tmid_walls Wall tilemap of the door's floor
/// @param {Real} _wall_level 0 for the upper floor, 1 for the lower floor
/// @param {Real} _tiles_y Tile row of the door graphics for this level
/// @param {Id.TileMapElement} _tmid_beam Tilemap the door beam is drawn on
function door_draw_right_status(_inst, _tmid_decor, _tmid_walls, _wall_level, _tiles_y, _tmid_beam) {
  switch (Status) {
    case DOOR_STATUS.OPEN:
    case DOOR_STATUS.CURTAIN:
      if (add_tracks) { // For mine level only
        draw_tile_block(_tmid_decor, x, y + 8, 130, VILLAGE_TILES_Y, 2, 2);
        break;
      } else {
        switch (lighting_frame) {
          case OPEN_DOOR_SPRITE.LIGHT_CURRENT_LIGHT_NEXT:
          case OPEN_DOOR_SPRITE.DARK_CURRENT_LIGHT_NEXT:
            draw_tile_block(_tmid_decor, x, y + 8, 70, 2, 2, 2);
            break;
          case OPEN_DOOR_SPRITE.LIGHT_CURRENT_DARK_NEXT:
            draw_tile_block(_tmid_decor, x, y + 8, 72, 0, 2, 2);
            break;
          case OPEN_DOOR_SPRITE.DARK_CURRENT_DARK_NEXT:
            draw_tile_block(_tmid_decor, x, y + 8, 76, _tiles_y, 2, 2);
            break;
        }
      }
      break;

    case DOOR_STATUS.CLOSED:
      draw_tile_block(_tmid_decor, x, y, 82, _tiles_y, 2, 4);
      break;

    case DOOR_STATUS.CLOSED_HALF:
      draw_tile_block(_tmid_decor, x, y, 84, _tiles_y, 2, 4);
      break;

    case DOOR_STATUS.LOCKED:
      draw_tile_block(_tmid_decor, x, y, 94, _tiles_y, 2, 4);
      break;

    case DOOR_STATUS.LOCKED_HALF:
      draw_tile_block(_tmid_decor, x, y, 96, _tiles_y, 2, 4);
      break;

    case DOOR_STATUS.SECRET_CLOSED:
      switch (_inst.secret_type) {
        case SECRET_DOOR.CRACK:
          // Draw back wall
          draw_tile_block(_tmid_walls, x, y + 8, 8 + (_wall_level * 17), _tiles_y, 3, 2);

          // Crack
          draw_tile_block(_tmid_decor, x, y + 8, 100, _tiles_y + 4, 2, 2);
          break;

        case SECRET_DOOR.BLANK:
          // Draw back wall
          draw_tile_block(_tmid_walls, x, y + 8, 8 + (_wall_level * 17), _tiles_y, 3, 2);
          break;
      }
      break;

    case DOOR_STATUS.SECRET_OPEN:
      switch (_inst.secret_type) {
        case SECRET_DOOR.BLANK:
        case SECRET_DOOR.CRACK:
          clear_tile_block(_tmid_walls, x, y + 8, 2, 2);
          clear_tile_block(_tmid_decor, x, y + 8, 2, 2);

          switch (_inst.floor_level) {
            case UPPER:
              // Sides
              draw_tile_block(_tmid_decor, x, y, 100, _tiles_y, 2, 1);
              draw_tile_block(_tmid_decor, x, y + 24, 100, _tiles_y + 1, 2, 1);

              // Top
              draw_tile_block(_tmid_beam, x + 16, y, 67, _tiles_y, 1, 4);

              break;

            case LOWER:
              // Sides
              draw_tile_block(_tmid_decor, x, y, 104, _tiles_y, 2, 1);
              draw_tile_block(_tmid_decor, x, y + 24, 104, _tiles_y + 1, 2, 1);

              // Top
              draw_tile_block(_tmid_beam, x + 16, y, 69, _tiles_y, 1, 4);

              break;
          }

          switch (lighting_frame) {
            case OPEN_DOOR_SPRITE.LIGHT_CURRENT_LIGHT_NEXT:
            case OPEN_DOOR_SPRITE.DARK_CURRENT_LIGHT_NEXT:
              draw_tile_block(_tmid_decor, x, y + 8, 70, 2, 2, 2);
              break;
            case OPEN_DOOR_SPRITE.LIGHT_CURRENT_DARK_NEXT:
              draw_tile_block(_tmid_decor, x, y + 8, 72, 0, 2, 2);
              break;
            case OPEN_DOOR_SPRITE.DARK_CURRENT_DARK_NEXT:
              draw_tile_block(_tmid_decor, x, y + 8, 108, _tiles_y, 2, 2);
              break;
          }
          break;

        case SECRET_DOOR.ILLUSION:
          // Draw back wall
          for (var i = 0; i < 2; i++) {
            var _y = y + 8 + (i * 8);
            var _tile_y = _tiles_y + (_y mod 16 == 0 ? 1 : 0);
            draw_tile_block(_tmid_walls, x, _y, 8 + (_wall_level * 17), _tile_y, 2, 1);
          }
          for (var i = 0; i < 4; i++) {
            var _y = y + (i * 8);
            var _tile_y = _tiles_y + (_y mod 16 == 0 ? 1 : 0);
            draw_tile_block(_tmid_beam, x + 16, _y, 10 + (_wall_level * 17), _tile_y, 1, 1);
          }

          break;
      }
      break;
  }
}

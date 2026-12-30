// Feather disable GM2064

/// @function dungeon_draw_floor_objs(_room_index)
/// @desc Draws the floor objects of a room from its template: stairs, rugs, grates and similar tiles.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_draw_floor_objs(_room_index) {
  if (!variable_struct_exists(CURRENT_ROOM.Template, "FloorObjs"))
    exit;

  var _floor_obj_array = CURRENT_ROOM.Template.FloorObjs;

  var _tile_y, _x, _y;
  for (var _floor_obj_index = 0; _floor_obj_index < array_length(_floor_obj_array); _floor_obj_index++) {
    var _obj = _floor_obj_array[_floor_obj_index];
    var _obj_x = CURRENT_ROOM.x + _obj.x;
    var _obj_y = CURRENT_ROOM.y + _obj.y;
    var _obj_w = _obj.width;
    var _obj_h = _obj.height;
    var _obj_tile_w = _obj_w / 8;
    var _obj_tile_h = _obj_h / 8;
    var _obj_rot = _obj.rotation;
    var _obj_x2 = _obj_x + _obj_w - 8; // Coordinates of the opposite edge tiles
    var _obj_y2 = _obj_y + _obj_h - 8;
    var _obj_gid = _obj.gid;
    var _obj_name = _obj[$ "name"];
    var _obj_type = _obj[$ "type"];
    var _upper_floor_check = tilemap_get_at_pixel(global.tmid_floor_upper, _obj_x, _obj_y);
    var _floor_level_str = (_upper_floor_check ? "Upper" : "Lower");
    var _floor_tmid = get_floor_level_tmid("Tiles_Floor", _obj_x, _obj_y);
    var _decor_tmid = get_floor_level_tmid("Tiles_Decor", _obj_x, _obj_y);
    var _water_tmid = get_floor_level_tmid("Tiles_Water", _obj_x, _obj_y);
    var _walls_tmid = get_floor_level_tmid("Tiles_Walls", _obj_x, _obj_y);
    var _properties_array = _obj.properties;

    switch (_obj_gid) {
      case TEMPLATE_OBJ_GID.MOVING_FLOOR_UP:
      case TEMPLATE_OBJ_GID.MOVING_FLOOR_DOWN:
      case TEMPLATE_OBJ_GID.MOVING_FLOOR_LEFT:
      case TEMPLATE_OBJ_GID.MOVING_FLOOR_RIGHT:

        floor_obj_create_moving_floor(_obj_x, _obj_y, _obj_w, _obj_h, _obj_gid, _floor_level_str, _room_index);

        break;

      case TEMPLATE_OBJ_GID.CARPET_V:

        floor_obj_draw_carpet_v(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _floor_tmid);
        break;

      case TEMPLATE_OBJ_GID.RUG:

        floor_obj_draw_rug(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _obj_x2, _obj_y2, _floor_tmid);
        break;

      case TEMPLATE_OBJ_GID.PATH1:
        for (_y = 0; _y < _obj_tile_h; _y++) {
          for (_x = 0; _x < _obj_tile_w; _x++) {
            var _place_x = _obj_x + (_x * 8);
            var _place_y = _obj_y + (_y * 8);
            tilemap_set_at_pixel(_floor_tmid, get_tile_id(30 + (_x mod 2), VILLAGE_TILES_Y + 4 + (_y mod 2)), _place_x, _place_y);
          }
        }
        break;

      case TEMPLATE_OBJ_GID.PATH2:
        for (_y = 0; _y < _obj_tile_h; _y++) {
          for (_x = 0; _x < _obj_tile_w; _x++) {
            var _place_x = _obj_x + (_x * 8);
            var _place_y = _obj_y + (_y * 8);
            tilemap_set_at_pixel(_decor_tmid, get_tile_id(32, VILLAGE_TILES_Y + 5), _place_x, _place_y);
          }
        }
        break;
      case TEMPLATE_OBJ_GID.PATH3:
        for (_y = 0; _y < _obj_tile_h; _y++) {
          for (_x = 0; _x < _obj_tile_w; _x++) {
            var _place_x = _obj_x + (_x * 8);
            var _place_y = _obj_y + (_y * 8);
            tilemap_set_at_pixel(_decor_tmid, get_tile_id(30 + (_x mod 2), VILLAGE_TILES_Y + 6 + (_y mod 2)), _place_x, _place_y);
          }
        }
        break;

      case TEMPLATE_OBJ_GID.PATH4:
        for (_y = 0; _y < _obj_tile_h; _y++) {
          for (_x = 0; _x < _obj_tile_w; _x++) {
            var _place_x = _obj_x + (_x * 8);
            var _place_y = _obj_y + (_y * 8);
            tilemap_set_at_pixel(_water_tmid, get_tile_id(32, VILLAGE_TILES_Y + 7), _place_x, _place_y);
          }
        }
        break;

      case TEMPLATE_OBJ_GID.PATH5:
        for (_y = 0; _y < _obj_tile_h; _y++) {
          for (_x = 0; _x < _obj_tile_w; _x++) {
            var _place_x = _obj_x + (_x * 8);
            var _place_y = _obj_y + (_y * 8);
            tilemap_set_at_pixel(_water_tmid, get_tile_id(33 + (_x mod 2), VILLAGE_TILES_Y + 4 + (_y mod 2)), _place_x, _place_y);
          }
        }
        break;

      case TEMPLATE_OBJ_GID.PATH6:
        for (_y = 0; _y < _obj_tile_h; _y++) {
          for (_x = 0; _x < _obj_tile_w; _x++) {
            var _place_x = _obj_x + (_x * 8);
            var _place_y = _obj_y + (_y * 8);
            tilemap_set_at_pixel(_water_tmid, get_tile_id(32, VILLAGE_TILES_Y + 6), _place_x, _place_y);
          }
        }
        break;

      case TEMPLATE_OBJ_GID.PATH7:
        for (_y = 0; _y < _obj_tile_h; _y++) {
          for (_x = 0; _x < _obj_tile_w; _x++) {
            var _place_x = _obj_x + (_x * 8);
            var _place_y = _obj_y + (_y * 8);
            tilemap_set_at_pixel(_water_tmid, get_tile_id(32, VILLAGE_TILES_Y + 8), _place_x, _place_y);
          }
        }
        break;

      case TEMPLATE_OBJ_GID.PATH8:
        for (_y = 0; _y < _obj_tile_h; _y++) {
          for (_x = 0; _x < _obj_tile_w; _x++) {
            var _place_x = _obj_x + (_x * 8);
            var _place_y = _obj_y + (_y * 8);
            tilemap_set_at_pixel(_water_tmid, get_tile_id(32, VILLAGE_TILES_Y + 9), _place_x, _place_y);
          }
        }
        break;

      case TEMPLATE_OBJ_GID.PATH9:
        for (_y = 0; _y < _obj_tile_h; _y++) {
          for (_x = 0; _x < _obj_tile_w; _x++) {
            var _place_x = _obj_x + (_x * 8);
            var _place_y = _obj_y + (_y * 8);
            tilemap_set_at_pixel(_decor_tmid, get_tile_id(30 + (_x mod 2), VILLAGE_TILES_Y + 8), _place_x, _place_y);
          }
        }
        break;

      case TEMPLATE_OBJ_GID.PATH10:
        for (_y = 0; _y < _obj_tile_h; _y++) {
          for (_x = 0; _x < _obj_tile_w; _x++) {
            var _place_x = _obj_x + (_x * 8);
            var _place_y = _obj_y + (_y * 8);
            tilemap_set_at_pixel(_decor_tmid, get_tile_id(15 + (_x mod 2), VILLAGE_TILES_Y + 4), _place_x, _place_y);
          }
        }
        break;

      case TEMPLATE_OBJ_GID.PATH_TRIM:
        for (_y = 0; _y < _obj_tile_h; _y++) {
          for (_x = 0; _x < _obj_tile_w; _x++) {
            var _place_x = _obj_x + (_x * 8);
            var _place_y = _obj_y + (_y * 8);
            tilemap_set_at_pixel(_water_tmid, get_tile_id(32, VILLAGE_TILES_Y + 4), _place_x, _place_y);
          }
        }
        break;

      case TEMPLATE_OBJ_GID.DIRT:
        floor_obj_draw_dirt(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _water_tmid);
        break;

      case TEMPLATE_OBJ_GID.DIRT_EDGE1:
        floor_obj_draw_dirt_edge1(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _obj_rot, _water_tmid);
        break;

      case TEMPLATE_OBJ_GID.DIRT_EDGE2:
        floor_obj_draw_dirt_edge2(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _obj_rot, _water_tmid);
        break;

      case TEMPLATE_OBJ_GID.DIRT_EDGE3:
        floor_obj_draw_dirt_edge3(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _obj_rot, _water_tmid);
        break;

      case TEMPLATE_OBJ_GID.SAND:
        for (_y = 0; _y < _obj_tile_h; _y++) {
          for (_x = 0; _x < _obj_tile_w; _x++) {
            var _tile_x = _obj_x + (_x * 8);
            _tile_y = _obj_y + (_y * 8);
            draw_tile_block(_floor_tmid, _tile_x, _tile_y, 42 + ((_tile_x / 8) mod 2), 40 + ((_tile_y / 8) mod 2), 1, 1);
          }
        }
        break;

      case TEMPLATE_OBJ_GID.MEDALLION_PLATFORM:
        draw_tile_block(_water_tmid, _obj_x, _obj_y, 44, VILLAGE_TILES_Y + 13, 2, 2);
        break;

      case TEMPLATE_OBJ_GID.SEAT:
        draw_tile_block(_floor_tmid, _obj_x, _obj_y, 50, VILLAGE_TILES_Y + 10 + (real(_obj_type) * 2), 2, 2);
        wall_obj_create("ObjsFloor_" + _floor_level_str, _obj_x, _obj_y, 2, 2);
        break;

      case TEMPLATE_OBJ_GID.MINE_TRACK_H:
        for (_x = 0; _x < _obj_tile_w; _x++) {
          var _pos_x = _obj_x + (_x * 8);
          draw_tile_block(_water_tmid, _pos_x, _obj_y, 122, VILLAGE_TILES_Y + 1, 1, 2);
        }
        break;
      case TEMPLATE_OBJ_GID.MINE_TRACK_V:
        for (_y = 0; _y < _obj_tile_h; _y++) {
          var _pos_y = _obj_y + (_y * 8);
          draw_tile_block(_water_tmid, _obj_x, _pos_y, 122, VILLAGE_TILES_Y, 2, 1);
        }
        break;
      case TEMPLATE_OBJ_GID.MINE_TRACK_TL:
        draw_tile_block(_water_tmid, _obj_x, _obj_y, 124, VILLAGE_TILES_Y, 2, 2);
        break;
      case TEMPLATE_OBJ_GID.MINE_TRACK_TR:
        draw_tile_block(_water_tmid, _obj_x, _obj_y, 126, VILLAGE_TILES_Y, 2, 2);
        break;
      case TEMPLATE_OBJ_GID.MINE_TRACK_BL:
        draw_tile_block(_water_tmid, _obj_x, _obj_y, 124, VILLAGE_TILES_Y + 2, 2, 2);
        break;
      case TEMPLATE_OBJ_GID.MINE_TRACK_BR:
        draw_tile_block(_water_tmid, _obj_x, _obj_y, 126, VILLAGE_TILES_Y + 2, 2, 2);
        break;

      case TEMPLATE_OBJ_GID.MINE_LAVA:
        for (_y = 0; _y < _obj_tile_h; _y++) {
          for (_x = 0; _x < _obj_tile_w; _x++) {
            var _tile_x = _obj_x + (_x * 8);
            _tile_y = _obj_y + (_y * 8);
            draw_tile_block(global.tmid_lava, _tile_x, _tile_y, 126 + ((_tile_x / 8) mod 2), VILLAGE_TILES_Y + 18 + ((_tile_y / 8) mod 2), 1, 1);
          }
        }
        instance_create_layer(_obj_x + (_obj_w / 2), _obj_y + (_obj_h / 2), "Objs_" + _floor_level_str, obj_coal_light, { room_index: _room_index, color_r: 0.7, color_g: 0.4, color_b: 0.4, light_strength: get_property_value(_properties_array, "LightStrength") });
        CURRENT_ROOM.heat = true;
        break;
    }
  }
}

/// @function floor_obj_create_moving_floor(_obj_x, _obj_y, _obj_w, _obj_h, _obj_gid, _floor_level_str, _room_index)
/// @desc Creates a moving floor.
/// @self Id.Instance
/// @param {Real} _obj_x X position in room pixels
/// @param {Real} _obj_y Y position in room pixels
/// @param {Real} _obj_w Width in room pixels
/// @param {Real} _obj_h Height in room pixels
/// @param {Enum.TEMPLATE_OBJ_GID} _obj_gid Kind of object, from the room template
/// @param {String} _floor_level_str Floor name used in layer names ("Upper" or "Lower")
/// @param {Real} _room_index Index of the room in global.level.Rooms
function floor_obj_create_moving_floor(_obj_x, _obj_y, _obj_w, _obj_h, _obj_gid, _floor_level_str, _room_index) {
  if (!obstacle_room_check(_room_index, ROOM_OBSTACLE_CLASS.MOVING_FLOORS) || global.spawned_water)
    exit;

  var _moving_floor_inst = instance_create_layer(_obj_x, _obj_y, "ObjsFloor_" + _floor_level_str, obj_moving_floor, { W: _obj_w, H: _obj_h });
  switch (_obj_gid) {
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_LEFT:
      _moving_floor_inst.sprite_index = spr_moving_floor_left;
      _moving_floor_inst.dir_x = -1;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_RIGHT:
      _moving_floor_inst.sprite_index = spr_moving_floor_right;
      _moving_floor_inst.dir_x = 1;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_UP:
      _moving_floor_inst.sprite_index = spr_moving_floor_up;
      _moving_floor_inst.dir_y = -1;
      break;
    case TEMPLATE_OBJ_GID.MOVING_FLOOR_DOWN:
      _moving_floor_inst.sprite_index = spr_moving_floor_down;
      _moving_floor_inst.dir_y = 1;
      break;
  }

  global.spawned_moving_floors = true;
}

/// @function floor_obj_draw_carpet_v(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _floor_tmid)
/// @desc Draws a vertical carpet.
/// @param {Real} _obj_x X position in room pixels
/// @param {Real} _obj_y Y position in room pixels
/// @param {Real} _obj_tile_w Width in tiles
/// @param {Real} _obj_tile_h Height in tiles
/// @param {Id.TileMapElement} _floor_tmid Floor tilemap of the object's floor
function floor_obj_draw_carpet_v(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _floor_tmid) {
  // Don't draw carpets for certain levels
  if (global.level.Index == DUNGEON_LEVEL.CATACOMBS || global.level.Index == DUNGEON_LEVEL.SEWERS || global.level.Index == DUNGEON_LEVEL.MOLDORMS_LAIR)
    exit;

  var _tile_y = global.level.Index == DUNGEON_LEVEL.AGHANIM2 ? LEVEL_TILES_Y_AGHANIM2 : LEVEL_TILES_Y;

  for (var _y = 0; _y < _obj_tile_h; _y++) {
    for (var _x = 0; _x < _obj_tile_w; _x++) {
      var _place_x = _obj_x + (_x * 8);
      var _place_y = _obj_y + (_y * 8);
      tilemap_set_at_pixel(_floor_tmid, get_tile_id(111, _tile_y + 2), _place_x, _place_y);
      if (_x == 0 || _x == _obj_tile_w - 1)
        tilemap_set_at_pixel(_floor_tmid, get_tile_id(110, _tile_y + 4), _place_x, _place_y);
    }
  }
}

/// @function floor_obj_draw_rug(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _obj_x2, _obj_y2, _floor_tmid)
/// @desc Draws a rug.
/// @param {Real} _obj_x X position in room pixels
/// @param {Real} _obj_y Y position in room pixels
/// @param {Real} _obj_tile_w Width in tiles
/// @param {Real} _obj_tile_h Height in tiles
/// @param {Real} _obj_x2 Right edge in room pixels
/// @param {Real} _obj_y2 Bottom edge in room pixels
/// @param {Id.TileMapElement} _floor_tmid Floor tilemap of the object's floor
function floor_obj_draw_rug(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _obj_x2, _obj_y2, _floor_tmid) {
  // Don't draw carpets for certain levels
  if (global.level.Index == DUNGEON_LEVEL.CATACOMBS || global.level.Index == DUNGEON_LEVEL.SEWERS || global.level.Index == DUNGEON_LEVEL.MOLDORMS_LAIR)
    exit;

  // TL Corner
  draw_tile_block(_floor_tmid, _obj_x, _obj_y, 15, 0, 1, 1);
  // TR Corner
  draw_tile_block(_floor_tmid, _obj_x2, _obj_y, 17, 0, 1, 1);
  // BL Corner
  draw_tile_block(_floor_tmid, _obj_x, _obj_y2, 15, 2, 1, 1);
  // BR Corner
  draw_tile_block(_floor_tmid, _obj_x2, _obj_y2, 17, 2, 1, 1);

  // Top & Bottom Edges
  for (var _x = 0; _x < _obj_tile_w - 2; _x++) {
    var _floor_x = _obj_x + 8 + (_x * 8);
    draw_tile_block(_floor_tmid, _floor_x, _obj_y, 16, 0, 1, 1);
    draw_tile_block(_floor_tmid, _floor_x, _obj_y2, 16, 2, 1, 1);
  }

  // Top & Bottom Edges
  for (var _y = 0; _y < _obj_tile_h - 2; _y++) {
    var _floor_y = _obj_y + 8 + (_y * 8);
    draw_tile_block(_floor_tmid, _obj_x, _floor_y, 15, 1, 1, 1);
    draw_tile_block(_floor_tmid, _obj_x2, _floor_y, 17, 1, 1, 1);
  }

  // Main floor
  for (var _y = 0; _y < _obj_tile_h - 2; _y++) {
    for (var _x = 0; _x < _obj_tile_w - 2; _x++) {
      var _floor_x = _obj_x + 8 + (_x * 8);
      var _floor_y = _obj_y + 8 + (_y * 8);
      draw_tile_block(_floor_tmid, _floor_x, _floor_y, 16, 1, 1, 1);
    }
  }
}

/// @function floor_obj_draw_dirt(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _water_tmid)
/// @desc Draws a patch of dirt.
/// @param {Real} _obj_x X position in room pixels
/// @param {Real} _obj_y Y position in room pixels
/// @param {Real} _obj_tile_w Width in tiles
/// @param {Real} _obj_tile_h Height in tiles
/// @param {Id.TileMapElement} _water_tmid Water tilemap of the object's floor
function floor_obj_draw_dirt(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _water_tmid) {
  for (var _y = 0; _y < _obj_tile_h; _y++) {
    for (var _x = 0; _x < _obj_tile_w; _x++) {
      var _place_x = _obj_x + (_x * 8);
      var _place_y = _obj_y + (_y * 8);

      var _tile;
      if (chance_roll(0.3)) { // Normal dirt
        _tile = get_tile_id(37, VILLAGE_TILES_Y + 2);
      } else if (chance_roll(0.9)) { // Other dirt
        _tile = choose(get_tile_id(37, VILLAGE_TILES_Y + 1), get_tile_id(36, VILLAGE_TILES_Y + 2), get_tile_id(38, VILLAGE_TILES_Y + 2), get_tile_id(37, VILLAGE_TILES_Y + 3));
      } else { // rocks
        _tile = choose(get_tile_id(35, VILLAGE_TILES_Y), get_tile_id(39, VILLAGE_TILES_Y), get_tile_id(35, VILLAGE_TILES_Y + 1), get_tile_id(39, VILLAGE_TILES_Y + 1));
      }

      tilemap_set_at_pixel(_water_tmid, _tile, _place_x, _place_y);
    }
  }
}

/// @function floor_obj_draw_dirt_edge1(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _obj_rot, _water_tmid)
/// @desc Draws the first kind of dirt edge.
/// @param {Real} _obj_x X position in room pixels
/// @param {Real} _obj_y Y position in room pixels
/// @param {Real} _obj_tile_w Width in tiles
/// @param {Real} _obj_tile_h Height in tiles
/// @param {Real} _obj_rot Rotation, from the room template
/// @param {Id.TileMapElement} _water_tmid Water tilemap of the object's floor
function floor_obj_draw_dirt_edge1(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _obj_rot, _water_tmid) {
  var _tx = (global.level.Index == DUNGEON_LEVEL.START ? 89 : 36);
  for (var _y = 0; _y < _obj_tile_h; _y++) {
    for (var _x = 0; _x < _obj_tile_w; _x++) {
      var _place_x = _obj_x + (_x * 8);
      var _place_y = _obj_y + (_y * 8);

      var _tile;
      switch (_obj_rot) {
        case 0:
          _tile = get_tile_id(_tx, VILLAGE_TILES_Y + 1);
          break;
        case 90:
          _tile = get_tile_id(_tx + 2, VILLAGE_TILES_Y + 1);
          break;
        case -90:
          _tile = get_tile_id(_tx, VILLAGE_TILES_Y + 3);
          break;
        case 180:
          _tile = get_tile_id(_tx + 2, VILLAGE_TILES_Y + 3);
          break;
      }

      tilemap_set_at_pixel(_water_tmid, _tile, _place_x, _place_y);
    }
  }
}

/// @function floor_obj_draw_dirt_edge2(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _obj_rot, _water_tmid)
/// @desc Draws the second kind of dirt edge.
/// @param {Real} _obj_x X position in room pixels
/// @param {Real} _obj_y Y position in room pixels
/// @param {Real} _obj_tile_w Width in tiles
/// @param {Real} _obj_tile_h Height in tiles
/// @param {Real} _obj_rot Rotation, from the room template
/// @param {Id.TileMapElement} _water_tmid Water tilemap of the object's floor
function floor_obj_draw_dirt_edge2(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _obj_rot, _water_tmid) {
  var _tx = (global.level.Index == DUNGEON_LEVEL.START ? 89 : 36);
  for (var _y = 0; _y < _obj_tile_h; _y++) {
    for (var _x = 0; _x < _obj_tile_w; _x++) {
      var _place_x = _obj_x + (_x * 8);
      var _place_y = _obj_y + (_y * 8);

      var _tile;
      switch (_obj_rot) {
        case 0:
          _tile = get_tile_id(_tx, VILLAGE_TILES_Y);
          break;
        case 90:
          _tile = get_tile_id(_tx + 2, VILLAGE_TILES_Y);
          break;
        case -90:
          _tile = get_tile_id(_tx, VILLAGE_TILES_Y + 4);
          break;
        case 180:
          _tile = get_tile_id(_tx + 2, VILLAGE_TILES_Y + 4);
          break;
      }

      tilemap_set_at_pixel(_water_tmid, _tile, _place_x, _place_y);
    }
  }
}

/// @function floor_obj_draw_dirt_edge3(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _obj_rot, _water_tmid)
/// @desc Draws the third kind of dirt edge.
/// @param {Real} _obj_x X position in room pixels
/// @param {Real} _obj_y Y position in room pixels
/// @param {Real} _obj_tile_w Width in tiles
/// @param {Real} _obj_tile_h Height in tiles
/// @param {Real} _obj_rot Rotation, from the room template
/// @param {Id.TileMapElement} _water_tmid Water tilemap of the object's floor
function floor_obj_draw_dirt_edge3(_obj_x, _obj_y, _obj_tile_w, _obj_tile_h, _obj_rot, _water_tmid) {
  var _tx = (global.level.Index == DUNGEON_LEVEL.START ? 88 : 35);
  for (var _y = 0; _y < _obj_tile_h; _y++) {
    for (var _x = 0; _x < _obj_tile_w; _x++) {
      var _place_x = _obj_x + (_x * 8);
      var _place_y = _obj_y + (_y * 8);

      var _tile;
      switch (_obj_rot) {
        case 0:
          _tile = get_tile_id(_tx + 2, VILLAGE_TILES_Y);
          break;
        case 90:
          _tile = get_tile_id(_tx + 4, VILLAGE_TILES_Y + 2);
          break;
        case -90:
          _tile = get_tile_id(_tx, VILLAGE_TILES_Y + 2);
          break;
        case 180:
          _tile = get_tile_id(_tx + 2, VILLAGE_TILES_Y + 4);
          break;
      }

      tilemap_set_at_pixel(_water_tmid, _tile, _place_x, _place_y);
    }
  }
}

/// @function dungeon_draw_floors(_room_index)
/// @desc Draws the floor tiles of a room for both floors, with their random variations and decorations.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_draw_floors(_room_index) {
  var _main_floor_type = chance_roll(0.85); // Set first style as the dominant one, otherwise the floors clash too much because they change too often from Room to Room
  var _floor_tile_x_upper = _main_floor_type ? 42 : 46;
  var _floor_tile_x_lower = _main_floor_type ? 44 : 48;
  var _floor_tile_y = LEVEL_TILES_Y;

  if (CURRENT_ROOM.forced_theme_floor_upper != -1) {
    _floor_tile_x_upper = 42 + (CURRENT_ROOM.forced_theme_floor_upper * 2);
    _floor_tile_y = 4 + (CURRENT_ROOM.forced_theme_floor * 6);
  }
  if (CURRENT_ROOM.forced_theme_floor_lower != -1) {
    _floor_tile_x_lower = 42 + (CURRENT_ROOM.forced_theme_floor_lower * 2);
    _floor_tile_y = 4 + (CURRENT_ROOM.forced_theme_floor * 6);
  }

  var _boss_room = template_check(_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.BOSS);
  var _increase_floor_decor = _boss_room ? 5 : (chance_roll(0.1) ? choose(1.5, 2, 2.5) : 1);

  var _floor_decor = false;
  switch (global.level.Index) {
    case DUNGEON_LEVEL.START:
      _floor_decor = true;
      break;
    case DUNGEON_LEVEL.CASTLE_JAILS:
      _floor_decor = chance_roll(0.4);
      break;
    case DUNGEON_LEVEL.SEWERS:
      _floor_decor = chance_roll(0.3);
      break;
    case DUNGEON_LEVEL.LANMOLAS_LAIR:
      if (_boss_room)
        _floor_tile_x_upper = 42;
      if (_floor_tile_x_upper < 46)
        CURRENT_ROOM.sand = true;
      break;
    case DUNGEON_LEVEL.CATACOMBS:
    case DUNGEON_LEVEL.MOLDORMS_LAIR:
    case DUNGEON_LEVEL.AGHANIM1:
      _floor_decor = chance_roll(0.6);
      break;
  }

  if (CURRENT_ROOM.template_class == ROOM_TEMPLATE_CLASS.SPECIAL || template_check(_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.UNIQUE, "TMNT") || global.save_level)
    _floor_decor = false;

  if (global.level.Index == DUNGEON_LEVEL.START) {
    _floor_tile_x_lower = 94;
    _floor_tile_x_upper = 94;
    _floor_tile_y = VILLAGE_TILES_Y + 10;
  } else {
    switch (CURRENT_ROOM.template_name) {
      case "Arcade":
        _floor_tile_x_lower = 85;
        _floor_tile_x_upper = 85;
        _floor_tile_y = VILLAGE_TILES_Y + 5;
        break;

      case "TMNT":
        _floor_tile_x_lower = 19;
        _floor_tile_x_upper = 19;
        _floor_tile_y = VILLAGE_TILES_Y + 17;
        break;

      case "FinalBossHall":
      case "FinalBoss":
        _floor_tile_x_lower = 135;
        _floor_tile_x_upper = 135;
        _floor_tile_y = VILLAGE_TILES_Y + 12;
        break;

      default:

        break;
    }
  }

  for (var _y = 0; _y < (CURRENT_ROOM.height / 16); _y++) {
    for (var _x = 0; _x < (CURRENT_ROOM.width / 16); _x++) {
      var _pos_x = CURRENT_ROOM.x + (_x * 16);
      var _pos_y = CURRENT_ROOM.y + (_y * 16);

      draw_tile_block(global.tmid_floor_lower, _pos_x, _pos_y, _floor_tile_x_lower, _floor_tile_y, 2, 2);
      draw_tile_block(global.tmid_floor_upper, _pos_x, _pos_y, _floor_tile_x_upper, _floor_tile_y, 2, 2);

      if (_floor_decor || _boss_room) {
        switch (global.level.Index) {
          case DUNGEON_LEVEL.START:
            if (chance_roll(0.16))
              dungeon_draw_floor_decor(_pos_x, _pos_y, FLOOR_DECOR.GRASS);
            break;

          case DUNGEON_LEVEL.CASTLE_JAILS:

            if (!global.gore)
              break;

            var _decor = (_boss_room ? choose(FLOOR_DECOR.BLOOD, FLOOR_DECOR.BLOOD, FLOOR_DECOR.BONES, FLOOR_DECOR.BLOOD_BONES) : FLOOR_DECOR.BLOOD);

            if (chance_roll(0.03 * _increase_floor_decor))
              dungeon_draw_floor_decor(_pos_x, _pos_y, _decor);

            break;

          case DUNGEON_LEVEL.CATACOMBS:
            if (chance_roll(0.05 * _increase_floor_decor))
              dungeon_draw_floor_decor(_pos_x, _pos_y, FLOOR_DECOR.BONES);
            break;

          case DUNGEON_LEVEL.SEWERS:
            if (chance_roll(0.0085 * _increase_floor_decor))
              dungeon_draw_floor_decor(_pos_x, _pos_y, FLOOR_DECOR.BONES);

            break;

          case DUNGEON_LEVEL.MOLDORMS_LAIR:
          case DUNGEON_LEVEL.AGHANIM1:
            if (chance_roll(0.05 * _increase_floor_decor)) {
              if (global.gore) {
                dungeon_draw_floor_decor(_pos_x, _pos_y, choose(FLOOR_DECOR.BLOOD, FLOOR_DECOR.BLOOD, FLOOR_DECOR.BONES, FLOOR_DECOR.BLOOD_BONES));
              } else {
                dungeon_draw_floor_decor(_pos_x, _pos_y, FLOOR_DECOR.BONES);
              }
            }

            break;
        }
      }
    }
  }

  // Clear Upper Floors colliding with 'LowerFloor' objects

  if (!variable_struct_exists(CURRENT_ROOM.Template, "LowerFloor"))
    exit; // Some template classes don't have the LowerFloors layer, so exit

  var _lower_floor_array = CURRENT_ROOM.Template.LowerFloor;
  var _lower_sections = array_length(_lower_floor_array);

  for (var _lower_section_index = 0; _lower_section_index < _lower_sections; _lower_section_index++) {
    var _section_x = CURRENT_ROOM.x + _lower_floor_array[_lower_section_index].x;
    var _section_y = CURRENT_ROOM.y + _lower_floor_array[_lower_section_index].y;
    var _section_w = _lower_floor_array[_lower_section_index].width;
    var _section_h = _lower_floor_array[_lower_section_index].height;
    for (var _y = 0; _y < _section_h / 8; _y++) {
      for (var _x = 0; _x < _section_w / 8; _x++) {
        tilemap_set_at_pixel(global.tmid_water_upper, 0, _section_x + (_x * 8), _section_y + (_y * 8)); // Clear floor decor
        tilemap_set_at_pixel(global.tmid_floor_upper, 0, _section_x + (_x * 8), _section_y + (_y * 8));
      }
    }
  }
}

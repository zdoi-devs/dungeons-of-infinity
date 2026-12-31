/// @function map_generate_room_sprite(_room_index)
/// @desc Draws the map sprite of a room from its template.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function map_generate_room_sprite(_room_index) {
  if (!global.level.is_boss_level && template_check(_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.BOSS))
    exit;

  room_templates_parse_generate_obj_grids(_room_index);

  var _room_spr_surface = surface_create(CURRENT_ROOM.map_w, CURRENT_ROOM.map_h);
  var _room_spr_surface_visited = surface_create(CURRENT_ROOM.map_w, CURRENT_ROOM.map_h);

  surface_set_target(_room_spr_surface);
  draw_clear_alpha(#242424, 1.0);

  for (var _grid_y = 2; _grid_y < CURRENT_ROOM.map_h - 2; _grid_y++) {
    for (var _grid_x = 2; _grid_x < CURRENT_ROOM.map_w - 2; _grid_x++) {
      if (!CURRENT_ROOM.template_obj_grid.OutOfBounds[_grid_y][_grid_x])
        draw_sprite_ext(spr_pixel, 0, _grid_x, _grid_y, 1, 1, 0, c_black, 1);
      if (CURRENT_ROOM.template_obj_grid.WallsUpper[_grid_y][_grid_x]) {
        draw_sprite_ext(spr_pixel, 0, _grid_x, _grid_y, 1, 1, 0, c_dkgrey, 1);
      }
      if (CURRENT_ROOM.template_obj_grid.ExtraCeilings[_grid_y][_grid_x])
        draw_sprite_ext(spr_pixel, 0, _grid_x, _grid_y, 1, 1, 0, c_dkgrey, 1);
    }
  }

  if (sprite_exists(CURRENT_ROOM.map_spr))
    sprite_delete(CURRENT_ROOM.map_spr);
  CURRENT_ROOM.map_spr = sprite_create_from_surface(_room_spr_surface, 0, 0, CURRENT_ROOM.map_w, CURRENT_ROOM.map_h, false, false, 0, 0);

  surface_reset_target();
  surface_free(_room_spr_surface);

  surface_set_target(_room_spr_surface_visited);
  draw_clear_alpha(MAP_COLOR_CLEAR, 1);

  for (var _grid_y = 2; _grid_y < CURRENT_ROOM.map_h - 2; _grid_y++) {
    for (var _grid_x = 2; _grid_x < CURRENT_ROOM.map_w - 2; _grid_x++) {
      if (!CURRENT_ROOM.template_obj_grid.OutOfBounds[_grid_y][_grid_x])
        draw_sprite_ext(spr_pixel, 0, _grid_x, _grid_y, 1, 1, 0, MAP_COLOR_OUT_OF_BOUNDS, 1);
      if (CURRENT_ROOM.template_obj_grid.WallsUpper[_grid_y][_grid_x]) {
        draw_sprite_ext(spr_pixel, 0, _grid_x, _grid_y, 1, 1, 0, MAP_COLOR_WALLS_UPPER, 1);
      }
      if (CURRENT_ROOM.template_obj_grid.ExtraCeilings[_grid_y][_grid_x])
        draw_sprite_ext(spr_pixel, 0, _grid_x, _grid_y, 1, 1, 0, MAP_COLOR_EXTRA_CEILINGS, 1);
    }
  }

  if (sprite_exists(CURRENT_ROOM.map_spr_visited))
    sprite_delete(CURRENT_ROOM.map_spr_visited);
  CURRENT_ROOM.map_spr_visited = sprite_create_from_surface(_room_spr_surface_visited, 0, 0, CURRENT_ROOM.map_w, CURRENT_ROOM.map_h, false, false, 0, 0);

  surface_reset_target();
  surface_free(_room_spr_surface_visited);
}

/// @function map_init()
/// @desc Draws the map of the whole level and its unexplored version.
/// @self Id.Instance
function map_init() {
  if (!surface_exists(global.map_surface))
    global.map_surface = surface_create(256, 256);

  surface_set_target(global.map_surface);
  draw_clear_alpha(c_black, 0.0);

  // Predraw full unexplored map
  var _rooms = array_length(global.level.Rooms);

  for (var _room_index = 0; _room_index < _rooms; _room_index++) {
    var _house = template_check(_room_index, ROOM_TEMPLATE_CLASS.VILLAGE, ROOM_TEMPLATE_CLASS_VILLAGE.HOUSE) || template_check(_room_index, ROOM_TEMPLATE_CLASS.MINES, ROOM_TEMPLATE_CLASS_MINES.HOUSE);
    var _boss_room = !global.level.is_boss_level && template_check(_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.BOSS);
    var _mine_cave = global.level.Index == DUNGEON_LEVEL.MINES && (CURRENT_ROOM.GridY >= 5 || (CURRENT_ROOM.GridY == 4 && CURRENT_ROOM.GridX != 4 && CURRENT_ROOM.GridX != 5));
    var _mine_map_room = global.level.Index == DUNGEON_LEVEL.MINES && CURRENT_ROOM.GridX == 5 && CURRENT_ROOM.GridY == 1;
    if (CURRENT_ROOM.secret != -1 || _house || _boss_room || _mine_cave || _mine_map_room) {
      continue; // If it's a secret or house Room, don't draw it
    }

    if (sprite_exists(CURRENT_ROOM.map_spr))
      draw_sprite(CURRENT_ROOM.map_spr, 0, CURRENT_ROOM.map_x, CURRENT_ROOM.map_y);
  }

  if (sprite_exists(global.level.map_sprite_all))
    sprite_delete(global.level.map_sprite_all);
  global.level.map_sprite_all = sprite_create_from_surface(global.map_surface, 0, 0, 256, 256, false, false, 0, 0);

  // Predraw full door map

  draw_clear_alpha(c_black, 0.0);

  for (var _room_index = 0; _room_index < _rooms; _room_index++) {
    var _house = template_check(_room_index, ROOM_TEMPLATE_CLASS.VILLAGE, ROOM_TEMPLATE_CLASS_VILLAGE.HOUSE) || template_check(_room_index, ROOM_TEMPLATE_CLASS.MINES, ROOM_TEMPLATE_CLASS_MINES.HOUSE);
    var _boss_room = !global.level.is_boss_level && template_check(_room_index, ROOM_TEMPLATE_CLASS.OTHER, ROOM_TEMPLATE_CLASS_OTHER.BOSS);

    if (_house || _boss_room)
      continue;

    if (sprite_exists(CURRENT_ROOM.map_spr_doors))
      draw_sprite(CURRENT_ROOM.map_spr_doors, 0, CURRENT_ROOM.map_x, CURRENT_ROOM.map_y);
  }

  if (sprite_exists(global.level.map_sprite_doors_all))
    sprite_delete(global.level.map_sprite_doors_all);
  global.level.map_sprite_doors_all = sprite_create_from_surface(global.map_surface, 0, 0, 256, 256, false, false, 0, 0);

  surface_reset_target();
}

/// @function map_update_explored_rooms()
/// @desc Redraws the map with the rooms Link has visited and recounts them.
/// @self Id.Instance
function map_update_explored_rooms() {
  if (!surface_exists(global.map_surface))
    global.map_surface = surface_create(256, 256);

  surface_set_target(global.map_surface);
  draw_clear_alpha(c_black, 0.0);

  global.level.rooms_visted = 0;

  for (var _room_index = 0; _room_index < global.level.room_count; _room_index++) {
    // Draw all explored Rooms on surface

    if (!CURRENT_ROOM.visited)
      continue;
    if (global.level.Index > DUNGEON_LEVEL.START) {
      if (template_check(_room_index, ROOM_TEMPLATE_CLASS.VILLAGE, ROOM_TEMPLATE_CLASS_VILLAGE.HOUSE) || template_check(_room_index, ROOM_TEMPLATE_CLASS.MINES, ROOM_TEMPLATE_CLASS_MINES.HOUSE))
        continue;
    }

    draw_sprite(CURRENT_ROOM.map_spr_visited, 0, CURRENT_ROOM.map_x, CURRENT_ROOM.map_y);

    global.level.rooms_visted++;
  }

  global.level.rooms_visted_percent = global.level.rooms_visted / global.level.room_count;

  if (sprite_exists(global.level.map_sprite_explored))
    sprite_delete(global.level.map_sprite_explored);
  global.level.map_sprite_explored = sprite_create_from_surface(global.map_surface, 0, 0, 256, 256, false, false, 0, 0);

  // Doors Explored

  draw_clear_alpha(c_black, 0.0);

  // Draw all explored Rooms on surface
  for (var _room_index = 0; _room_index < global.level.room_count; _room_index++) {
    if (!CURRENT_ROOM.visited)
      continue;

    if (sprite_exists(CURRENT_ROOM.map_spr_doors))
      draw_sprite(CURRENT_ROOM.map_spr_doors, 0, CURRENT_ROOM.map_x, CURRENT_ROOM.map_y);
  }

  if (sprite_exists(global.level.map_sprite_doors_explored))
    sprite_delete(global.level.map_sprite_doors_explored);
  global.level.map_sprite_doors_explored = sprite_create_from_surface(global.map_surface, 0, 0, 256, 256, false, false, 0, 0);

  surface_reset_target();
}

/// @function map_clear()
/// @desc Deletes the map sprites of the current level.
/// @self Id.Instance
function map_clear() {
  if (is_struct(global.level)) {
    if (sprite_exists(global.level.map_sprite_all))
      sprite_delete(global.level.map_sprite_all);
    if (sprite_exists(global.level.map_sprite_explored))
      sprite_delete(global.level.map_sprite_explored);
    if (sprite_exists(global.level.map_sprite_doors_all))
      sprite_delete(global.level.map_sprite_doors_all);
    if (sprite_exists(global.level.map_sprite_doors_explored))
      sprite_delete(global.level.map_sprite_doors_explored);

    for (var _room_index = 0; _room_index < global.level.room_count; _room_index++) {
      if (sprite_exists(CURRENT_ROOM.map_spr))
        sprite_delete(CURRENT_ROOM.map_spr);
      if (sprite_exists(CURRENT_ROOM.map_spr_visited))
        sprite_delete(CURRENT_ROOM.map_spr_visited);
      if (sprite_exists(CURRENT_ROOM.map_spr_doors))
        sprite_delete(CURRENT_ROOM.map_spr_doors);
    }
  }

  ds_list_clear(global.large_map_items);
}

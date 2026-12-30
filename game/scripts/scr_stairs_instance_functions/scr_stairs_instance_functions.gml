/// @function dungeon_draw_stairs(_room_index)
/// @desc Draws the stairs between the floors of a room and creates their walls.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
function dungeon_draw_stairs(_room_index) {
  if (!variable_struct_exists(CURRENT_ROOM.Template, "Stairs"))
    exit;

  var _tiles_x = 50;
  var _tiles_y = CURRENT_ROOM.forced_theme == -1 ? LEVEL_TILES_Y + 2 : (6 + CURRENT_ROOM.forced_theme * 6);

  var _inst, _wall_inst;
  for (var _stair_index = 0; _stair_index < array_length(CURRENT_ROOM.Template.Stairs); _stair_index++) {
    var _stairs = CURRENT_ROOM.Template.Stairs[_stair_index];

    var _tl_corner_x = CURRENT_ROOM.x + _stairs.x;
    var _tl_corner_y = CURRENT_ROOM.y + _stairs.y;

    var _short_stairs = (_stairs.height == 24);

    switch (_stairs.gid) {
      case TEMPLATE_OBJ_GID.STAIRS_T:
        // Stair floors
        draw_tile_block(global.tmid_walls_lower, _tl_corner_x + 8, _tl_corner_y, _tiles_x + 4, _tiles_y, 2, 1);
        draw_tile_block(global.tmid_walls_lower, _tl_corner_x + 8, _tl_corner_y + 8, _tiles_x + 4, _tiles_y + (_short_stairs ? 2 : 1), 2, _short_stairs ? 2 : 3);

        _inst = wall_obj_create("Objs_Upper", _tl_corner_x + 8, _tl_corner_y, 2, _short_stairs ? 1 : 2);
        _inst.floor_level = UPPER;
        _inst.block_link = false;
        _inst.block_link_carry = false;
        _inst.block_projectiles = false;
        _inst.is_stairs = true;

        _inst = wall_obj_create("Objs_Lower", _tl_corner_x + 8, _tl_corner_y + (_short_stairs ? 8 : 16), 2, 2);
        _inst.floor_level = LOWER;
        _inst.block_link = false;
        _inst.block_link_carry = false;
        _inst.block_projectiles = false;
        _inst.is_stairs = true;

        // Stair rail L

        draw_tile_block(global.tmid_walls_upper, _tl_corner_x, _tl_corner_y, _tiles_x, _tiles_y, 1, 1);
        draw_tile_block(global.tmid_walls_lower, _tl_corner_x, _tl_corner_y + 8, _tiles_x, _tiles_y + 1, 1, _short_stairs ? 2 : 3);
        _wall_inst = wall_obj_create("Objs_Upper", _tl_corner_x, _tl_corner_y, 1, _short_stairs ? 3 : 4);
        _wall_inst.floor_level = UPPER_LOWER;

        // Stair rail R
        draw_tile_block(global.tmid_walls_upper, _tl_corner_x + 24, _tl_corner_y, _tiles_x + 1, _tiles_y, 1, 1);
        draw_tile_block(global.tmid_walls_lower, _tl_corner_x + 24, _tl_corner_y + 8, _tiles_x + 1, _tiles_y + 1, 1, _short_stairs ? 2 : 3);
        _wall_inst = wall_obj_create("Objs_Upper", _tl_corner_x + 24, _tl_corner_y, 1, _short_stairs ? 3 : 4);
        _wall_inst.floor_level = UPPER_LOWER;

        break;

      case TEMPLATE_OBJ_GID.STAIRS_B:

        // Stair floors
        draw_tile_block(global.tmid_walls_lower, _tl_corner_x + 8, _tl_corner_y, _tiles_x + 6, _tiles_y, 2, _short_stairs ? 2 : 3);
        draw_tile_block(global.tmid_walls_lower, _tl_corner_x + 8, _tl_corner_y + (_short_stairs ? 16 : 24), _tiles_x + 6, _tiles_y + 3, 2, 1);

        _inst = wall_obj_create("Objs_Lower", _tl_corner_x + 8, _tl_corner_y, 2, 2);
        _inst.floor_level = LOWER;
        _inst.block_link = false;
        _inst.block_link_carry = false;
        _inst.block_projectiles = false;
        _inst.is_stairs = true;

        _inst = wall_obj_create("Objs_Upper", _tl_corner_x + 8, _tl_corner_y + 16, 2, _short_stairs ? 1 : 2);
        _inst.floor_level = UPPER;
        _inst.block_link = false;
        _inst.block_link_carry = false;
        _inst.block_projectiles = false;
        _inst.is_stairs = true;

        // Stair rail L
        draw_tile_block(global.tmid_walls_lower, _tl_corner_x, _tl_corner_y, _tiles_x + 2, _tiles_y, 1, _short_stairs ? 2 : 3);
        draw_tile_block(global.tmid_walls_upper, _tl_corner_x, _tl_corner_y + (_short_stairs ? 16 : 24), _tiles_x + 2, _tiles_y + 3, 1, 1);
        _wall_inst = wall_obj_create("Objs_Upper", _tl_corner_x, _tl_corner_y, 1, _short_stairs ? 3 : 4);
        _wall_inst.floor_level = UPPER_LOWER;

        // Stair rail R
        draw_tile_block(global.tmid_walls_lower, _tl_corner_x + 24, _tl_corner_y, _tiles_x + 3, _tiles_y, 1, _short_stairs ? 2 : 3);
        draw_tile_block(global.tmid_walls_upper, _tl_corner_x + 24, _tl_corner_y + (_short_stairs ? 16 : 24), _tiles_x + 3, _tiles_y + 3, 1, 1);
        _wall_inst = wall_obj_create("Objs_Upper", _tl_corner_x + 24, _tl_corner_y, 1, _short_stairs ? 3 : 4);
        _wall_inst.floor_level = UPPER_LOWER;

        break;
    }
  }
}

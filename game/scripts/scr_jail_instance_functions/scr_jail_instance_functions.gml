// Feather disable GM2064

/// @function dungeon_draw_jail(_room_index, _x, _y, _tile_w, _tile_h, _type)
/// @desc Draws a jail cell and creates its walls and contents.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Real} _tile_w Width in tiles
/// @param {Real} _tile_h Height in tiles
/// @param {Enum.JAIL_TYPE} _type What the cell contains
function dungeon_draw_jail(_room_index, _x, _y, _tile_w, _tile_h, _type) {
  draw_tile_block(global.tmid_tiles_highest, _x, _y, 56, 0, 1, 1); // TL
  // Top beam
  for (var i = 0; i < _tile_w - 2; i++) {
    draw_tile_block(global.tmid_tiles_highest, _x + 8 + (i * 8), _y, 57, 0, 1, 1);
  }
  draw_tile_block(global.tmid_tiles_highest, _x + ((_tile_w - 1) * 8), _y, 61, 0, 1, 1); // TR

  // Tile widths for each side of entrance including half of entrance width
  var _tiles_w_left_side = floor(_tile_w / 2);
  var _tiles_w_right_side = _tile_w - _tiles_w_left_side;
  var _right_side_x = _x + (_tiles_w_left_side * 8);

  var _w = _tile_w * 8;

  var _checks_x = _x + (_w / 2);
  var _checks_y = _y + 32;

  var _floor_level_str = get_floor_level_string(_checks_x, _checks_y);
  var _jail_base_wall_layer = get_floor_level_tmid("Tiles_Walls", _checks_x, _checks_y);

  var _jail_is_in_section = in_section_area(_room_index, _checks_x, _checks_y, CURRENT_ROOM.Section_ID, true);

  switch (_type) {
    case JAIL_TYPE.PRISONER:

      jail_draw_prisoner(_x, _y, _tile_w, _tiles_w_left_side, _tiles_w_right_side, _right_side_x, _w, _checks_x, _floor_level_str, _jail_base_wall_layer, _jail_is_in_section, _room_index);

      break;

    case JAIL_TYPE.OPEN:
    case JAIL_TYPE.LOCKED:

      jail_draw_cell(_x, _y, _tiles_w_left_side, _tiles_w_right_side, _right_side_x, _floor_level_str, _jail_base_wall_layer, _jail_is_in_section, _room_index, _type);

      break;
  }

  add_used_space(_room_index, _x + 24, _y, _x + _w - 25, _y + 31, USED_SPACE_TYPE.OBJ, _jail_is_in_section);
}

/// @function jail_draw_prisoner(_x, _y, _tile_w, _tiles_w_left_side, _tiles_w_right_side, _right_side_x, _w, _checks_x, _floor_level_str, _jail_base_wall_layer, _jail_is_in_section, _room_index)
/// @desc Draws a jail cell with a prisoner and creates its objects.
/// @self Id.Instance
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Real} _tile_w Width in tiles
/// @param {Real} _tiles_w_left_side Width of the bars left of the door, in tiles
/// @param {Real} _tiles_w_right_side Width of the bars right of the door, in tiles
/// @param {Real} _right_side_x X position of the right side of the bars
/// @param {Real} _w Width in pixels
/// @param {Real} _checks_x X position to check for walls
/// @param {String} _floor_level_str Floor name used in layer names ("Upper" or "Lower")
/// @param {Id.TileMapElement} _jail_base_wall_layer Wall tilemap of the jail floor
/// @param {Bool} _jail_is_in_section True when the jail is in the active section
/// @param {Real} _room_index Index of the room in global.level.Rooms
function jail_draw_prisoner(_x, _y, _tile_w, _tiles_w_left_side, _tiles_w_right_side, _right_side_x, _w, _checks_x, _floor_level_str, _jail_base_wall_layer, _jail_is_in_section, _room_index) {
  // Top vertical bars
  for (var i = 0; i < _tile_w - 4; i++) { // Top left
    draw_tile_block(global.tmid_tiles_higher, _x + 16 + (i * 8), _y + 8, 57, 1, 1, 1);
  }

  // Top horizontal bars
  draw_tile_block(global.tmid_tiles_higher, _x + 8, _y + 16, 56, 2, 1, 1);
  draw_tile_block(global.tmid_tiles_higher, _right_side_x + ((_tiles_w_right_side - 2) * 8), _y + 16, 61, 2, 1, 1);
  for (var i = 0; i < _tile_w - 4; i++) { // Left side
    draw_tile_block(global.tmid_tiles_higher, _x + 16 + (i * 8), _y + 16, 57, 2, 1, 1);
  }

  // Bottom bars
  for (var i = 0; i < _tile_w - 4; i++) { // Top left
    draw_tile_block(global.tmid_decor_upper, _x + 16 + (i * 8), _y + 24, 57, 3, 1, 1);
  }
  draw_tile_block(global.tmid_decor_upper, _right_side_x - 8, _y + 16, 58, 2, 1, 1);
  draw_tile_block(global.tmid_decor_upper, _right_side_x - 8, _y + 24, 58, 3, 1, 1);

  // Left base walls
  draw_tile_block(_jail_base_wall_layer, _x + 24, _y + 32, 56, 3, 1, 1);
  for (var i = 0; i < _tile_w - 8; i++) {
    draw_tile_block(_jail_base_wall_layer, _x + 32 + (i * 8), _y + 32, 61, 3, 1, 1);
  }
  draw_tile_block(_jail_base_wall_layer, _x + _w - 32, _y + 32, 56, 3, 1, 1);

  var _wall_inst = wall_obj_create("Objs_" + _floor_level_str, _x + 24, _y + 24, _tile_w - 6, 2);

  // Light
  if (CURRENT_ROOM.Lighting && global.challenge_options[CHALLENGE_OPTION.DARKNESS] != CHALLENGE_OPTION_DARKNESS.NO_LIGHTS) {
    instance_create_layer(_x + (_tiles_w_left_side * 8) - 16, _y - 32, "ObjsDoors_Upper", obj_wall_light, { room_index: _room_index, Location: DIR_TOP, Status: true });
  }

  add_used_space(_room_index, _x + 24, _y - 16, _x + _w - 25, _y - 1, USED_SPACE_TYPE.OBJ, _jail_is_in_section);

  var _index;
  // prisoner
  if (ds_list_size(global.unused_prisoners) == 0) {
    // If all prisoners were used, just use dead prisoner
    _index = choose(PRISONER.DEAD1, PRISONER.DEAD2, PRISONER.DEAD3);
  } else {
    // Pick first prisoner index from shuffled list, then delete it from the list so it's not picked twice
    _index = global.unused_prisoners[| 0];
    ds_list_delete(global.unused_prisoners, 0);

    if (_index == PRISONER.WET_BANDITS) {
      CURRENT_ROOM.wet_bandits = true;
      dungeon_draw_water(_room_index);
    }
  }

  if (!global.gore && (_index == PRISONER.DEAD1 || _index == PRISONER.DEAD2 || _index == PRISONER.DEAD3))
    exit;

  var _buffer_w = (_w - 96) / 2;
  instance_create_layer(_checks_x + irandom_range(-_buffer_w, _buffer_w), _y + 8, "Objs_" + _floor_level_str, obj_prisoner, { Index: _index });
}

/// @function jail_draw_cell(_x, _y, _tiles_w_left_side, _tiles_w_right_side, _right_side_x, _floor_level_str, _jail_base_wall_layer, _jail_is_in_section, _room_index, _type)
/// @desc Draws an open or locked jail cell and creates its objects.
/// @self Id.Instance
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Real} _tiles_w_left_side Width of the bars left of the door, in tiles
/// @param {Real} _tiles_w_right_side Width of the bars right of the door, in tiles
/// @param {Real} _right_side_x X position of the right side of the bars
/// @param {String} _floor_level_str Floor name used in layer names ("Upper" or "Lower")
/// @param {Id.TileMapElement} _jail_base_wall_layer Wall tilemap of the jail floor
/// @param {Bool} _jail_is_in_section True when the jail is in the active section
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _type Type of the thing to create
function jail_draw_cell(_x, _y, _tiles_w_left_side, _tiles_w_right_side, _right_side_x, _floor_level_str, _jail_base_wall_layer, _jail_is_in_section, _room_index, _type) {
  // Top vertical bars
  for (var i = 0; i < _tiles_w_left_side - 3; i++) { // Top left
    draw_tile_block(global.tmid_tiles_higher, _x + 16 + (i * 8), _y + 8, 57, 1, 1, 1);
  }
  for (var i = 0; i < _tiles_w_right_side - 3; i++) { // Top right
    draw_tile_block(global.tmid_tiles_higher, _x + (_tiles_w_left_side * 8) + 8 + (i * 8), _y + 8, 60, 1, 1, 1);
  }

  // Top horizontal bars
  draw_tile_block(global.tmid_tiles_higher, _x + 8, _y + 16, 56, 2, 1, 1);
  draw_tile_block(global.tmid_tiles_higher, _right_side_x + ((_tiles_w_right_side - 2) * 8), _y + 16, 61, 2, 1, 1);
  for (var i = 0; i < _tiles_w_left_side - 3; i++) { // Left side
    draw_tile_block(global.tmid_tiles_higher, _x + 16 + (i * 8), _y + 16, 57, 2, 1, 1);
  }
  for (var i = 0; i < _tiles_w_right_side - 3; i++) { // Right side
    draw_tile_block(global.tmid_tiles_higher, _right_side_x + 8 + (i * 8), _y + 16, 59, 2, 1, 1);
  }

  // Bottom bars
  for (var i = 0; i < _tiles_w_left_side - 3; i++) { // Top left
    draw_tile_block(global.tmid_decor_upper, _x + 16 + (i * 8), _y + 24, 57, 3, 1, 1);
  }
  for (var i = 0; i < _tiles_w_right_side - 3; i++) { // Top right
    draw_tile_block(global.tmid_decor_upper, _right_side_x + 8 + (i * 8), _y + 24, 59, 3, 1, 1);
  }

  // Left base walls
  draw_tile_block(_jail_base_wall_layer, _x + 24, _y + 32, 56, 3, 1, 1);
  for (var i = 0; i < _tiles_w_left_side - 6; i++) {
    draw_tile_block(_jail_base_wall_layer, _x + 32 + (i * 8), _y + 32, 61, 3, 1, 1);
  }
  draw_tile_block(_jail_base_wall_layer, _x + (_tiles_w_left_side * 8) - 16, _y + 32, 56, 3, 1, 1);

  // Right base wall
  draw_tile_block(_jail_base_wall_layer, _right_side_x + 8, _y + 32, 56, 3, 1, 1);
  for (var i = 0; i < _tiles_w_right_side - 6; i++) {
    draw_tile_block(_jail_base_wall_layer, _right_side_x + 16 + (i * 8), _y + 32, 61, 3, 1, 1);
  }
  draw_tile_block(_jail_base_wall_layer, _right_side_x + (_tiles_w_right_side * 8) - 32, _y + 32, 56, 3, 1, 1);

  var _wall_inst = wall_obj_create("Objs_" + _floor_level_str, _x + 24, _y + 24, _tiles_w_left_side - 4, 2);
  _wall_inst = wall_obj_create("Objs_" + _floor_level_str, _right_side_x + 8, _y + 24, _tiles_w_right_side - 4, 2);

  // Lock
  if (_type == JAIL_TYPE.LOCKED) {
    var _key_block_inst = instance_create_layer(_right_side_x - 8, _y + 16, "Objs_" + _floor_level_str, obj_key_block);
    _key_block_inst.room_index = _room_index;
    // Add key block to map items list. Any locked door above was already removed from that list
    ds_list_add(global.large_map_items, _key_block_inst);
  }

  // Add used space in front of jail entrance.
  add_used_space(_room_index, _right_side_x - 8, _y + 32, _right_side_x + 8, _y + 64, USED_SPACE_TYPE.OBJ, _jail_is_in_section);
}

// Feather disable GM2064

/// @function treasure_create(_room_index, _x, _y, _contents, _add_wall, [_floor], [_in_section], [_from], [_contents_from])
/// @desc Creates a treasure.
/// @self Id.Instance
/// @param {Real} _room_index Index of the room in global.level.Rooms
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Real} _contents Item class inside, or RANDOM_ITEM
/// @param {Bool} _add_wall True to give it a wall
/// @param {Bool} [_floor] True to place it on the floor layer
/// @param {Bool} [_in_section] True to stay inside the room's active section
/// @param {Enum.ITEM_FROM} [_from] Where the item comes from (pot, enemy size, treasure, shop...)
/// @param {Enum.ITEM_FROM} [_contents_from] Source to record on the contents
/// @return {Id.Instance} The treasure
function treasure_create(_room_index, _x, _y, _contents, _add_wall, _floor = true, _in_section = false, _from = ITEM_FROM.TREASURE, _contents_from = ITEM_FROM.TREASURE) {
  var _floor_level_str = get_floor_level_string(_x, _y);
  var _floor_level_id = get_floor_level_id(_floor_level_str);
  var _layer;
  if (_floor)
    _layer = "ObjsFloor_" + _floor_level_str;
  else
    _layer = "Objs_" + _floor_level_str;
  var _treasure_inst = instance_create_layer(_x + 8, _y + 16, _layer, obj_item_treasure, { from: _from, contents_from: _contents_from });

  _treasure_inst.contents_obj = _contents;
  _treasure_inst.floor_level = _floor_level_id;
  _treasure_inst.in_section = _in_section;
  _treasure_inst.room_index = _room_index;

  treasure_set_sprite_index(_treasure_inst);

  if (_add_wall) {
    // Most treasures will require walls, the ones at the shops don't since they interfere with the shop's wall collision when trying to buy item
    _treasure_inst.wall_inst = wall_obj_create(_layer, _x, _y, 2, 2);
    _treasure_inst.wall_inst.floor_level = _floor_level_id;
    _treasure_inst.wall_inst.block_projectiles = false;
    _treasure_inst.wall_inst.block_items = false;
  }

  if (global.switch_add) {
    CURRENT_ROOM.switch_inst.hidden_obj_inst = _treasure_inst;
    _treasure_inst.visible = false;
    _treasure_inst.is_switch_treasure = true;
    if (_add_wall) {
      _treasure_inst.wall_inst.block_link = false;
      _treasure_inst.wall_inst.block_projectiles = false;
      _treasure_inst.wall_inst.block_enemies = false;
      _treasure_inst.wall_inst.is_hidden_obj = true;
    }
  }

  return _treasure_inst;
}

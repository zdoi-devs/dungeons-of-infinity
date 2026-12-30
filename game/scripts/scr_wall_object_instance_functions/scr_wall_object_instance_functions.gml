/// @function wall_obj_create(_layer, _x, _y, _tile_w, _tile_h, [_position], [_gid], [_wall_obj])
/// @desc Creates a wall, or another object that blocks movement.
/// @self Id.Instance
/// @param {String} _layer Layer to create it on
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Real} _tile_w Width in tiles
/// @param {Real} _tile_h Height in tiles
/// @param {Real} [_position] Side of the room it is on
/// @param {Real} [_gid] Template object it was made from
/// @param {Asset.GMObject} [_wall_obj] Object to create
/// @return {Id.Instance} The wall
function wall_obj_create(_layer, _x, _y, _tile_w, _tile_h, _position = DIR_NONE, _gid = 0, _wall_obj = obj_wall) {
  wall_inst = instance_create_layer(_x, _y, _layer, _wall_obj);
  wall_inst.image_xscale = _tile_w;
  wall_inst.image_yscale = _tile_h;
  wall_inst.Position = _position;
  wall_inst.tile_gid = _gid;

  // Use this method to determine floor level since there may be walls on lower floors with floors above, so using get_floor_level_id() wouldn't work
  if (string_pos("Lower", _layer) != 0)
    wall_inst.floor_level = LOWER; // Default is UPPER

  return wall_inst;
}

/// @function wall_obj_cutout_h(_wall_inst, _x1, _x2)
/// @desc Cuts a gap into a horizontal wall, leaving a wall on either side.
/// @self Id.Instance
/// @param {Id.Instance} _wall_inst Wall instance to cut
/// @param {Real} _x1 Left edge of the gap
/// @param {Real} _x2 Right edge of the gap
function wall_obj_cutout_h(_wall_inst, _x1, _x2) {
  // Split wall_obj with a vertical slice into 2 obj_wall objs

  var _left_wall_x1 = _wall_inst.x;
  var _left_wall_x2 = _x1 - 1;

  var _right_wall_x1 = _x2 + 1;
  var _right_wall_x2 = _wall_inst.x + _wall_inst.sprite_width - 1;

  _wall_inst.image_xscale = (_left_wall_x2 - _left_wall_x1 + 1) / 8;

  var _right_wall_inst = wall_obj_create(_wall_inst.layer, _right_wall_x1, _wall_inst.y, (_right_wall_x2 - _right_wall_x1 + 1) / 8, _wall_inst.sprite_height / 8, _wall_inst.Position, _wall_inst.tile_gid);

  _right_wall_inst.floor_level = _wall_inst.floor_level;

  // Might not need these
  _right_wall_inst.block_link = _wall_inst.block_link;
  _right_wall_inst.block_link_carry = _wall_inst.block_link_carry;
  _right_wall_inst.block_enemies = _wall_inst.block_enemies;
  _right_wall_inst.block_projectiles = _wall_inst.block_projectiles;
  _right_wall_inst.block_items = _wall_inst.block_items;
}

/// @function wall_obj_cutout_v(_wall_inst, _y1, _y2)
/// @desc Cuts a gap into a vertical wall, leaving a wall above and below.
/// @self Id.Instance
/// @param {Id.Instance} _wall_inst Wall instance to cut
/// @param {Real} _y1 Top edge of the gap
/// @param {Real} _y2 Bottom edge of the gap
function wall_obj_cutout_v(_wall_inst, _y1, _y2) {
  // Split wall_obj with a horizontal slice into 2 obj_wall objs

  var _top_wall_y1 = _wall_inst.y;
  var _top_wall_y2 = _y1 - 1;

  var _bottom_wall_y1 = _y2 + 1;
  var _bottom_wall_y2 = _wall_inst.y + _wall_inst.sprite_height - 1;

  _wall_inst.image_yscale = (_top_wall_y2 - _top_wall_y1 + 1) / 8;

  var _bottom_wall_inst = wall_obj_create(_wall_inst.layer, _wall_inst.x, _bottom_wall_y1, _wall_inst.sprite_width / 8, (_bottom_wall_y2 - _bottom_wall_y1 + 1) / 8, _wall_inst.Position, _wall_inst.tile_gid);

  _bottom_wall_inst.floor_level = _wall_inst.floor_level;

  // Might not need these
  _bottom_wall_inst.block_link = _wall_inst.block_link;
  _bottom_wall_inst.block_link_carry = _wall_inst.block_link_carry;
  _bottom_wall_inst.block_enemies = _wall_inst.block_enemies;
  _bottom_wall_inst.block_projectiles = _wall_inst.block_projectiles;
  _bottom_wall_inst.block_items = _wall_inst.block_items;
}

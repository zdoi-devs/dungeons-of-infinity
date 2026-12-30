/// @function get_tile_id(_tile_x, _tile_y)
/// @desc Returns the index of a tile in the tileset.
/// @param {Real} _tile_x Column in the tileset
/// @param {Real} _tile_y Row in the tileset
/// @return {Real} Tile index
function get_tile_id(_tile_x, _tile_y) {
  return (_tile_y * TILESET_W) + _tile_x;
}

/// @function draw_tile_block(_tmid, _pos_x, _pos_y, _top_left_tile_x, _top_left_tile_y, _block_tile_w, _block_tile_h, [_mirror], [_flip], [_rotate_cw])
/// @desc Draws a block of tiles from the tileset onto a tilemap.
/// @param {Id.TileMapElement} _tmid Tilemap to work on
/// @param {Real} _pos_x X position in room pixels
/// @param {Real} _pos_y Y position in room pixels
/// @param {Real} _top_left_tile_x X position of the block's top left tile in the tileset
/// @param {Real} _top_left_tile_y Y position of the block's top left tile in the tileset
/// @param {Real} _block_tile_w Width of the block in tiles
/// @param {Real} _block_tile_h Height of the block in tiles
/// @param {Bool} [_mirror] True to mirror it horizontally
/// @param {Bool} [_flip] True to flip it vertically
/// @param {Bool} [_rotate_cw] True to rotate it 90 degrees clockwise
function draw_tile_block(_tmid, _pos_x, _pos_y, _top_left_tile_x, _top_left_tile_y, _block_tile_w, _block_tile_h, _mirror = false, _flip = false, _rotate_cw = false) {
  for (var _y = 0; _y < _block_tile_h; _y++) {
    for (var _x = 0; _x < _block_tile_w; _x++) {
      var _offset_x = _x;
      var _offset_y = _y;

      var _tile = (get_tile_id(_top_left_tile_x, _top_left_tile_y) + (_y * TILESET_W) + _x);

      _tile = tile_set_mirror(_tile, _mirror);
      _tile = tile_set_flip(_tile, _flip);
      _tile = tile_set_rotate(_tile, _rotate_cw);

      if (_mirror) {
        _offset_x = (_block_tile_w - _x - 1);
      }

      if (_flip) {
        _offset_y = (_block_tile_h - _y - 1);
      }

      if (_rotate_cw) {
        if (_mirror && !_flip) {
          _offset_x = (_block_tile_h - _y - 1);
          _offset_y = (_block_tile_w - _x - 1);
        } else if (_flip && !_mirror) {
          _offset_x = _y;
          _offset_y = _x;
        } else if (_flip && _mirror) {
          _offset_x = _y;
          _offset_y = (_block_tile_w - _x - 1);
        } else {
          _offset_x = (_block_tile_h - _y - 1);
          _offset_y = _x;
        }
      }

      tilemap_set_at_pixel(_tmid, _tile, _pos_x + (_offset_x * 8), _pos_y + (_offset_y * 8));
    }
  }
}

/// @function draw_tile_block_rotate(_tmid, _pos_x, _pos_y, _top_left_tile_x, _top_left_tile_y, _block_tile_w, _block_tile_h, [_angle])
/// @desc Draws a block of tiles rotated by a multiple of 90 degrees.
/// @param {Id.TileMapElement} _tmid Tilemap to work on
/// @param {Real} _pos_x X position in room pixels
/// @param {Real} _pos_y Y position in room pixels
/// @param {Real} _top_left_tile_x X position of the block's top left tile in the tileset
/// @param {Real} _top_left_tile_y Y position of the block's top left tile in the tileset
/// @param {Real} _block_tile_w Width of the block in tiles
/// @param {Real} _block_tile_h Height of the block in tiles
/// @param {Real} [_angle] Angle in degrees (0, 90, 180 or 270)
function draw_tile_block_rotate(_tmid, _pos_x, _pos_y, _top_left_tile_x, _top_left_tile_y, _block_tile_w, _block_tile_h, _angle = 0) {
  var _mirror = false;
  var _flip = false;
  var _rotate_cw = false;

  switch (_angle) {
    case 90:
      _flip = true;
      break;
    case 180:
      _mirror = true;
      _flip = true;
      break;
    case 270:
      _rotate_cw = true;
      break;
  }

  return draw_tile_block(_tmid, _pos_x, _pos_y, _top_left_tile_x, _top_left_tile_y, _block_tile_w, _block_tile_h, _mirror, _flip, _rotate_cw);
}

/// @function clear_tile_block(_tmid, _pos_x, _pos_y, _block_tile_w, _block_tile_h, [_tile_id])
/// @desc Fills a block of a tilemap with one tile, empty by default.
/// @param {Id.TileMapElement} _tmid Tilemap to work on
/// @param {Real} _pos_x X position in room pixels
/// @param {Real} _pos_y Y position in room pixels
/// @param {Real} _block_tile_w Width of the block in tiles
/// @param {Real} _block_tile_h Height of the block in tiles
/// @param {Real} [_tile_id] Tile to fill with
function clear_tile_block(_tmid, _pos_x, _pos_y, _block_tile_w, _block_tile_h, _tile_id = 0) {
  for (var _y = 0; _y < _block_tile_h; _y++) {
    for (var _x = 0; _x < _block_tile_w; _x++)
      tilemap_set_at_pixel(_tmid, _tile_id, _pos_x + (_x * 8), _pos_y + (_y * 8));
  }
}

/// @function collide_tile_block(_tmid, _pos_x, _pos_y, _top_left_tile_x, _top_left_tile_y, _block_w, _block_h)
/// @desc Checks whether the tile at a position belongs to a block of the tileset.
/// @param {Id.TileMapElement} _tmid Tilemap to work on
/// @param {Real} _pos_x X position in room pixels
/// @param {Real} _pos_y Y position in room pixels
/// @param {Real} _top_left_tile_x X position of the block's top left tile in the tileset
/// @param {Real} _top_left_tile_y Y position of the block's top left tile in the tileset
/// @param {Real} _block_w Width of the block in tiles
/// @param {Real} _block_h Height of the block in tiles
/// @return {Bool} True if it does
function collide_tile_block(_tmid, _pos_x, _pos_y, _top_left_tile_x, _top_left_tile_y, _block_w, _block_h) {
  var _tl_tile = get_tile_id(_top_left_tile_x, _top_left_tile_y);

  for (var _y = 0; _y < _block_h; _y++) {
    for (var _x = 0; _x < _block_w; _x++) {
      if (tilemap_get_at_pixel(_tmid, _pos_x, _pos_y) == _tl_tile + (_y * TILESET_W) + _x)
        return true;
    }
  }
  return false;
}

/// @function on_spike_tile(_tmid, _x, _y)
/// @desc Checks whether a position is on spikes.
/// @param {Id.TileMapElement} _tmid Tilemap to work on
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @return {Bool} True if it is
function on_spike_tile(_tmid, _x, _y) {
  var _tile_index = tilemap_get_at_pixel(_tmid, _x, _y);

  return ((_tile_index >= global.spike_tile_id[0] && _tile_index <= global.spike_tile_id[0] + 4) ||
    (_tile_index >= global.spike_tile_id[1] && _tile_index <= global.spike_tile_id[1] + 4));
}

/// @function on_water_tile(_tmid, _x, _y)
/// @desc Checks whether a position is on water or another liquid.
/// @param {Id.TileMapElement} _tmid Tilemap to work on
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @return {Bool} True if it is
function on_water_tile(_tmid, _x, _y) {
  var _tile_index = tilemap_get_at_pixel(_tmid, _x, _y);

  return ((_tile_index >= global.water_tile_start1 && _tile_index <= global.water_tile_start1 + 5) ||
    (_tile_index >= global.water_tile_start2 && _tile_index <= global.water_tile_start2 + 5) ||
    (_tile_index >= global.water_tile_start3 && _tile_index <= global.water_tile_start3 + 5) ||
    (_tile_index >= global.water_tile_start4 && _tile_index <= global.water_tile_start4 + 5) ||
    (_tile_index >= global.water_tile_start5 && _tile_index <= global.water_tile_start5 + 5) ||
    (_tile_index >= global.water_tile_start6 && _tile_index <= global.water_tile_start6 + 5));
}

/// @function on_sand_tile(_tmid, _x, _y)
/// @desc Checks whether a position is on sand.
/// @param {Id.TileMapElement} _tmid Tilemap to work on
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @return {Bool} True if it is
function on_sand_tile(_tmid, _x, _y) {
  var _tile_index = tilemap_get_at_pixel(_tmid, _x, _y);

  for (var i = 0; i < 8; i++) {
    if (_tile_index == global.sand_tile[i])
      return true;
  }

  return false;
}

/// @function carpet_invalid_door(_door_status)
/// @desc Checks whether a door must not have a carpet leading to it.
/// @param {Enum.DOOR_STATUS} _door_status Status of the door
/// @return {Bool} True for secret doors and castle entrances
function carpet_invalid_door(_door_status) {
  return (_door_status == DOOR_STATUS.SECRET_CLOSED || _door_status == DOOR_STATUS.SECRET_OPEN || (global.level.Index == DUNGEON_LEVEL.CASTLE && _door_status == DOOR_STATUS.ENTRANCE));
}

/// @function carpet_draw_h(_corner_x, _corner_y, _tile_w, _tile_h, _tmid)
/// @desc Draws a horizontal strip of carpet.
/// @param {Real} _corner_x X position of the top left corner
/// @param {Real} _corner_y Y position of the top left corner
/// @param {Real} _tile_w Width in tiles
/// @param {Real} _tile_h Height in tiles
/// @param {Id.TileMapElement} _tmid Tilemap to work on
function carpet_draw_h(_corner_x, _corner_y, _tile_w, _tile_h, _tmid) {
  for (var _y = 0; _y < _tile_h; _y++) {
    for (var _x = 0; _x < _tile_w; _x++) {
      var _tile_x = _corner_x + (_x * 8);
      var _tile_y = _corner_y + (_y * 8);
      tilemap_set_at_pixel(_tmid, global.carpet_tile_base, _tile_x, _tile_y);
      if (_y == 0 || _y == _tile_h - 1)
        tilemap_set_at_pixel(_tmid, global.carpet_tile_trim, _tile_x, _tile_y);
    }
  }
}

/// @function carpet_draw_v(_corner_x, _corner_y, _tile_w, _tile_h, _tmid)
/// @desc Draws a vertical strip of carpet.
/// @param {Real} _corner_x X position of the top left corner
/// @param {Real} _corner_y Y position of the top left corner
/// @param {Real} _tile_w Width in tiles
/// @param {Real} _tile_h Height in tiles
/// @param {Id.TileMapElement} _tmid Tilemap to work on
function carpet_draw_v(_corner_x, _corner_y, _tile_w, _tile_h, _tmid) {
  for (var _y = 0; _y < _tile_h; _y++) {
    for (var _x = 0; _x < _tile_w; _x++) {
      var _tile_x = _corner_x + (_x * 8);
      var _tile_y = _corner_y + (_y * 8);
      tilemap_set_at_pixel(_tmid, global.carpet_tile_base, _tile_x, _tile_y);
      if (_x == 0 || _x == _tile_w - 1)
        tilemap_set_at_pixel(_tmid, global.carpet_tile_trim, _tile_x, _tile_y);
    }
  }
}

/// @function carpet_draw_full(_corner_x, _corner_y, _tile_w, _tile_h, _tmid)
/// @desc Draws a rectangle of carpet with a border on every side.
/// @param {Real} _corner_x X position of the top left corner
/// @param {Real} _corner_y Y position of the top left corner
/// @param {Real} _tile_w Width in tiles
/// @param {Real} _tile_h Height in tiles
/// @param {Id.TileMapElement} _tmid Tilemap to work on
function carpet_draw_full(_corner_x, _corner_y, _tile_w, _tile_h, _tmid) {
  for (var _y = 0; _y < _tile_h; _y++) {
    for (var _x = 0; _x < _tile_w; _x++) {
      var _tile_x = _corner_x + (_x * 8);
      var _tile_y = _corner_y + (_y * 8);
      tilemap_set_at_pixel(_tmid, global.carpet_tile_base, _tile_x, _tile_y);
      if (_x == 0 || _x == _tile_w - 1 || _y == 0 || _y == _tile_h - 1)
        tilemap_set_at_pixel(_tmid, global.carpet_tile_trim, _tile_x, _tile_y);
    }
  }
}

/// @function carpet_draw_corner(_corner_x, _corner_y, _tmid, _top, _bottom, _left, _right)
/// @desc Draws the 6x6 tile piece that joins carpet strips.
/// @param {Real} _corner_x X position of the top left corner
/// @param {Real} _corner_y Y position of the top left corner
/// @param {Id.TileMapElement} _tmid Tilemap to work on
/// @param {Bool} _top True if a strip joins from above
/// @param {Bool} _bottom True if a strip joins from below
/// @param {Bool} _left True if a strip joins from the left
/// @param {Bool} _right True if a strip joins from the right
function carpet_draw_corner(_corner_x, _corner_y, _tmid, _top, _bottom, _left, _right) {
  for (var _y = 0; _y < 6; _y++) {
    for (var _x = 0; _x < 6; _x++) {
      var _tile_x = _corner_x + (_x * 8);
      var _tile_y = _corner_y + (_y * 8);

      tilemap_set_at_pixel(_tmid, global.carpet_tile_base, _tile_x, _tile_y);

      // corners
      if ((_x == 0 && _y == 0) || (_x == 5 && _y == 0) || (_x == 0 && _y == 5) || (_x == 5 && _y == 5))
        tilemap_set_at_pixel(_tmid, global.carpet_tile_trim, _tile_x, _tile_y);

      // sides
      if (!_top && _x > 0 && _x < 5 && _y == 0)
        tilemap_set_at_pixel(_tmid, global.carpet_tile_trim, _tile_x, _tile_y);
      if (!_bottom && _x > 0 && _x < 5 && _y == 5)
        tilemap_set_at_pixel(_tmid, global.carpet_tile_trim, _tile_x, _tile_y);
      if (!_left && _x == 0 && _y > 0 && _y < 5)
        tilemap_set_at_pixel(_tmid, global.carpet_tile_trim, _tile_x, _tile_y);
      if (!_right && _x == 5 && _y > 0 && _y < 5)
        tilemap_set_at_pixel(_tmid, global.carpet_tile_trim, _tile_x, _tile_y);
    }
  }
}

/// @function corners_on_carpet(_tmid, _x1, _y1, _x2, _y2)
/// @desc Counts how many corners of a rectangle sit on carpet.
/// @param {Id.TileMapElement} _tmid Tilemap to work on
/// @param {Real} _x1 Left edge in room pixels
/// @param {Real} _y1 Top edge in room pixels
/// @param {Real} _x2 Right edge in room pixels
/// @param {Real} _y2 Bottom edge in room pixels
/// @return {Real} Number of corners on carpet
function corners_on_carpet(_tmid, _x1, _y1, _x2, _y2) {
  var _corners = 0;
  var _tile_tl = tilemap_get_at_pixel(_tmid, _x1, _y1);
  var _tile_tr = tilemap_get_at_pixel(_tmid, _x2, _y1);
  var _tile_bl = tilemap_get_at_pixel(_tmid, _x1, _y2);
  var _tile_br = tilemap_get_at_pixel(_tmid, _x2, _y2);
  var _tile_mid = tilemap_get_at_pixel(_tmid, _x1 + round((_x2 - _x1) / 2), _y1 + round((_y2 - _y1) / 2));

  if (_tile_tl == global.carpet_tile_base || _tile_tl == global.carpet_tile_trim)
    _corners++;
  if (_tile_tr == global.carpet_tile_base || _tile_tr == global.carpet_tile_trim)
    _corners++;
  if (_tile_bl == global.carpet_tile_base || _tile_bl == global.carpet_tile_trim)
    _corners++;
  if (_tile_br == global.carpet_tile_base || _tile_br == global.carpet_tile_trim)
    _corners++;
  if (_tile_mid == global.carpet_tile_base || _tile_mid == global.carpet_tile_trim)
    _corners++;

  return _corners;
}

/// @function arcade_set_cam([_w], [_h])
/// @desc Sets the size of the arcade game screen and resizes its viewport to match.
/// @param {Real} [_w] Width in pixels
/// @param {Real} [_h] Height in pixels
function arcade_set_cam(_w = global.arcade_cam_w, _h = global.arcade_cam_h) {
  global.arcade_cam_w = _w;
  global.arcade_cam_h = _h;

  arcade_set_vp(_w, _h);
}

/// @function arcade_set_vp([_w], [_h])
/// @desc Rebuilds the arcade viewport surface and the CRT sizes for the given screen size.
/// @param {Real} [_w] Width in pixels
/// @param {Real} [_h] Height in pixels
function arcade_set_vp(_w = global.arcade_cam_w, _h = global.arcade_cam_h) {
  global.arcade_vp_sizes[0] = global.arcade_cam_w;
  global.arcade_vp_sizes[1] = global.arcade_cam_h;
  global.arcade_vp_sizes[2] = global.arcade_cam_w * 2;
  global.arcade_vp_sizes[3] = global.arcade_cam_h * 2;

  if (surface_exists(global.arcade_vp_surface))
    surface_free(global.arcade_vp_surface);
  global.arcade_vp_surface = surface_create(global.arcade_cam_w, global.arcade_cam_h);

  surface_clear(global.arcade_vp_surface);

  global.arcade_vp_render_w = global.arcade_cam_w * 4;
  global.arcade_vp_render_h = global.arcade_cam_h * 4;
  global.arcade_vp_render_x = (view_get_wport(0) - global.arcade_vp_render_w) / 2;
  global.arcade_vp_render_y = (view_get_hport(0) - global.arcade_vp_render_h) / 2;
}

/// @function arcade_hiscore_load(_game_index)
/// @desc Reads the saved high score of one arcade game.
/// @param {Enum.ARCADE_GAME} _game_index Arcade game the score belongs to
/// @return {Real} The high score, or -1 if there is no save file
function arcade_hiscore_load(_game_index) {
  var _highscores = arcade_hiscores_load();

  if (_highscores == -1)
    return -1;

  return _highscores[_game_index];
}

/// @function arcade_hiscores_load()
/// @desc Reads the saved high scores of every arcade game.
/// @return {Array} High scores indexed by ARCADE_GAME, or -1 if there is no save file
function arcade_hiscores_load() {
  var _buffer = xzip_read(USERS_FILE, XZIP_FILE_ARCADES);
  if (_buffer == -1)
    return -1;

  var _json_str = buffer_read(_buffer, buffer_string);
  buffer_delete(_buffer);

  return json_parse(_json_str);
}

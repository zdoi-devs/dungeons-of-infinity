/// @function lighting_update_link_light([_pos], [_radius], [_rgb])
/// @desc Updates the light around Link. Any part left at -1 stays the same.
/// @param {Array} [_pos] Position as [x, y]
/// @param {Real} [_radius] Radius of the light
/// @param {Array} [_rgb] Light color, as [red, green, blue]
function lighting_update_link_light(_pos = -1, _radius = -1, _rgb = -1) {
  if (_pos != -1) {
    global.link_light_pos[0] = _pos[0];
    global.link_light_pos[1] = _pos[1];
  }

  if (_radius != -1) {
    global.link_light_pos[2] = _radius;
  }

  if (_rgb != -1) {
    global.link_light_rgb[0] = _rgb[0];
    global.link_light_rgb[1] = _rgb[1];
    global.link_light_rgb[2] = _rgb[2];
  }
}

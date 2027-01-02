/// @function set_brightness(_brightness)
/// @desc Draws everything that follows brighter, until shader_reset().
/// @param {Real} _brightness Amount of light to add
function set_brightness(_brightness) {
  shader_set(shd_bright_contrast);
  var _shader_param = shader_get_uniform(shd_bright_contrast, "brightness_amount");
  shader_set_uniform_f(_shader_param, _brightness);
}

/// @function set_hue(_pos)
/// @desc Draws everything that follows in another hue, until shader_reset().
/// @param {Real} _pos Position on the color wheel
function set_hue(_pos) {
  shader_set(shd_hue);
  var _shader_param = shader_get_uniform(shd_hue, "u_Position");
  shader_set_uniform_f(_shader_param, _pos);
}

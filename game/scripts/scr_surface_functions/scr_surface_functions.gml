/// @function surface_clear(_surface)
/// @desc Makes a surface fully transparent.
/// @param {Id.Surface} _surface Surface to draw
function surface_clear(_surface) {
  surface_set_target(_surface);
  draw_clear_alpha(c_black, 0.0);
  surface_reset_target();
}

/// @function surface_clear_to_color(_surface, _color)
/// @desc Fills a surface with a color.
/// @param {Id.Surface} _surface Surface to draw
/// @param {Constant.Color} _color Color to draw with
function surface_clear_to_color(_surface, _color) {
  surface_set_target(_surface);
  draw_clear_alpha(_color, 1.0);
  surface_reset_target();
}

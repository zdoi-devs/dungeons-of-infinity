/// @function crt_draw(_surface, _surface_x, _surface_y, _sizes, _radial_distortion_use, _radial_distortion_amount, _border_use, _border_corner_size, _border_corner_smoothness, _scanlines_use, _rgb_sep_use, _noise_use, _noise_strength)
/// @desc Draws a surface through the CRT screen shader.
/// @param {Id.Surface} _surface Surface to draw
/// @param {Real} _surface_x X position to draw at
/// @param {Real} _surface_y Y position to draw at
/// @param {Array} _sizes Surface and screen sizes, as [surface w, surface h, screen w, screen h]
/// @param {Bool} _radial_distortion_use True to curve the picture
/// @param {Real} _radial_distortion_amount Strength of the curve
/// @param {Bool} _border_use True to draw the screen border
/// @param {Real} _border_corner_size Size of the rounded corners
/// @param {Real} _border_corner_smoothness Softness of the corner edge
/// @param {Bool} _scanlines_use True to draw scanlines
/// @param {Bool} _rgb_sep_use True to separate the color channels
/// @param {Bool} _noise_use True to add noise
/// @param {Real} _noise_strength Strength of the noise
function crt_draw(_surface, _surface_x, _surface_y, _sizes, _radial_distortion_use, _radial_distortion_amount, _border_use, _border_corner_size, _border_corner_smoothness, _scanlines_use, _rgb_sep_use, _noise_use, _noise_strength) {
  shader_set(shd_crt);

  shader_set_uniform_f(global.uni_crt_sizes, _sizes[0], _sizes[1], _sizes[2], _sizes[3]);

  shader_set_uniform_f(global.uni_use_radial_distortion, _radial_distortion_use);
  shader_set_uniform_f(global.uni_radial_distortion_amount, clamp(_radial_distortion_amount, -2, 2));

  shader_set_uniform_f(global.uni_use_border, _border_use);
  shader_set_uniform_f(global.uni_border_corner_size, _border_corner_size);
  shader_set_uniform_f(global.uni_border_corner_smoothness, _border_corner_smoothness);

  shader_set_uniform_f(global.uni_use_scanlines, _scanlines_use);

  shader_set_uniform_f(global.uni_use_rgb_separation, _rgb_sep_use);

  shader_set_uniform_f(global.uni_use_noise, _noise_use);
  shader_set_uniform_f(global.uni_noise_strength, clamp(_noise_strength, 0, 1));
  shader_set_uniform_f(global.uni_timer, get_timer());

  draw_surface(_surface, _surface_x, _surface_y);

  shader_reset();
}

/// @function crt_draw_stretched(_surface, _surface_x, _surface_y, _stretch_w, _stretch_h, _sizes, _radial_distortion_use, _radial_distortion_amount, _border_use, _border_corner_size, _border_corner_smoothness, _scanlines_use, _rgb_sep_use, _noise_use, _noise_strength)
/// @desc Draws a surface through the CRT screen shader at a given size.
/// @param {Id.Surface} _surface Surface to draw
/// @param {Real} _surface_x X position to draw at
/// @param {Real} _surface_y Y position to draw at
/// @param {Real} _stretch_w Width to draw at
/// @param {Real} _stretch_h Height to draw at
/// @param {Array} _sizes Surface and screen sizes, as [surface w, surface h, screen w, screen h]
/// @param {Bool} _radial_distortion_use True to curve the picture
/// @param {Real} _radial_distortion_amount Strength of the curve
/// @param {Bool} _border_use True to draw the screen border
/// @param {Real} _border_corner_size Size of the rounded corners
/// @param {Real} _border_corner_smoothness Softness of the corner edge
/// @param {Bool} _scanlines_use True to draw scanlines
/// @param {Bool} _rgb_sep_use True to separate the color channels
/// @param {Bool} _noise_use True to add noise
/// @param {Real} _noise_strength Strength of the noise
function crt_draw_stretched(_surface, _surface_x, _surface_y, _stretch_w, _stretch_h, _sizes, _radial_distortion_use, _radial_distortion_amount, _border_use, _border_corner_size, _border_corner_smoothness, _scanlines_use, _rgb_sep_use, _noise_use, _noise_strength) {
  shader_set(shd_crt);

  shader_set_uniform_f(global.uni_crt_sizes, _sizes[0], _sizes[1], _sizes[2], _sizes[3]);

  shader_set_uniform_f(global.uni_use_radial_distortion, _radial_distortion_use);
  shader_set_uniform_f(global.uni_radial_distortion_amount, clamp(_radial_distortion_amount, -2, 2));

  shader_set_uniform_f(global.uni_use_border, _border_use);
  shader_set_uniform_f(global.uni_border_corner_size, _border_corner_size);
  shader_set_uniform_f(global.uni_border_corner_smoothness, _border_corner_smoothness);

  shader_set_uniform_f(global.uni_use_scanlines, _scanlines_use);

  shader_set_uniform_f(global.uni_use_rgb_separation, _rgb_sep_use);

  shader_set_uniform_f(global.uni_use_noise, _noise_use);
  shader_set_uniform_f(global.uni_noise_strength, clamp(_noise_strength, 0, 1));
  shader_set_uniform_f(global.uni_timer, get_timer());

  draw_surface_stretched(_surface, _surface_x, _surface_y, _stretch_w, _stretch_h);

  shader_reset();
}

/// @description obj_boss_lanmola_rock Draw Event

if (!alttp_visuals) {
  pixel_render_normal();
  exit;
}

// Mirrored in turns: not at all, sideways, upside down, both. The origin is the top left corner, so move
// the mirrored sprite back into place
var _flip = (timer div LANMOLA_ROCK_FLIP_TIME) mod 4;
var _flip_x = _flip mod 2;
var _flip_y = _flip div 2;

pixel_render_dim(true, true, false, noone, 0, false, []);

draw_sprite_ext(sprite_index, image_index, x + _flip_x * sprite_width, y + _flip_y * sprite_height, 1 - 2 * _flip_x, 1 - 2 * _flip_y, 0, c_white, 1);

shader_reset();

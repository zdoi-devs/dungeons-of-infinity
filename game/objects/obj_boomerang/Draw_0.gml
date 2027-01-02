/// @description obj_boomerang Draw Event

pixel_render(true, true, false, noone, 0, false, []);

var _image = floor(image_index);
var _offset_x = (is_alttp ? global.boomerang_image_x[_image] : 0);
var _offset_y = (is_alttp ? global.boomerang_image_y[_image] : 0);
draw_sprite_ext(sprite_index, image_index, x + _offset_x, y_base + _offset_y, flip ? -1 : 1, 1, rot, c_white, 1.0);

shader_reset();

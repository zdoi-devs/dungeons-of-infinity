/// @description obj_pendant_alert Draw Event

draw_set_font(global.font_small);
draw_set_halign(fa_left);

var _rw = string_width(str) + 25;
var _rh = 20;
var _rx = obj_camera.X + ((CAM_W - _rw) / 2);
var _ry = obj_camera.Y + 70;

draw_set_alpha(alpha / 2);
draw_set_color(c_dkgray);
draw_rectangle(_rx, _ry, _rx + _rw - 1, _ry + _rh - 1, false);

draw_set_alpha(alpha);
draw_set_color(c_white);
draw_sprite(sprite_index, image_index, _rx + 10, _ry + 18);
draw_text(_rx + 21, _ry + 8, str);

draw_set_alpha(1);

/// @description obj_boss_moldorm Draw Event

if (!show_head)
  exit;

moldorm_pixel_render();

if (alttp_visuals) {
  moldorm_draw_head_alttp();
  shader_reset();
  exit;
}

draw_self();

var _a1 = dir + 20;
var _a2 = dir - 20;

var _eye1_a, _eye2_a;
if (state != ENEMY_STATE.WALKING) {
  _eye1_a = eye_a;
  _eye2_a = eye_a;
} else {
  _eye1_a = _a1;
  _eye2_a = _a2;
}
draw_sprite_ext(spr_boss_moldorm_eye, 0, x + lengthdir_x(16, _a1), y + lengthdir_y(16, _a1), 1, 1, _eye1_a, c_white, 1);
draw_sprite_ext(spr_boss_moldorm_eye, 0, x + lengthdir_x(16, _a2), y + lengthdir_y(16, _a2), 1, 1, _eye2_a, c_white, 1);

shader_reset();


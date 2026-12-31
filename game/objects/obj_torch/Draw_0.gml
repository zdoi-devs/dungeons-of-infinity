/// @description obj_torch Draw Event

if (lit) {
  draw_self();
} else {
  pixel_render_dim(true, true, false, noone, 0, false, []);
  draw_self();
  shader_reset();
}

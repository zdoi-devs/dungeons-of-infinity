/// @description obj_simon_frogs Draw Event

var _y = y + 8;

for (var i = 0; i < 4; i++) {
  var _x = x + (i * 18) + 8;

  pixel_render(true, true, true, spr_simon_frogs_pal, i, false, []);

  draw_sprite(spr_simon_frog_pad, 0, _x, _y);
  draw_sprite(spr_frog, Index == i ? note_frames[note_frame] : 0, _x, _y);

  shader_reset();
}

/// @description obj_claw_machine Draw Event

pixel_render(true, true, false, noone, 0, false, []);

draw_sprite(spr_claw_machine_window, clamp(5 - prizes, 0, 5), x + 3, y + 14);

var _claw_x = x + 2 + claw_x;
var _claw_y = y + 14;

switch (state) {
  case CLAW_MACHINE_STATE.RAISE_CLAW:
  case CLAW_MACHINE_STATE.DROP_PRIZE:
    if (win)
      draw_sprite(spr_claw_machine_item, 0, _claw_x + 1.5, _claw_y + claw_y + 5 + drop_item_y);
    break;
}

draw_sprite_stretched(spr_claw_machine_claw, claw_img, _claw_x, _claw_y, 9, 8 + claw_y);

draw_self();

shader_reset();

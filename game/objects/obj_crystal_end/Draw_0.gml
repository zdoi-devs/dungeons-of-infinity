/// @description obj_crystal_end Draw Event

if (!start_state)
  exit;

for (var i = 0; i < 3; i++) {
  if (c_visible[i]) {
    draw_sprite(spr_shadow_large, 0, cx[i], cy[i]);
    draw_sprite(spr_item_crystal, 0, cx[i], cy[i] - cz[i]);
  }
}

if (attack_screen_fade_dir != 0) {
  draw_set_color(c_white);
  draw_set_alpha(attack_screen_fade);
  draw_rectangle(obj_camera.X - 2, obj_camera.Y - 2, obj_camera.X + CAM_W + 3, obj_camera.Y + CAM_H + 3, false);
  draw_set_alpha(1);
}

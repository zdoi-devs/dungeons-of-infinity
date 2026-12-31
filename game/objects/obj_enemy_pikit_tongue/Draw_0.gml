/// @description obj_enemy_pikit_tongue Draw Event

if (global.link_dead)
  exit;

enemy_pixel_render();

if (angle == 0 || angle == 180) {
  var _spr = spr_enemy_pikit_tongue_h;
  var _d = (angle == 0 ? 1 : -1);
  var _spread = (dist / inc) * 1.6;
  for (var i = 0; i < 4; i++) {
    draw_sprite(_spr, 0, start_x + (i * _spread * _d), start_y);
  }
} else if (angle == 45 || angle == 225) {
  var _spr = spr_enemy_pikit_tongue_dr;
  var _d = (angle == 45 ? 1 : -1);
  var _spread = (dist / inc) * 1.2;
  for (var i = 0; i < 4; i++) {
    draw_sprite(_spr, 0, start_x + (i * _spread * _d), start_y + (i * _spread * -_d));
  }
} else if (angle == 90 || angle == 270) {
  var _spr = spr_enemy_pikit_tongue_v;
  var _d = (angle == 90 ? -1 : 1);
  var _spread = (dist / inc) * 1.6;
  for (var i = 0; i < 4; i++) {
    draw_sprite(_spr, 0, start_x, start_y + (i * _spread * _d));
  }
} else {
  var _spr = spr_enemy_pikit_tongue_dl;
  var _d = (angle == 135 ? -1 : 1);
  var _spread = (dist / inc) * 1.2;
  for (var i = 0; i < 4; i++) {
    draw_sprite(_spr, 0, start_x + (i * _spread * _d), start_y + (i * _spread * _d));
  }
}

draw_sprite(sprite_index, 0, x, y);

shader_reset();


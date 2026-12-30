/// @description obj_mine_cart Draw Event

pixel_render_dim(true, true, false, noone, 0, false, []);

if (dir == DIR_DOWN && !dir_switch)
  draw_sprite(dwarf_sprite, 0, x, y);

if (!dir_switch)
  draw_sprite(sprite_index, image_index, x, y);

var _rock_y = dir_switch ? y : y + (image_index >= 1 && image_index < 3 ? 1 : 0);
draw_sprite_ext(rock_sprite, rock_index, x + (dir == DIR_LEFT ? 16 : 0), _rock_y, rock_dir_x, 1, 0, c_white, 1);

if (dir != DIR_DOWN && !dir_switch)
  draw_sprite(dwarf_sprite, image_index div 2, x, y);

shader_reset();

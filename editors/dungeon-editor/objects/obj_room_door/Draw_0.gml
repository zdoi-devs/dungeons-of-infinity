/// @description obj_room_door Draw Event

if (Position > 12 && !obj_dungeon_room.chk_lower_floor.chk_status)
  exit;

var _alpha = 0;
var _col = 0;

if (Enabled) {
  _alpha = 1;
  _col = 255;
  if (obj_dungeon_room.selected_door == id)
    set_brightness(0.2);
} else {
  if (mouse_over) {
    _alpha = 0.5;
    _col = 160;
  }
}

draw_sprite_ext(sprite_index, Status, x, y, 1, 1, 0, make_color_rgb(_col, _col, _col), _alpha);

shader_reset();

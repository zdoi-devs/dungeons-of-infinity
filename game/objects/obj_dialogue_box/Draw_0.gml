/// @description obj_dialogue_box Draw Event

if (camera_exists) {
  if (obj_camera.room_transition != DIR_NONE || obj_link.state == LINK_STATE.AUTO_MOVE)
    exit;

  x = obj_camera.X + ((CAM_W - DIALOGUE_BOX_W) / 2);
  y = obj_camera.Y + Y;
} else {
  x = camera_get_view_x(view_camera[0]) + ((camera_get_view_width(view_camera[0]) - DIALOGUE_BOX_W) / 2);
  y = camera_get_view_y(view_camera[0]) + Y;
}

text_x = x + 7;
text_y = y + 7;

if (show_box)
  draw_sprite_stretched(sprite_index, image_index, x, y, DIALOGUE_BOX_W, DIALOGUE_BOX_H);

var _y, _str;
if (surface_h > 0) {
  if (!surface_exists(surface))
    surface = surface_create(surface_w, floor(surface_h));

  surface_set_target(surface);
  draw_clear_alpha(c_black, 0.0);
  draw_set_color(text_color);
  draw_set_font(global.font_blue);
  var _dialogue_len = array_length(dialogue_array);

  var _x = 0;
  if (center_text) {
    draw_set_halign(fa_center);
    _x = box_center - 2;
  } else {
    draw_set_halign(fa_left);
  }

  for (var i = 0; i < _dialogue_len; i++) {
    _y = surface_y + (i * 16);
    draw_text(_x, _y, dialogue_array[i]);
  }

  switch (script_code) {
    case DB_SCRIPT_CODE.DIALOGUE_YES_NO:
      draw_set_halign(fa_center);
      _str = text_get("dialogue.choice.yes_no");
      y_pos = (_dialogue_len mod 3 == 2 ? _y + 16 : _y + 24);
      draw_text(box_center, y_pos, _str);
      draw_text(box_center + (input_choice == 0 ? -25 : 6), y_pos, chr(136));
      break;

    case DB_SCRIPT_CODE.DIALOGUE_BUY:
      draw_set_halign(fa_center);
      _str = text_get("dialogue.choice.buy");
      draw_text(box_center, _y + 24, _str);
      switch (input_choice) {
        case 0:
          draw_text(box_center + -52, _y + 24, chr(136));
          break;
        case 1:
          draw_text(box_center + -21, _y + 24, chr(136));
          break;
        case 2:
          draw_text(box_center + 24, _y + 24, chr(136));
          break;
      }
      break;

    case DB_SCRIPT_CODE.DIALOGUE_CHESS_END:
      draw_set_halign(fa_center);
      _str = text_get("dialogue.choice.chess_end");
      draw_text(box_center, _y + 24, _str);
      switch (input_choice) {
        case 0:
          draw_text(box_center + -72, _y + 24, chr(136));
          break;
        case 1:
          draw_text(box_center + -23, _y + 24, chr(136));
          break;
        case 2:
          draw_text(box_center + 14, _y + 24, chr(136));
          break;
      }
      break;
  }

  surface_reset_target();

  draw_surface(surface, text_x, text_y);
}

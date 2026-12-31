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

if (surface_h > 0) {
  // Surfaces can be lost
  if (!surface_exists(surface))
    surface = surface_create(surface_w, floor(surface_h));

  // The surface cuts off the lines that are above or below the box
  surface_set_target(surface);
  draw_clear_alpha(c_black, 0.0);
  draw_set_color(text_color);
  draw_set_font(global.font_blue);

  var _line_x = 0;
  if (center_text) {
    draw_set_halign(fa_center);
    _line_x = box_center - 2;
  } else {
    draw_set_halign(fa_left);
  }

  var _line_y = surface_y;
  for (var i = 0; i < array_length(dialogue_array); i++) {
    _line_y = surface_y + (i * 16);
    draw_text(_line_x, _line_y, dialogue_array[i]);
  }

  dialogue_box_draw_question(_line_y);

  surface_reset_target();

  draw_surface(surface, text_x, text_y);
}

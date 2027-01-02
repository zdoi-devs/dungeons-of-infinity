/// @description obj_menu_game Draw Event

draw_set_alpha(alpha / 2.2);
draw_set_color(#000000);
draw_rectangle(obj_camera.X, obj_camera.Y, obj_camera.X + CAM_W - 1, obj_camera.Y + CAM_H - 1, false);

draw_set_alpha(alpha);
draw_set_color(#FFFFFF);

draw_sprite_stretched(sprite_index, 0, frame_x, frame_y, frame_w, frame_h);

var _page = menu_active_index;
var _config = menu_config[_page];
var _centered = _config[$ "centered"] ?? false;
var _changed = menu_has_changes(_page);
// The frame's border is 15px on every side (nine-slice), so values and scroll arrows stay a few pixels inside it
var _value_right = frame_x + frame_w - 20;

// Page title (the quit prompt, "Options", "Cheats"...), flagged while there are unsaved changes
var _title = menu_title[_page];
if (_title != "") {
  draw_set_font(global.menu_font);
  draw_set_halign(fa_center);
  draw_text(frame_centre, frame_y + (_config[$ "title_y"] ?? 8), _changed ? text_get("menu.unsaved_title", [_title]) : _title);
}

// Warning text
var _msg = _config[$ "message_text"];
if (_msg != undefined) {
  draw_set_color(#FFFFFF);
  menu_draw_message(_msg, frame_centre, frame_y + (_config[$ "message_y"] ?? 28), frame_w - 40, true);
}

var _last_row_y = frame_y;
for (var i = 0; i < menu_count[_page]; i++) {
  if (!menu_is_row_visible(_page, i))
    continue;

  var _row = menu[_page][i];
  var _text = menu_row_label(_row, _changed);
  var _text_y = frame_y + menu_row_y(_page, i);
  _last_row_y = _text_y;

  draw_set_font(global.menu_font_innactive);
  var _text_w = string_width(_text);
  var _text_h = string_height(_text);

  var _text_x, _selector_x;
  if (_centered) {
    draw_set_halign(fa_center);
    _text_x = frame_centre;
    _selector_x = frame_centre - (_text_w / 2) - 2;
  } else {
    draw_set_halign(fa_left);
    _text_x = frame_x + 20;
    _selector_x = frame_x + 18;
  }

  if (i == selector_pos) {
    draw_set_color(#284028);
    draw_set_font(global.menu_font);
    draw_rectangle(_selector_x, _text_y - 2, _selector_x + _text_w + 3, _text_y + _text_h, false);
  }

  draw_set_color(#FFFFFF);
  draw_text(_text_x, _text_y, _text);
  draw_set_halign(fa_left);

  // Toggles and sliders: value on the right edge, greyed out when off
  if (menu_row_has_cells(_row)) {
    menu_draw_cells(_row, _value_right, _text_y, i == selector_pos);
  } else if (menu_row_has_value(_row)) {
    if (!_row.slider && !_row.get(_row)) {
      draw_set_font(global.menu_font_innactive);
      draw_set_color(#404040);
    }
    menu_draw_row_value(_row, _value_right, _text_y);
  }

  draw_set_color(#FFFFFF);
}

menu_draw_column_names(_page, _value_right, frame_y + menu_top_y[_page]);

var _shows_description = _config[$ "shows_description"] ?? false;
var _arrow_y = _last_row_y + 18;
if (_shows_description) {
  // The sides of the frame are 8 pixels wide, and the lines of its border start at the third one
  var _bottom = frame_y + frame_h - 8;
  _arrow_y = _bottom - MENU_DESCRIPTION_H - 8;
  menu_draw_description(menu[_page][selector_pos], sprite_index, 2, frame_x + 8, frame_x + frame_w - 8, _bottom);
}
menu_draw_scroll_arrows(_page, _value_right - 4, frame_y + menu_row_y(_page, menu_scroll[_page]), _arrow_y);

// The description takes the place of the playing time
if (!_shows_description) {
  draw_set_font(global.font_small);
  draw_set_halign(fa_center);
  draw_set_color(#AAAAAA);
  draw_text(frame_centre, play_time_y, text_get("menu.pause.playing_time"));
  draw_text(frame_centre, play_time_y + 8, TimePlayed);
  draw_set_halign(fa_left);
}

draw_set_color(#FFFFFF);

draw_set_alpha(1);

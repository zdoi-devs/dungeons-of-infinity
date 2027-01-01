// The line at the bottom of a page that explains the selected row. Pages with the "shows_description" setting of
// menu_create have it, and rows set its text in their description field. The menu object needs the variables of
// menu_description_init(), and has to call menu_description_free() in its Clean Up event.

/// @function menu_description_init()
/// @desc Creates the variables of the description line.
/// @self Id.Instance
function menu_description_init() {
  menu_description = ""; // The text that is shown
  menu_description_frames = 0; // How long it has been shown
  menu_description_surface = -1; // Cuts off the text at the sides
  menu_separator_surface = -1; // One column of the line above the text
}

/// @function menu_description_free()
/// @desc Frees the memory of the description line.
/// @self Id.Instance
function menu_description_free() {
  if (surface_exists(menu_description_surface))
    surface_free(menu_description_surface);
  if (surface_exists(menu_separator_surface))
    surface_free(menu_separator_surface);
}

/// @function menu_draw_description(_row, _spr, _spr_y, _left, _right, _bottom)
/// @desc Draws the description of a row, below a separator made from the border of the window.
/// @self Id.Instance
/// @param {Struct} _row Menu row struct, as made by menu_item
/// @param {Asset.GMSprite} _spr Sprite of the window
/// @param {Real} _spr_y Where the 4 pixels high border starts in the sprite
/// @param {Real} _left X position where the left border ends
/// @param {Real} _right X position where the right border starts
/// @param {Real} _bottom Y position where the bottom border starts
function menu_draw_description(_row, _spr, _spr_y, _left, _right, _bottom) {
  menu_draw_separator(_spr, _spr_y, _left, _right, _bottom - MENU_DESCRIPTION_H);

  var _text = menu_row_description(_row, menu_column);
  if (_text != menu_description) {
    menu_description = _text;
    menu_description_frames = 0;
  }
  if (_text != "")
    menu_draw_ticker(_text, _left + 7, _bottom - 17, _right - _left - 14);
}

/// @function menu_draw_separator(_spr, _spr_y, _left, _right, _y)
/// @desc Draws a horizontal line that looks like the border of the window: one column from the middle of its top
/// border, stretched from side to side.
/// @self Id.Instance
/// @param {Asset.GMSprite} _spr Sprite of the window
/// @param {Real} _spr_y Where the 4 pixels high border starts in the sprite
/// @param {Real} _left X position of the left side
/// @param {Real} _right X position of the right side
/// @param {Real} _y Y position of the top
function menu_draw_separator(_spr, _spr_y, _left, _right, _y) {
  if (!surface_exists(menu_separator_surface))
    menu_separator_surface = surface_create(1, 4);

  // The windows use nine-slice sprites, and draw_sprite_part() crashes with those
  surface_set_target(menu_separator_surface);
  draw_clear_alpha(c_black, 0);
  draw_sprite_ext(_spr, 0, sprite_get_xoffset(_spr) - (sprite_get_width(_spr) div 2),
    sprite_get_yoffset(_spr) - _spr_y, 1, 1, 0, c_white, 1);
  surface_reset_target();

  draw_surface_ext(menu_separator_surface, _left, _y, _right - _left, 1, 0, c_white, draw_get_alpha());
}

/// @function menu_draw_ticker(_text, _x, _y, _w)
/// @desc Draws a text on a single line. If it does not fit, it scrolls by again and again.
/// @self Id.Instance
/// @param {String} _text Text to draw
/// @param {Real} _x X position of the left side
/// @param {Real} _y Y position of the top
/// @param {Real} _w Width of the line
function menu_draw_ticker(_text, _x, _y, _w) {
  draw_set_font(global.menu_font);
  draw_set_halign(fa_left);
  draw_set_color(c_white);

  var _loop_w = string_width(_text) + MENU_TICKER_GAP;
  var _offset = 0;
  if (string_width(_text) > _w) {
    _offset = floor(max(menu_description_frames - MENU_TICKER_DELAY, 0) * MENU_TICKER_SPEED);
    menu_description_frames++;
    if (_offset >= _loop_w) {
      _offset = 0;
      menu_description_frames = 0;
    }
  }

  var _h = string_height(_text);
  if (!surface_exists(menu_description_surface))
    menu_description_surface = surface_create(_w, _h);
  else if (surface_get_width(menu_description_surface) != _w || surface_get_height(menu_description_surface) != _h)
    surface_resize(menu_description_surface, _w, _h);

  var _alpha = draw_get_alpha();
  draw_set_alpha(1);
  surface_set_target(menu_description_surface);
  draw_clear_alpha(c_black, 0);
  draw_text(-_offset, 0, _text);
  if (_offset > 0)
    draw_text(_loop_w - _offset, 0, _text);
  surface_reset_target();
  draw_set_alpha(_alpha);

  draw_surface_ext(menu_description_surface, _x, _y, 1, 1, 0, c_white, _alpha);
}

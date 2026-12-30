/// @function letter_grid_init()
/// @desc Places the letter grid and its selector for entering a name.
/// @self Id.Instance
function letter_grid_init() {
  letter_grid_x = menu_win_inst_options.x + 14;
  letter_grid_y = menu_win_inst_options.y + 20;
  name_entry_cross_grid_x = 0;
  name_entry_cross_grid_y = 0;
  name_entry_cross_x = letter_grid_get_x(name_entry_cross_grid_x);
  name_entry_cross_y = letter_grid_get_y(name_entry_cross_grid_y);
  name_entry_cross_move_end_x = name_entry_cross_x;
  name_entry_cross_move_end_y = name_entry_cross_y;
  name_entry_name = "";
}

/// @function letter_grid_get_x(_grid_x)
/// @desc Returns the x position of a grid column.
/// @self Id.Instance
/// @param {Real} _grid_x Column
/// @return {Real} X position on screen
function letter_grid_get_x(_grid_x) {
  return letter_grid_x + (_grid_x * global.letter_grid_spacing_w);
}

/// @function letter_grid_get_y(_grid_y)
/// @desc Returns the y position of a grid row.
/// @self Id.Instance
/// @param {Real} _grid_y Row
/// @return {Real} Y position on screen
function letter_grid_get_y(_grid_y) {
  return letter_grid_y + (_grid_y * global.letter_grid_spacing_h);
}

/// @function letter_grid_get_grid_x(_x)
/// @desc Returns the grid column at an x position.
/// @self Id.Instance
/// @param {Real} _x X position on screen
/// @return {Real} Column
function letter_grid_get_grid_x(_x) {
  return floor((_x - letter_grid_x) / global.letter_grid_spacing_w);
}

/// @function letter_grid_get_grid_y(_y)
/// @desc Returns the grid row at a y position.
/// @self Id.Instance
/// @param {Real} _y Y position on screen
/// @return {Real} Row
function letter_grid_get_grid_y(_y) {
  return floor((_y - letter_grid_y) / global.letter_grid_spacing_h);
}

/// @function letter_grid_draw_cross_hair_h()
/// @desc Draws the horizontal line of the crosshair.
/// @self Id.Instance
function letter_grid_draw_cross_hair_h() {
  draw_set_alpha(0.5);
  for (var _x = menu_win_inst_options.x + 6; _x < menu_win_inst_options.x + menu_win_inst_options.W - 6; _x++) {
    draw_sprite(spr_pixel, 0, _x, name_entry_cross_y + 8);
  }
  draw_set_alpha(1);
}

/// @function letter_grid_draw_cross_hair_v()
/// @desc Draws the vertical line of the crosshair.
/// @self Id.Instance
function letter_grid_draw_cross_hair_v() {
  draw_set_alpha(0.5);
  for (var _y = menu_win_inst_options.y + 6; _y < menu_win_inst_options.y + menu_win_inst_options.H - 6; _y++) {
    draw_sprite(spr_pixel, 0, name_entry_cross_x + 3, _y);
  }
  draw_set_alpha(1);
}

/// @function letter_grid_get_letter()
/// @desc Returns the selected letter.
/// @self Id.Instance
/// @return {String} The letter
function letter_grid_get_letter() {
  return global.new_user_chr_map[(name_entry_cross_grid_y * global.letter_grid_columns) + name_entry_cross_grid_x];
}

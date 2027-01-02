/// @description obj_non_duplicatable_list Draw Event - Lists the unique items that exist (debug)

draw_set_color(c_dkgrey);
draw_set_alpha(0.5);
draw_rectangle(obj_camera.X, obj_camera.Y, obj_camera.X + 70, obj_camera.Y + 200, false);

draw_set_alpha(1);
draw_set_color(c_white);
draw_set_font(global.font_small);

var _x = obj_camera.X + 4;
var _y = obj_camera.Y + 4;

var _grid_h = ds_grid_height(global.non_duplicatable_items_that_exist);

draw_text(_x, _y, "ITEMS:");
_y += 6;
for (var i = 0; i < _grid_h; i++) {
  var _item_class = global.non_duplicatable_items_that_exist[# 0, i];
  var _item_index = global.non_duplicatable_items_that_exist[# 1, i];
  draw_text(_x, _y, string_upper(item_name(_item_class, _item_index)));
  _y += 6;
}
_y += 6;

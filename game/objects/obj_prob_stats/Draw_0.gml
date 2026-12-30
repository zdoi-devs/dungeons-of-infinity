/// @description obj_prob_stats Draw Event

if (!visible)
  exit;

draw_set_color(c_dkgrey);
draw_set_alpha(0.7);
draw_rectangle(obj_camera.X, obj_camera.Y, obj_camera.X + 100, obj_camera.Y + 240, false);

draw_set_alpha(1);
draw_set_color(c_white);
draw_set_font(global.font_small);
var _y = draw_y;

for (var i = 0; i < ITEM_CLASSES; i++) {
  var _obj_index = obj_index_from_item_class(i);
  var _obj_name = string_delete(string_upper(object_get_name(_obj_index)), 1, string_length("obj_item_"));

  if (counts[i] > 0) {
    draw_set_halign(fa_left);
    draw_text(draw_x, _y, _obj_name + ": " + string(counts[i]));

    draw_set_halign(fa_right);
    var _percentage = string(percents[i]);
    draw_text(draw_x + 90, _y, _percentage);
    _y += 6;
  }
}

draw_set_halign(fa_center);

if (total > 0) {
  _y += 12;
  draw_text(draw_x + 46, _y + 6, "TOTAL: " + string(total));
}

draw_set_halign(fa_left);

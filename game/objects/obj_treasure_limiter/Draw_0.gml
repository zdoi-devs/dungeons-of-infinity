/// @description obj_treasure_limiter Draw Event

if (!visible)
  exit;

draw_set_color(c_dkgrey);
draw_set_alpha(0.7);
draw_rectangle(obj_camera.X, obj_camera.Y, obj_camera.X + 80, obj_camera.Y + 240, false);

draw_set_alpha(1);
draw_set_color(c_white);
draw_set_font(global.font_small);
var _y = draw_y;
draw_set_halign(fa_left);

for (var _item_index = 0; _item_index < ITEM_CLASSES; _item_index++) {
  switch (_item_index) {
    case ITEM_CLASS.BOOK:
    case ITEM_CLASS.CANE:
    case ITEM_CLASS.CRYSTAL:
    case ITEM_CLASS.FAIRY:
    case ITEM_CLASS.HEART:
    case ITEM_CLASS.KEY:
    case ITEM_CLASS.LETTER:
    case ITEM_CLASS.MAGIC:
    case ITEM_CLASS.MASTER_KEY:
    case ITEM_CLASS.MEDALLION:
    case ITEM_CLASS.MIRROR:
    case ITEM_CLASS.MOON_PEARL:
    case ITEM_CLASS.MUSHROOM:
    case ITEM_CLASS.POWDER:
    case ITEM_CLASS.SPECIAL_KEY:
    case ITEM_CLASS.STAR:
    case ITEM_CLASS.STOPWATCH:
    case ITEM_CLASS.TREASURE:
    case ITEM_CLASS.WISH_STONE:
      continue;
  }

  var _item_name = string_delete(string_upper(object_get_name(obj_index_from_item_class(_item_index))), 1, string_length("obj_item_"));
  draw_text(draw_x, _y, _item_name + ": " + string(global.item_data[_item_index].LimitCount));
  _y += 6;
}

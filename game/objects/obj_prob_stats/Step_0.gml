/// @description obj_prob_stats Step Event

if (!visible)
  exit;

if (reset) {
  counts = 0;
  counts = array_create(ITEM_CLASSES, 0);
  total = 0;
  reset = false;
}

var _item_class = probs_random_item_class(from);
treasure_limiter_update(_item_class);
counts[_item_class]++;
total++;

draw_x = obj_camera.X + 4;
draw_y = obj_camera.Y + 4;

/// @description obj_item_bombs End Step Event

if (setup) {
  Amount = bombs_pick_amount(from);

  setup = false;
}

if (red) {
  image_index = 2;
  show_amount = false;
} else if (Amount == 3) {
  image_index = 1;
  show_amount = false;
} else {
  image_index = 0;
  show_amount = Amount > 1;
}

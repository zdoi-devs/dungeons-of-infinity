/// @description obj_push_block Begin Step Event

if (moved)
  exit;

if (move_x != 0 && move_start && !moved) {
  x += move_x;
  move_dist += abs(move_x);
  if (move_dist >= 16) {
    x += (-sign(move_x) * (move_dist - 16)); // Subtract any remainder
    moved = true;
  }
}

if (move_y != 0 && move_start && !moved) {
  y += move_y;
  move_dist += abs(move_y);
  if (move_dist >= 16) {
    y += (-sign(move_y) * (move_dist - 16)); // Subtract any remainder

    moved = true;
  }
}

if (moved) {
  switch_activate(action, hidden_obj_inst);
}

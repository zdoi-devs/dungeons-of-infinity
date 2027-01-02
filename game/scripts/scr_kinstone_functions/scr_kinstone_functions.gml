/// @function kinstone_pick_index()
/// @desc Picks a random kinstone color. Gold is the rarest.
/// @return {Enum.KINSTONE_COLOR} The color
function kinstone_pick_index() {
  return choose(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 3, 3);
}

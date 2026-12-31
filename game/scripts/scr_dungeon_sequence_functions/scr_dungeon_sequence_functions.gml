/// @function dungeon_seq_randomize(_dungeon_class)
/// @desc Reshuffles the order a user sees a class of dungeons in. The recently played half stays behind
/// the other half.
/// @param {Enum.DUNGEON_CLASS} _dungeon_class Class to reshuffle
function dungeon_seq_randomize(_dungeon_class) {
  var _seq_array = global.users[global.user_index].DungeonSeq[_dungeon_class];

  var _seq_size = array_length(_seq_array);

  var _a_size_l = ceil(_seq_size / 2); // Length of the left side of the array to shuffle
  var _a_size_r = _seq_size - _a_size_l; // Length of the right side of the array to shuffle
  var _centre_w = floor(_seq_size / 12) * 2; // Centre shuffle width, make it an even number
  var _centre_side_w = ceil(_centre_w / 2);

  array_shuffle_ext(_seq_array, 0, _a_size_l); // Shuffle the left side

  array_shuffle_ext(_seq_array, _a_size_l, _a_size_r); // Shuffle the right side

  array_shuffle_ext(_seq_array, _a_size_l - _centre_side_w, _centre_w); // Shuffle the centre

  user_save();
}

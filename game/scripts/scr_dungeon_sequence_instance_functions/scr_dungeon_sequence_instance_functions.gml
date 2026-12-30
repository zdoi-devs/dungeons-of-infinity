/// @function reshuffle_dungeon_sequence()
/// @desc Gives the current user a new dungeon order and saves it.
/// @self Id.Instance
function reshuffle_dungeon_sequence() {
  var _user = global.users[global.user_index];
  dungeon_seq_init(global.user_index);
  user_save();
}

/// @function dungeon_seq_init(_user_index)
/// @desc Creates a new random dungeon order for a user.
/// @self Id.Instance
/// @param {Real} _user_index Index of the user in global.users
function dungeon_seq_init(_user_index) {
  for (var _dungeon_class = 0; _dungeon_class < DUNGEON_CLASSES - 1; _dungeon_class++) {
    var _dungeons = array_length(global.templates_dungeon[_dungeon_class][0]);
    global.users[_user_index].DungeonSeq[_dungeon_class] = array_create_sequence_shuffled(0, _dungeons - 1);
    global.users[_user_index].DungeonSeqIndex[_dungeon_class] = 0;
  }
}

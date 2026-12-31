enum SWITCH_TYPE {
  NONE,
  BLOCK,
  FLOOR_SWITCH,
  FLOOR_SWITCH_MONUMENT,
  TORCHES,
  ARROW_TARGET // These should be used for secret Rooms and bonus treasures only since you might not have arrows
}

enum SWITCH_ACTION {
  NONE,
  OPEN_DOORS,
  REVEAL_HIDDEN_OBJ
}

enum SWITCH_HIDDEN_OBJ_TYPE {
  NONE,
  TREASURE,
  CRYSTAL,
  WARP,
  DOOR
}

enum SPAWN_SWITCH_RETURN_CODE {
  SUCCESS = 1,
  SPAWN_HIDDEN_OBJ_FAIL,
  ADD_SWITCH_FAIL
}
enum SWITCH_BLOCK_COLOR {
  RED,
  BLUE,
  GREEN
}

enum DUNGEON_CLASS {
  CASTLE, // No crystals, no warps
  CASTLE_BASEMENT, // No crystals, no warps
  CASTLE_JAILS, // No crystals, no warps
  CATACOMBS_SEWERS, // Catacombs, Sewers, crystals, no warps
  BOSSES_RUINS, // Crystals, warps
  AGHANIM, // Crystals, warps
  SPECIAL // Village, start, etc
}

enum FLOOR_LEVEL {
  UPPER,
  LOWER
}

enum SECTION_WALL_TYPE {
  RAIL,
  SWITCH_BLOCK
}

enum DOOR_STATUS {
  OPEN,
  CLOSED,
  LOCKED,
  ENTRANCE,
  EXIT
}

enum SPECIAL_OBJECT {
  KEY = 1,
  CRYSTAL,
  DOOR_SWITCH,
  WARP,
  SPECIAL_ROOM,
  BOSS,
  HOUSE,
  JAIL,
  JAIL_KEY,
  ENEMY_TRAP
}

enum ROOM_SIZE {
  _1X1,
  _1X2,
  _2X1,
  _2X2
}

// Feather disable GM2064

#macro CURRENT_ROOM global.level.Rooms[_room_index]
#macro DUNGEON_ROOM global.level.dungeon_template.Rooms[_room_index]
#macro STARTING_ROOM (global.level.Index == DUNGEON_LEVEL.CASTLE && _room_index == global.level.room_index_entrance)
#macro DUNGEON_GRID_W 8
#macro DUNGEON_W (256 * DUNGEON_GRID_W)
#macro SECTION_INDEX (CURRENT_ROOM.template_class == ROOM_TEMPLATE_CLASS.MAIN_UPPER ? CURRENT_ROOM.Section_ID : 0)

enum DUNGEON_CLASS {
  CASTLE, // No crystals, no warps
  CASTLE_BASEMENT, // No crystals, no warps
  CASTLE_JAILS, // No crystals, no warps
  CATACOMBS_SEWERS, // Catacombs, Sewers, crystals, no warps
  BOSSES_RUINS, // Crystals, warps
  AGHANIM, // Crystals, warps
  SPECIAL // Village, start, etc
}
#macro DUNGEON_CLASSES 7

#macro TILE_LAYERS 15
enum TILE_LAYER {
  LAVA,
  PIT,
  FLOOR_LOWER,
  FLOOR_FRINGE_LOWER,
  WATER_LOWER,
  WALLS_LOWER,
  DECOR_LOWER,
  FLOOR_UPPER,
  FLOOR_FRINGE_UPPER,
  WATER_UPPER,
  STAIR_MONUMENTS,
  STAIR_MONUMENTS_DECOR,
  WALLS_UPPER,
  DECOR_UPPER,
  HIGHER,
  HIGHEST,
  CEILING
}

#macro DUNGEON_LEVELS 14
enum DUNGEON_LEVEL {
  START,
  CASTLE,
  CASTLE_BASEMENT,
  CASTLE_JAILS,
  CATACOMBS,
  SEWERS,
  VILLAGE,
  LANMOLAS_LAIR,
  RUINS,
  WATER_TEMPLE,
  MINES,
  MOLDORMS_LAIR,
  AGHANIM1,
  AGHANIM2
}

enum ROOM_SIZE {
  _1X1,
  _1X2,
  _2X1,
  _2X2
}

global.level = 0;

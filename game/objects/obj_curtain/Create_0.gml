/// @description obj_curtain Create Event - Curtain that can hide a door

// Curtains should only be on upper levels
floor_level = UPPER;

sprite_index = asset_get_index("spr_curtain_" + string_lower(Location));

switch (global.level.Index) {
  case DUNGEON_LEVEL.CASTLE:
    level_index = 0;
    break;
  case DUNGEON_LEVEL.CASTLE_JAILS:
    level_index = 1;
    break;
  case DUNGEON_LEVEL.SEWERS:
    beam_tile_x = 121;
    level_index = 2;
    break;
  case DUNGEON_LEVEL.RUINS:
    beam_tile_x = 125;
    level_index = 3;
    break;
}

image_index = level_index;

revealed = false;
revealed_done = false;

with (door_inst) {
  curtain_inst = other;
  Status = DOOR_STATUS.CURTAIN;
}

// Feather disable GM2064

enum DECOR_TYPE {
  MURAL,
  LARGE_MURAL,
  COLUMN,
  CURTAIN,
  LIGHTING,
  CRACKS
}

enum WALL_SEGMENT_STATUS {
  INVALID,
  VALID,
  VALID_NO_COLUMN,
  VALID_MURAL_ONLY
}

global.decor_tile_w[DECOR_TYPE.MURAL] = 4;
global.decor_tile_w[DECOR_TYPE.LARGE_MURAL] = 8;
global.decor_tile_w[DECOR_TYPE.COLUMN] = 2;
global.decor_tile_w[DECOR_TYPE.CURTAIN] = 4;
global.decor_tile_w[DECOR_TYPE.LIGHTING] = 4;

global.room_lights_on = 0;
global.room_lights_on_max = 0;
global.replaced_mural_with_light = false;

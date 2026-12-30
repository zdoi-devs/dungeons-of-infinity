enum KINSTONE_STATE {
  IDLE,
  DB_STARTED,
  FUSE,
  FUSE_MERGE,
  TREASURE_DROP,
  TREASURE_POOF,
  FUSE_DONE,
  TREASURE_LIGHT
}

enum KINSTONE_COLOR {
  GREEN,
  BLUE,
  RED,
  GOLD
}
global.kinstone_color_names[KINSTONE_COLOR.GREEN] = "Green";
global.kinstone_color_names[KINSTONE_COLOR.BLUE] = "Blue";
global.kinstone_color_names[KINSTONE_COLOR.RED] = "Red";
global.kinstone_color_names[KINSTONE_COLOR.GOLD] = "Gold";

global.kinstone_sign_text = "Bring me the other half of this kinstone piece and I shall grant you a reward.";

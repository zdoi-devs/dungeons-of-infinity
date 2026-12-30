enum STAT {
  GAMES_PLAYED,
  GAMES_WON,
  DEATHS,
  MONSTERS,
  RUPEES,
  TREASURES,
  BEST_TIME,
  PERSONAL_BEST_SPLITS,
  BEST_SEGMENTS
}
global.stat_count = 9;

// Split times of a complete run: one for each level after the start
#macro SPLIT_COUNT 13

enum PREF {
  SFX,
  MUSIC,
  HUD,
  CRT,
  ITEM_MSG,
  UNUSED1, // Leave space for future prefs
  UNUSED2,
  UNUSED3
}
global.pref_count = 8;

global.max_users = 5;
global.user_index = 0;

global.stats_to_add = array_create(global.stat_count);

enum CURSE_EFFECTS {
  RUPEES_NO_VALUE,
  MAGIC_NO_VALUE,
  HEALTH_NO_VALUE,
  HEARTS_REDUCE_HEALTH,
  MAGIC_USES_DOUBLE,
  HEALTH_DRAIN,
  SHOPS_NO_SELL,
  SHOPS_MAX_PRICE,
  PENDANTS_NO_WORK,
  ATTACK_REDUCED,
  DEFENSE_REDUCED,
  MAP_NOT_VISIBLE,
  TOUGH_ENEMIES
}
#macro ENUM_COUNT_CURSE_EFFECTS 13

enum CURSE_TASKS {
  KILL,
  TREASURES,
  BUY,
  COLLECT
}
#macro ENUM_COUNT_CURSE_TASKS 4

#macro CURSE_ATT_DEF_REDUCTION 3

global.curse_effect_str_array = [
  "Collected rupees are\\worth nothing.",
  "Items that replenish\\magic won't work.",
  "Items that replenish\\health won't work.",
  "Picking up hearts reduce\\your health.",
  "Items that use magic use\\twice as much.",
  "Your health keeps draining\\down to 2 hearts.",
  "Shops refuse to sell you\\anything.",
  "Shops will only sell at\\the highest prices.",
  "Pendants no longer\\work.",
  "Attack points are\\reduced by " + string(CURSE_ATT_DEF_REDUCTION) + ".",
  "Defense points are\\reduced by " + string(CURSE_ATT_DEF_REDUCTION) + ".",
  "The map is hidden.",
  "Enemies are tougher."
];

global.cursed = false;

global.curse_effect = 0;
global.curse_effect_str = "";

global.curse_task = 0;
global.curse_task_str = "";
global.curse_task_item = -1;
global.curse_task_count = 0;

global.curse_health_drain_delay = 420;

global.curse_last_effect = -1;
global.curse_last_task = -1;
global.curse_last_task_item = -1;

// Special case where if you need to open treasures and you open the last one, and the effect is health items or rupees don't work, and it's a heart piece or rupees, make this true so items get consumed.
// The order of events causes the items not to get consumed since item gets consumed first before the curse check.
// No other way to do this right now without recoding a bunch of stuff
global.curse_treasure_heart_piece = false;
global.curse_treasure_rupees = false;

// When getting a curse, set this to a random value which counts down each treasure opened. If this value is not 0 you can't get a curse. Thise is to prevent multiple curses in a row after being blocked
global.curse_limiter = 0;

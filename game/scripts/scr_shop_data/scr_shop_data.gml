#macro SHOP_KEEPER_IDS 23

#macro SHOP_PRICE_MAX_MULTIPLIER 2

enum SHOP_TYPES {
  VARIOUS,
  WEAPONS,
  FOODS,
  POTIONS,
  TREASURES,
  MAGIC,
  BOMBS
}

// Rows of the dialogue script that shop_create_dialogue() builds.
// The dialogue box always starts at row 0, so CHECK_CURSED has to stay first. Everything else can move freely,
// because rows only refer to each other by name.
enum SHOP_DIALOGUE {
  CHECK_CURSED,
  ASK_TO_BUY,
  CHECK_ALREADY_OWN,
  CHECK_DOWNGRADE,
  CHECK_MAX_HEARTS,
  CHECK_MAX_SLOTS,
  CHECK_COST,
  CURSED_SOUND,
  CURSED,
  ALREADY_OWN_SOUND,
  ALREADY_OWN,
  DOWNGRADE_SOUND,
  DOWNGRADE,
  MAX_HEARTS_SOUND,
  MAX_HEARTS,
  MAX_SLOTS_SOUND,
  MAX_SLOTS,
  TOO_EXPENSIVE_SOUND,
  TOO_EXPENSIVE,
  ITEM_INFO,
  END_NO_SALE,
  END_SALE,
  ROW_COUNT
}

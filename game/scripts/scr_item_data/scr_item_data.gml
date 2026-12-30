// Feather disable GM2064

enum ITEM_CLASS {
  ARROW_QUIVER,
  ARROWS,
  BAG_SLOT,
  BOOK,
  BOMB_BAG,
  BOMBS,
  BOOMERANG,
  BOW,
  CANE,
  CAPE, // 0-9
  COMPASS,
  CRYSTAL,
  FAIRY,
  FOOD,
  GEM,
  GEM_BAG,
  GLOVES,
  HEART,
  HEART_PIECE,
  HOOKSHOT, // 10-19
  KEY,
  MASTER_KEY,
  SPECIAL_KEY,
  KINSTONE,
  LAMP,
  LETTER,
  MAGIC,
  MAGIC_LARGE,
  MAP,
  MEDALLION, // 20-29
  MIRROR,
  MOON_PEARL,
  MUSHROOM,
  ORB,
  PENDANT,
  POP,
  POTION,
  POWDER,
  RING,
  ROD, // 30-39
  RUPEE,
  SHIELD,
  STAR,
  STOPWATCH,
  SWORD,
  TREASURE,
  TUNIC,
  WISH_STONE,
  COUPON,
  FOOD_BAG, // 40-49
  PENDANT_BAG
} // 50+

#macro ITEM_CLASSES 51

// Item Types
// Pickup: (hearts, rupees, star, etc)
// Inventory_Boolean:(Compass, Map, MoonPearl..)
// Inventory_Upgradeable:(Sword, Tunic, Gloves..)
enum ITEM_TYPE {
  PICKUP,
  INV_BOOL,
  INV_UPG,
  INV_STK,
  INV_CHRG,
  INV_NO_STK
}

enum ITEM_FROM {
  POT,
  POT_SIMPLE,
  TREASURE,
  LARGE_TREASURE,
  SHOP,
  KINSTONE_GREEN,
  KINSTONE_BLUE,
  KINSTONE_RED,
  KINSTONE_GOLD,
  WEAPON_STORE,
  TREASURE_STORE,
  MAGIC_STORE,
  FOOD_STORE,
  WISH_POND,
  TREASURE_RUPEES,
  ENEMY,
  ENEMY_TINY,
  ENEMY_SMALL,
  ENEMY_MEDIUM,
  ENEMY_LARGE,
  INVENTORY,
  ZORA,
  RUPEE_CANE,
  ANYWHERE
}

enum ITEM_SPAWN_TYPE {
  NONE,
  DROP_SHORT,
  DROP_HIGH,
  DROP_VERY_HIGH,
  DROP_SCATTER,
  DROP_SKY,
  DROP_INVENTORY,
  DROP_TREASURE,
  DROP_ZORA,
  FLOAT,
  APPEAR
}

#macro RANDOM_ITEM -99

global.font_item_values = font_add_sprite_ext(spr_font_item_values, "0123456789O-+", true, 0);

// Stores shop and dropped items that exist in the current dungeon level that can't have duplicates.
// Example, if a shop has a level 3 sword, or there's a dropped map somewhere, then those items should be in this list and shouldn't be picked for opened treasures
// Clear this list at the beginning of each level init
global.non_duplicatable_items_that_exist = ds_grid_create(2, 0);

#macro ITEM_DROP_DIST 20
global.item_drop_pos_table = [[-ITEM_DROP_DIST, 0], [ITEM_DROP_DIST, 0], [0, -ITEM_DROP_DIST], [-ITEM_DROP_DIST, ITEM_DROP_DIST], [ITEM_DROP_DIST, ITEM_DROP_DIST], [-ITEM_DROP_DIST, -ITEM_DROP_DIST], [ITEM_DROP_DIST, -ITEM_DROP_DIST], [0, ITEM_DROP_DIST]];

/// @function item_data_init(_item_class, _item_type, _can_equip, _can_use, _can_drop, _limit_min, _limit_start)
/// @desc Adds one item class to global.item_data.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Enum.ITEM_TYPE} _item_type How the item is stored
/// @param {Bool} _can_equip True if it can be equipped
/// @param {Bool} _can_use True if it can be used from the inventory
/// @param {Bool} _can_drop True if it can be dropped
/// @param {Real} _limit_min Lowest number of small treasures between two of this item
/// @param {Real} _limit_start Number of small treasures before the first one can appear
function item_data_init(_item_class, _item_type, _can_equip, _can_use, _can_drop, _limit_min, _limit_start) {
  global.item_data[_item_class] = {};

  global.item_data[_item_class][$ "Type"] = _item_type;
  global.item_data[_item_class][$ "CanEquip"] = (_can_equip == 0 ? false : true); // If item can be equiped from the inventory (hookshot, potion, etc)
  global.item_data[_item_class][$ "CanUse"] = (_can_use == 0 ? false : true); // If item can be used from the inventory(potion, food, etc).
  global.item_data[_item_class][$ "CanDrop"] = (_can_drop == 0 ? false : true); // If item can be dropped from the inventory(bags can't, etc)

  // The Limiter variables prevent certain items from appearing in treasures. Once one of those items
  // Get collected, the corresponding variable has a number added, let's say 10.
  // Every treasure that is collected these get counted down by 1.
  // If the item that is picked is at 0, then it's allowed. If not, then don't pick that item.
  // This prevents, let's say, a pendant being collected in a treasure right after getting another one.
  global.item_data[_item_class][$ "LimitMin"] = _limit_min; // The min amount of limitcount. Some items need more than others
  global.item_data[_item_class][$ "LimitStart"] = _limit_start; // The min amount of limitcount. Some items need more than others
  global.item_data[_item_class][$ "LimitCount"] = treasure_limiter_new_limit_count(_limit_start);
}

/// @function items_init_data()
/// @desc Fills the item tables: what every item can do, and which items each source can give.
function items_init_data() {
  //  Type				Can	Can	Can	Lmt	Lmt
  //						Eqp	Use	Drp	Min	St
  item_data_init(ITEM_CLASS.ARROW_QUIVER, ITEM_TYPE.INV_BOOL, 0, 0, 0, 0, 7);
  item_data_init(ITEM_CLASS.BOMB_BAG,     ITEM_TYPE.INV_BOOL, 1, 0, 0, 0, 7);
  item_data_init(ITEM_CLASS.FOOD_BAG,     ITEM_TYPE.INV_BOOL, 0, 0, 0, 0, 7);
  item_data_init(ITEM_CLASS.PENDANT_BAG,  ITEM_TYPE.INV_BOOL, 0, 0, 0, 0, 7);
  item_data_init(ITEM_CLASS.GEM_BAG,      ITEM_TYPE.INV_BOOL, 0, 0, 0, 0, 7);

  item_data_init(ITEM_CLASS.ARROWS,      ITEM_TYPE.INV_STK,    0, 0, 1, 5, 0);
  item_data_init(ITEM_CLASS.BAG_SLOT,    ITEM_TYPE.PICKUP,     0, 0, 0, 6, 3);
  item_data_init(ITEM_CLASS.BOMBS,       ITEM_TYPE.INV_STK,    1, 1, 1, 5, 0);
  item_data_init(ITEM_CLASS.BOOMERANG,   ITEM_TYPE.INV_BOOL,   1, 0, 1, 0, 0);
  item_data_init(ITEM_CLASS.BOW,         ITEM_TYPE.INV_UPG,    1, 0, 1, 8, 5);
  item_data_init(ITEM_CLASS.CANE,        ITEM_TYPE.INV_CHRG,   1, 0, 1, 8, 6); // Not used anymore, but keeping it there and all code relating to cane in case it gets added in the future
  item_data_init(ITEM_CLASS.CAPE,        ITEM_TYPE.INV_BOOL,   1, 1, 1, 0, 8);
  item_data_init(ITEM_CLASS.COMPASS,     ITEM_TYPE.INV_BOOL,   0, 0, 1, 4, 0);
  item_data_init(ITEM_CLASS.COUPON,      ITEM_TYPE.INV_STK,    1, 0, 1, 6, 2);
  item_data_init(ITEM_CLASS.CRYSTAL,     ITEM_TYPE.INV_BOOL,   0, 0, 0, 0, 0);
  item_data_init(ITEM_CLASS.FAIRY,       ITEM_TYPE.PICKUP,     0, 0, 0, 0, 0);
  item_data_init(ITEM_CLASS.FOOD,        ITEM_TYPE.INV_STK,    1, 1, 1, 4, 0);
  item_data_init(ITEM_CLASS.GEM,         ITEM_TYPE.INV_STK,    1, 1, 1, 4, 0);
  item_data_init(ITEM_CLASS.GLOVES,      ITEM_TYPE.INV_UPG,    0, 0, 0, 7, 5);
  item_data_init(ITEM_CLASS.HEART,       ITEM_TYPE.PICKUP,     0, 0, 0, 0, 0);
  item_data_init(ITEM_CLASS.HEART_PIECE, ITEM_TYPE.PICKUP,     0, 0, 0, 6, 3);
  item_data_init(ITEM_CLASS.HOOKSHOT,    ITEM_TYPE.INV_BOOL,   1, 0, 1, 0, 0);
  item_data_init(ITEM_CLASS.KEY,         ITEM_TYPE.PICKUP,     0, 0, 0, 0, 0);
  item_data_init(ITEM_CLASS.MASTER_KEY,  ITEM_TYPE.INV_BOOL,   0, 0, 1, 0, 0);
  item_data_init(ITEM_CLASS.KINSTONE,    ITEM_TYPE.INV_STK,    0, 0, 1, 4, 0);
  item_data_init(ITEM_CLASS.LAMP,        ITEM_TYPE.INV_UPG,    0, 0, 1, 8, 8);
  item_data_init(ITEM_CLASS.MAGIC,       ITEM_TYPE.PICKUP,     0, 0, 0, 0, 0);
  item_data_init(ITEM_CLASS.MAGIC_LARGE, ITEM_TYPE.INV_STK,    1, 1, 1, 6, 0);
  item_data_init(ITEM_CLASS.MAP,         ITEM_TYPE.INV_BOOL,   0, 0, 1, 4, 0);
  item_data_init(ITEM_CLASS.MOON_PEARL,  ITEM_TYPE.INV_BOOL,   0, 0, 1, 0, 0);
  item_data_init(ITEM_CLASS.ORB,         ITEM_TYPE.INV_STK,    1, 1, 1, 5, 0);
  item_data_init(ITEM_CLASS.PENDANT,     ITEM_TYPE.INV_BOOL,   0, 0, 1, 7, 6);
  item_data_init(ITEM_CLASS.POTION,      ITEM_TYPE.INV_NO_STK, 1, 1, 1, 6, 2);
  item_data_init(ITEM_CLASS.POP,         ITEM_TYPE.INV_STK,    1, 1, 1, 6, 0);
  item_data_init(ITEM_CLASS.RING,        ITEM_TYPE.INV_BOOL,   1, 1, 1, 7, 6);
  item_data_init(ITEM_CLASS.ROD,         ITEM_TYPE.INV_CHRG,   1, 0, 1, 7, 6);
  item_data_init(ITEM_CLASS.RUPEE,       ITEM_TYPE.PICKUP,     0, 0, 0, 1, 0);
  item_data_init(ITEM_CLASS.SHIELD,      ITEM_TYPE.INV_UPG,    0, 0, 0, 7, 4);
  item_data_init(ITEM_CLASS.STOPWATCH,   ITEM_TYPE.PICKUP,     0, 0, 0, 0, 0);
  item_data_init(ITEM_CLASS.STAR,        ITEM_TYPE.PICKUP,     0, 0, 1, 0, 0);
  item_data_init(ITEM_CLASS.SWORD,       ITEM_TYPE.INV_UPG,    0, 0, 0, 7, 4);
  item_data_init(ITEM_CLASS.TREASURE,    ITEM_TYPE.INV_NO_STK, 0, 0, 1, 0, 0);
  item_data_init(ITEM_CLASS.TUNIC,       ITEM_TYPE.INV_UPG,    0, 0, 0, 7, 4);

  // Village items
  item_data_init(ITEM_CLASS.BOOK,        ITEM_TYPE.INV_BOOL, 0, 0, 1, 0, 0);
  item_data_init(ITEM_CLASS.SPECIAL_KEY, ITEM_TYPE.INV_BOOL, 0, 0, 1, 0, 0);
  item_data_init(ITEM_CLASS.LETTER,      ITEM_TYPE.INV_BOOL, 0, 0, 1, 0, 0);
  item_data_init(ITEM_CLASS.MEDALLION,   ITEM_TYPE.INV_BOOL, 1, 1, 1, 0, 0);
  item_data_init(ITEM_CLASS.MIRROR,      ITEM_TYPE.INV_BOOL, 0, 0, 1, 0, 0);
  item_data_init(ITEM_CLASS.MUSHROOM,    ITEM_TYPE.INV_BOOL, 0, 0, 1, 0, 0);
  item_data_init(ITEM_CLASS.POWDER,      ITEM_TYPE.INV_BOOL, 1, 0, 1, 0, 0);
  item_data_init(ITEM_CLASS.WISH_STONE,  ITEM_TYPE.INV_STK,  1, 1, 1, 0, 0);

  global.possible_item_lists = [];

  #region ItemFrom.Pot

  global.possible_item_lists[ITEM_FROM.POT] = ds_list_create();

  repeat (49) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT], ITEM_CLASS.RUPEE);
  }
  repeat (29) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT], ITEM_CLASS.HEART);
  }
  repeat (26) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT], ITEM_CLASS.MAGIC);
  }
  repeat (5) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT], ITEM_CLASS.BOMBS);
  }
  repeat (5) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT], ITEM_CLASS.ARROWS);
  }
  repeat (4) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT], ITEM_CLASS.GEM);
  }
  repeat (4) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT], ITEM_CLASS.STOPWATCH);
  }
  repeat (3) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT], ITEM_CLASS.FOOD);
  }
  repeat (3) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT], ITEM_CLASS.FAIRY);
  }
  repeat (3) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT], ITEM_CLASS.ORB);
  }
  repeat (2) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT], ITEM_CLASS.KINSTONE);
  }
  repeat (2) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT], ITEM_CLASS.POP);
  }
  repeat (1) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT], ITEM_CLASS.COUPON);
  }
  repeat (1) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT], ITEM_CLASS.MAGIC_LARGE);
  }

  #endregion

  #region ItemFrom.PotSimple:
  global.possible_item_lists[ITEM_FROM.POT_SIMPLE] = ds_list_create();

  repeat (10) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT_SIMPLE], ITEM_CLASS.RUPEE);
  }
  repeat (5) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT_SIMPLE], ITEM_CLASS.HEART);
  }
  repeat (4) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT_SIMPLE], ITEM_CLASS.MAGIC);
  }
  repeat (2) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT_SIMPLE], ITEM_CLASS.BOMBS);
  }
  repeat (2) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.POT_SIMPLE], ITEM_CLASS.ARROWS);
  }

  #endregion

  #region ItemFrom.Treasure:
  global.possible_item_lists[ITEM_FROM.TREASURE] = ds_list_create();

  repeat (39) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.RUPEE);
  }
  repeat (4) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.MAP);
  }
  repeat (4) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.COMPASS);
  }
  repeat (3) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.GEM);
  }
  repeat (3) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.KINSTONE);
  }
  repeat (3) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.MAGIC_LARGE);
  }
  repeat (3) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.FOOD);
  }
  repeat (3) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.POP);
  }
  repeat (3) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.ORB);
  }
  repeat (3) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.POTION);
  }
  repeat (3) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.ARROWS);
  }
  repeat (3) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.BOMBS);
  }
  repeat (3) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.COUPON);
  }
  repeat (2) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.BAG_SLOT);
  }
  repeat (2) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.HEART_PIECE);
  }
  repeat (1) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.BOW);
  }
  repeat (1) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.RING);
  }
  repeat (1) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.ROD);
  }
  repeat (1) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.SHIELD);
  }
  repeat (1) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.SWORD);
  }
  repeat (1) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.TUNIC);
  }
  repeat (1) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.GLOVES);
  }
  repeat (1) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.ARROW_QUIVER);
  }
  repeat (1) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.BOMB_BAG);
  }
  repeat (1) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.GEM_BAG);
  }
  repeat (1) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.FOOD_BAG);
  }
  repeat (1) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.PENDANT_BAG);
  }
  repeat (1) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.LAMP);
  }
  repeat (1) {
    ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE], ITEM_CLASS.CAPE);
  }

  #endregion

  #region ItemFrom.LargeTreasure:
  global.possible_item_lists[ITEM_FROM.LARGE_TREASURE] = ds_list_create();

  ds_list_add(global.possible_item_lists[ITEM_FROM.LARGE_TREASURE],
    ITEM_CLASS.BAG_SLOT,
    ITEM_CLASS.ARROW_QUIVER,
    ITEM_CLASS.BOMB_BAG,
    ITEM_CLASS.GEM_BAG,
    ITEM_CLASS.FOOD_BAG,
    ITEM_CLASS.PENDANT_BAG,
    ITEM_CLASS.BOOMERANG,
    ITEM_CLASS.BOW, ITEM_CLASS.BOW,
    ITEM_CLASS.CAPE,
    ITEM_CLASS.GLOVES, ITEM_CLASS.GLOVES,
    ITEM_CLASS.HOOKSHOT,
    ITEM_CLASS.LAMP, ITEM_CLASS.LAMP,
    ITEM_CLASS.PENDANT, ITEM_CLASS.PENDANT,
    ITEM_CLASS.RING, ITEM_CLASS.RING,
    ITEM_CLASS.ROD, ITEM_CLASS.ROD,
    ITEM_CLASS.SHIELD, ITEM_CLASS.SHIELD,
    ITEM_CLASS.SWORD, ITEM_CLASS.SWORD,
    ITEM_CLASS.TUNIC, ITEM_CLASS.TUNIC
  );

  #endregion

  #region ItemFrom.Shop:
  global.possible_item_lists[ITEM_FROM.SHOP] = ds_list_create();

  ds_list_add(global.possible_item_lists[ITEM_FROM.SHOP],
    ITEM_CLASS.ARROW_QUIVER, ITEM_CLASS.ARROW_QUIVER,
    ITEM_CLASS.BAG_SLOT, ITEM_CLASS.BAG_SLOT, ITEM_CLASS.BAG_SLOT,
    ITEM_CLASS.BOMB_BAG, ITEM_CLASS.BOMB_BAG,
    ITEM_CLASS.FOOD_BAG, ITEM_CLASS.FOOD_BAG,
    ITEM_CLASS.GEM_BAG, ITEM_CLASS.GEM_BAG,
    ITEM_CLASS.PENDANT_BAG, ITEM_CLASS.PENDANT_BAG,
    ITEM_CLASS.ARROWS, ITEM_CLASS.ARROWS, ITEM_CLASS.ARROWS,
    ITEM_CLASS.BOMBS, ITEM_CLASS.BOMBS, ITEM_CLASS.BOMBS,
    ITEM_CLASS.BOW, ITEM_CLASS.BOW, ITEM_CLASS.BOW, ITEM_CLASS.BOW,
    ITEM_CLASS.CAPE, ITEM_CLASS.CAPE,
    ITEM_CLASS.FOOD, ITEM_CLASS.FOOD, ITEM_CLASS.FOOD, ITEM_CLASS.FOOD, ITEM_CLASS.FOOD,
    ITEM_CLASS.GLOVES, ITEM_CLASS.GLOVES, ITEM_CLASS.GLOVES, ITEM_CLASS.GLOVES,
    ITEM_CLASS.HEART_PIECE, ITEM_CLASS.HEART_PIECE, ITEM_CLASS.HEART_PIECE, ITEM_CLASS.HEART_PIECE,
    ITEM_CLASS.KEY, ITEM_CLASS.KEY,
    ITEM_CLASS.LAMP, ITEM_CLASS.LAMP,
    ITEM_CLASS.MAGIC_LARGE, ITEM_CLASS.MAGIC_LARGE, ITEM_CLASS.MAGIC_LARGE,
    ITEM_CLASS.ORB, ITEM_CLASS.ORB, ITEM_CLASS.ORB, ITEM_CLASS.ORB,
    ITEM_CLASS.PENDANT, ITEM_CLASS.PENDANT, ITEM_CLASS.PENDANT, ITEM_CLASS.PENDANT,
    ITEM_CLASS.POTION, ITEM_CLASS.POTION, ITEM_CLASS.POTION, ITEM_CLASS.POTION,
    ITEM_CLASS.POP, ITEM_CLASS.POP, ITEM_CLASS.POP, ITEM_CLASS.POP,
    ITEM_CLASS.RING, ITEM_CLASS.RING, ITEM_CLASS.RING, ITEM_CLASS.RING,
    ITEM_CLASS.ROD, ITEM_CLASS.ROD, ITEM_CLASS.ROD, ITEM_CLASS.ROD,
    ITEM_CLASS.SHIELD, ITEM_CLASS.SHIELD, ITEM_CLASS.SHIELD, ITEM_CLASS.SHIELD,
    ITEM_CLASS.SWORD, ITEM_CLASS.SWORD, ITEM_CLASS.SWORD, ITEM_CLASS.SWORD,
    ITEM_CLASS.TREASURE, ITEM_CLASS.TREASURE, ITEM_CLASS.TREASURE, ITEM_CLASS.TREASURE,
    ITEM_CLASS.TUNIC, ITEM_CLASS.TUNIC, ITEM_CLASS.TUNIC, ITEM_CLASS.TUNIC
  );

  #endregion

  #region ItemFrom.KinstoneGreen:
  global.possible_item_lists[ITEM_FROM.KINSTONE_GREEN] = ds_list_create();

  ds_list_add(global.possible_item_lists[ITEM_FROM.KINSTONE_GREEN],
    ITEM_CLASS.ARROWS,
    ITEM_CLASS.BOMBS,
    ITEM_CLASS.FOOD,
    ITEM_CLASS.GEM,
    ITEM_CLASS.MAGIC_LARGE,
    ITEM_CLASS.ORB,
    ITEM_CLASS.POP,
    ITEM_CLASS.RUPEE, ITEM_CLASS.RUPEE
  );

  #endregion

  #region ItemFrom.KinstoneBlue:
  global.possible_item_lists[ITEM_FROM.KINSTONE_BLUE] = ds_list_create();

  ds_list_add(global.possible_item_lists[ITEM_FROM.KINSTONE_BLUE],
    ITEM_CLASS.ARROW_QUIVER,
    ITEM_CLASS.BAG_SLOT,
    ITEM_CLASS.BOMB_BAG,
    ITEM_CLASS.FOOD,
    ITEM_CLASS.HEART_PIECE,
    ITEM_CLASS.POTION,
    ITEM_CLASS.RUPEE, ITEM_CLASS.RUPEE
  );

  #endregion

  #region ItemFrom.KinstoneRed:
  global.possible_item_lists[ITEM_FROM.KINSTONE_RED] = ds_list_create();

  ds_list_add(global.possible_item_lists[ITEM_FROM.KINSTONE_RED],
    ITEM_CLASS.FOOD_BAG,
    ITEM_CLASS.PENDANT_BAG,
    ITEM_CLASS.BOW,
    ITEM_CLASS.LAMP,
    ITEM_CLASS.RING,
    ITEM_CLASS.ROD,
    ITEM_CLASS.RUPEE, ITEM_CLASS.RUPEE
  );

  #endregion

  #region ItemFrom.KinstoneGold:
  global.possible_item_lists[ITEM_FROM.KINSTONE_GOLD] = ds_list_create();

  ds_list_add(global.possible_item_lists[ITEM_FROM.KINSTONE_GOLD],
    ITEM_CLASS.CAPE,
    ITEM_CLASS.GEM_BAG,
    ITEM_CLASS.GLOVES,
    ITEM_CLASS.PENDANT,
    ITEM_CLASS.RUPEE, ITEM_CLASS.RUPEE,
    ITEM_CLASS.SHIELD,
    ITEM_CLASS.SWORD,
    ITEM_CLASS.TUNIC
  );

  #endregion

  #region ItemFrom.WeaponStore:
  global.possible_item_lists[ITEM_FROM.WEAPON_STORE] = ds_list_create();

  ds_list_add(global.possible_item_lists[ITEM_FROM.WEAPON_STORE],
    ITEM_CLASS.ARROWS,
    ITEM_CLASS.ARROW_QUIVER,
    ITEM_CLASS.BOMB_BAG,
    ITEM_CLASS.BOMBS,
    ITEM_CLASS.BOOMERANG,
    ITEM_CLASS.BOW, ITEM_CLASS.BOW, ITEM_CLASS.BOW, ITEM_CLASS.BOW,
    ITEM_CLASS.GLOVES, ITEM_CLASS.GLOVES, ITEM_CLASS.GLOVES,
    ITEM_CLASS.HOOKSHOT,
    ITEM_CLASS.SHIELD, ITEM_CLASS.SHIELD, ITEM_CLASS.SHIELD,
    ITEM_CLASS.SWORD, ITEM_CLASS.SWORD, ITEM_CLASS.SWORD, ITEM_CLASS.SWORD,
    ITEM_CLASS.TUNIC, ITEM_CLASS.TUNIC, ITEM_CLASS.TUNIC
  );

  #endregion

  #region ItemFrom.TreasureStore:
  global.possible_item_lists[ITEM_FROM.TREASURE_STORE] = ds_list_create();

  ds_list_add(global.possible_item_lists[ITEM_FROM.TREASURE_STORE],
    ITEM_CLASS.BAG_SLOT, ITEM_CLASS.BAG_SLOT, ITEM_CLASS.BAG_SLOT, ITEM_CLASS.BAG_SLOT, ITEM_CLASS.BAG_SLOT,
    ITEM_CLASS.GEM_BAG, ITEM_CLASS.GEM_BAG, ITEM_CLASS.GEM_BAG,
    ITEM_CLASS.HEART_PIECE, ITEM_CLASS.HEART_PIECE,
    ITEM_CLASS.MASTER_KEY, ITEM_CLASS.MASTER_KEY, ITEM_CLASS.MASTER_KEY,
    ITEM_CLASS.MOON_PEARL, ITEM_CLASS.MOON_PEARL, ITEM_CLASS.MOON_PEARL,
    ITEM_CLASS.LAMP, ITEM_CLASS.LAMP, ITEM_CLASS.LAMP, ITEM_CLASS.LAMP,
    ITEM_CLASS.ORB,
    ITEM_CLASS.KINSTONE, ITEM_CLASS.KINSTONE,
    ITEM_CLASS.TREASURE, ITEM_CLASS.TREASURE, ITEM_CLASS.TREASURE, ITEM_CLASS.TREASURE
  );

  #endregion

  #region ItemFrom.MagicStore:
  global.possible_item_lists[ITEM_FROM.MAGIC_STORE] = ds_list_create();

  ds_list_add(global.possible_item_lists[ITEM_FROM.MAGIC_STORE],
    ITEM_CLASS.CAPE, ITEM_CLASS.CAPE,
    ITEM_CLASS.PENDANT_BAG, ITEM_CLASS.PENDANT_BAG, ITEM_CLASS.PENDANT_BAG,
    ITEM_CLASS.ORB,
    ITEM_CLASS.PENDANT, ITEM_CLASS.PENDANT, ITEM_CLASS.PENDANT, ITEM_CLASS.PENDANT,
    ITEM_CLASS.RING, ITEM_CLASS.RING, ITEM_CLASS.RING,
    ITEM_CLASS.ROD, ITEM_CLASS.ROD, ITEM_CLASS.ROD, ITEM_CLASS.ROD
  );

  #endregion

  #region ItemFrom.FoodStore:
  global.possible_item_lists[ITEM_FROM.FOOD_STORE] = ds_list_create();

  ds_list_add(global.possible_item_lists[ITEM_FROM.FOOD_STORE],
    ITEM_CLASS.FOOD, ITEM_CLASS.FOOD, ITEM_CLASS.FOOD, ITEM_CLASS.FOOD, ITEM_CLASS.FOOD, ITEM_CLASS.FOOD, ITEM_CLASS.FOOD, ITEM_CLASS.FOOD, ITEM_CLASS.FOOD,
    ITEM_CLASS.FOOD_BAG, ITEM_CLASS.FOOD_BAG, ITEM_CLASS.FOOD_BAG,
    ITEM_CLASS.POTION
  );

  #endregion

  #region ItemFrom.WishPond:
  global.possible_item_lists[ITEM_FROM.WISH_POND] = ds_list_create();

  ds_list_add(global.possible_item_lists[ITEM_FROM.WISH_POND],
    ITEM_CLASS.ARROW_QUIVER,
    ITEM_CLASS.BAG_SLOT,
    ITEM_CLASS.BOMB_BAG,
    ITEM_CLASS.GEM_BAG,
    ITEM_CLASS.FOOD_BAG,
    ITEM_CLASS.PENDANT_BAG,
    ITEM_CLASS.BOW,
    ITEM_CLASS.BOOMERANG,
    ITEM_CLASS.CAPE,
    ITEM_CLASS.GLOVES,
    ITEM_CLASS.HOOKSHOT,
    ITEM_CLASS.LAMP,
    ITEM_CLASS.PENDANT,
    ITEM_CLASS.RING,
    ITEM_CLASS.ROD,
    ITEM_CLASS.SHIELD,
    ITEM_CLASS.SWORD,
    ITEM_CLASS.TUNIC
  );

  #endregion
}

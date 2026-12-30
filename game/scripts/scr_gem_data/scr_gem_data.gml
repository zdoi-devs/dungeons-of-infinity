enum GEM {
  QUARTZ,
  TOPAZ,
  TURQUOISE,
  CITRINE,
  AMETHYST,
  JADE,
  DIAMOND,
  RUBY,
  SAPPHIRE,
  OPAL
}
#macro GEM_COUNT 10

global.gem_names = [
  "item.gem.quartz", // Pink
  "item.gem.topaz", // Orange
  "item.gem.turquoise", // Cyan
  "item.gem.citrine", // Gold
  "item.gem.amethyst", // Purple
  "item.gem.jade", // Green
  "item.gem.diamond", // Silver
  "item.gem.ruby", // Red
  "item.gem.sapphire", // Blue
  "item.gem.opal" // Black
];

/// @function init_gem_prizes()
/// @desc Fills the table of prizes for each pair of gems thrown into the gem pond.
function init_gem_prizes() {
  // "Quartz",		0
  // "Topaz",		1
  // "Turquoise",  2
  // "Citrine",    3
  // "Amethyst",   4
  // "Jade",       5
  // "Diamond",	6
  // "Ruby",		7
  // "Sapphire",   8
  // "Opal"		9

  global.gem_prize[0][0] = { class: ITEM_CLASS.POP, Index: 0, Amount: 2 };

  global.gem_prize[1][0] = { class: ITEM_CLASS.FOOD, Index: 2, Amount: 2 };
  global.gem_prize[1][1] = { class: ITEM_CLASS.MAGIC_LARGE, Index: 0, Amount: 1 };

  global.gem_prize[2][0] = { class: ITEM_CLASS.POP,   Index: 0,       Amount: 3 };
  global.gem_prize[2][1] = { class: ITEM_CLASS.BOMBS, Index: 0,       Amount: 10 };
  global.gem_prize[2][2] = { class: ITEM_CLASS.ORB,   Index: ORB.ICE, Amount: 5 };

  global.gem_prize[3][0] = { class: ITEM_CLASS.FOOD,   Index: 4,        Amount: 2 };
  global.gem_prize[3][1] = { class: ITEM_CLASS.ARROWS, Index: 0,        Amount: 60 };
  global.gem_prize[3][2] = { class: ITEM_CLASS.RUPEE,  Index: 0,        Amount: 1 };
  global.gem_prize[3][3] = { class: ITEM_CLASS.ORB,    Index: ORB.FIRE, Amount: 5 };

  global.gem_prize[4][0] = { class: ITEM_CLASS.POTION, Index: POTION.ANTIDOTE, Amount: 1 };
  global.gem_prize[4][1] = { class: ITEM_CLASS.RUPEE,  Index: 0,               Amount: 1 };
  global.gem_prize[4][2] = { class: ITEM_CLASS.RUPEE,  Index: 0,               Amount: 1 };
  global.gem_prize[4][3] = { class: ITEM_CLASS.RUPEE,  Index: 0,               Amount: 1 };
  global.gem_prize[4][4] = { class: ITEM_CLASS.ORB,    Index: ORB.FAIRY,       Amount: 2 };

  global.gem_prize[5][0] = { class: ITEM_CLASS.POTION,      Index: POTION.MAGIC, Amount: 1 };
  global.gem_prize[5][1] = { class: ITEM_CLASS.MAGIC_LARGE, Index: 0,            Amount: 2 };
  global.gem_prize[5][2] = { class: ITEM_CLASS.RING,        Index: RING.BOMBS,   Amount: 1 };
  global.gem_prize[5][3] = { class: ITEM_CLASS.RING,        Index: RING.ARROWS,  Amount: 1 };
  global.gem_prize[5][4] = { class: ITEM_CLASS.RING,        Index: RING.HEALTH,  Amount: 1 };
  global.gem_prize[5][5] = { class: ITEM_CLASS.RING,        Index: RING.RUPEES,  Amount: 1 };

  global.gem_prize[6][0] = { class: ITEM_CLASS.POTION,       Index: POTION.MILK, Amount: 1 };
  global.gem_prize[6][1] = { class: ITEM_CLASS.BAG_SLOT,     Index: 0,           Amount: 1 };
  global.gem_prize[6][2] = { class: ITEM_CLASS.BOMB_BAG,     Index: 0,           Amount: 1 };
  global.gem_prize[6][3] = { class: ITEM_CLASS.ARROW_QUIVER, Index: 0,           Amount: 1 };
  global.gem_prize[6][4] = { class: ITEM_CLASS.FOOD_BAG,     Index: 0,           Amount: 1 };
  global.gem_prize[6][5] = { class: ITEM_CLASS.PENDANT_BAG,  Index: 0,           Amount: 1 };
  global.gem_prize[6][6] = { class: ITEM_CLASS.BOW,          Index: 0,           Amount: 1 };

  global.gem_prize[7][0] = { class: ITEM_CLASS.POTION,      Index: POTION.HEALTH, Amount: 1 };
  global.gem_prize[7][1] = { class: ITEM_CLASS.HEART_PIECE, Index: 0,             Amount: 1 };
  global.gem_prize[7][2] = { class: ITEM_CLASS.ROD,         Index: ROD.STONE,     Amount: global.max_rod_charge[ROD.STONE] };
  global.gem_prize[7][3] = { class: ITEM_CLASS.ROD,         Index: ROD.FIRE,      Amount: global.max_rod_charge[ROD.FIRE] };
  global.gem_prize[7][4] = { class: ITEM_CLASS.ROD,         Index: ROD.HEART,     Amount: global.max_rod_charge[ROD.HEART] };
  global.gem_prize[7][5] = { class: ITEM_CLASS.ROD,         Index: ROD.WEALTH,    Amount: global.max_rod_charge[ROD.WEALTH] };
  global.gem_prize[7][6] = { class: ITEM_CLASS.GEM_BAG,     Index: 0,             Amount: 1 };
  global.gem_prize[7][7] = { class: ITEM_CLASS.BOOMERANG,   Index: 0,             Amount: 1 };

  global.gem_prize[8][0] = { class: ITEM_CLASS.POTION,   Index: POTION.HEALTH_MAGIC, Amount: 1 };
  global.gem_prize[8][1] = { class: ITEM_CLASS.LAMP,     Index: 0,                   Amount: 1 };
  global.gem_prize[8][2] = { class: ITEM_CLASS.ROD,      Index: ROD.ICE,             Amount: global.max_rod_charge[ROD.ICE] };
  global.gem_prize[8][3] = { class: ITEM_CLASS.ROD,      Index: ROD.BOMB,            Amount: global.max_rod_charge[ROD.BOMB] };
  global.gem_prize[8][4] = { class: ITEM_CLASS.GLOVES,   Index: 0,                   Amount: 1 };
  global.gem_prize[8][5] = { class: ITEM_CLASS.TUNIC,    Index: 0,                   Amount: 1 };
  global.gem_prize[8][6] = { class: ITEM_CLASS.SHIELD,   Index: 0,                   Amount: 1 };
  global.gem_prize[8][7] = { class: ITEM_CLASS.CAPE,     Index: 0,                   Amount: 1 };
  global.gem_prize[8][8] = { class: ITEM_CLASS.HOOKSHOT, Index: 0,                   Amount: 1 };

  global.gem_prize[9][0] = { class: ITEM_CLASS.RUPEE,   Index: 0,                  Amount: 1 };
  global.gem_prize[9][1] = { class: ITEM_CLASS.PENDANT, Index: PENDANT.IMMUNITY,   Amount: 1 };
  global.gem_prize[9][2] = { class: ITEM_CLASS.PENDANT, Index: PENDANT.DIRECTION,  Amount: 1 };
  global.gem_prize[9][3] = { class: ITEM_CLASS.PENDANT, Index: PENDANT.SECRETS,    Amount: 1 };
  global.gem_prize[9][4] = { class: ITEM_CLASS.PENDANT, Index: PENDANT.WEALTH,     Amount: 1 };
  global.gem_prize[9][5] = { class: ITEM_CLASS.PENDANT, Index: PENDANT.MAGIC,      Amount: 1 };
  global.gem_prize[9][6] = { class: ITEM_CLASS.PENDANT, Index: PENDANT.REVIVAL,    Amount: 1 };
  global.gem_prize[9][7] = { class: ITEM_CLASS.PENDANT, Index: PENDANT.HEALTH,     Amount: 1 };
  global.gem_prize[9][8] = { class: ITEM_CLASS.PENDANT, Index: PENDANT.PROTECTION, Amount: 1 };
  global.gem_prize[9][9] = { class: ITEM_CLASS.SWORD,   Index: 0,                  Amount: 1 };
}

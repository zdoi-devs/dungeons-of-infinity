// Every cheat available in the cheats menu. Adding an entry here adds it to both the menu and to user saves.
// Entries with a Group go on a sub-page named after it, linked under the ungrouped cheats in the order groups first appear here.
// Entries with an Item are given to Link when a new game starts (Index defaults to the highest level for upgradeable items like
// swords, otherwise 0). The rest are handled in the game code by checking cheat_on(key).
global.cheat_list = [
  { key: "Cheat_Inf_Health", label: "Inf. HP" },
  { key: "Cheat_Inf_Magic", label: "Inf. Magic" },
  { key: "Cheat_Inf_Rupees", label: "Inf. Rupees" },
  { key: "Cheat_Inf_Arrows", label: "Inf. Arrows" },
  { key: "Cheat_Inf_Keys", label: "Inf. Keys" },
  { key: "Cheat_Inf_Bombs", label: "Inf. Bombs" },
  { key: "Cheat_Max_Tunic", label: "Max Tunic", item: ITEM_CLASS.TUNIC },
  { key: "Cheat_Max_Sword", label: "Max Sword", item: ITEM_CLASS.SWORD },
  { key: "Cheat_Max_Glove", label: "Max Glove", item: ITEM_CLASS.GLOVES },
  { key: "Cheat_Max_Shield", label: "Max Shield", item: ITEM_CLASS.SHIELD },
  { key: "Cheat_Equipment_PendOfHealth", label: "Pendant of Health", group: "Equipment Codes", item: ITEM_CLASS.PENDANT, Index: PENDANT.HEALTH },
  { key: "Cheat_Equipment_PendOfMagic", label: "Pendant of Magic", group: "Equipment Codes", item: ITEM_CLASS.PENDANT, Index: PENDANT.MAGIC },
  { key: "Cheat_Equipment_PendOfProtection", label: "Pendant of Protection", group: "Equipment Codes", item: ITEM_CLASS.PENDANT, Index: PENDANT.PROTECTION },
  { key: "Cheat_Equipment_PendOfRevival", label: "Pendant of Revival", group: "Equipment Codes", item: ITEM_CLASS.PENDANT, Index: PENDANT.REVIVAL },
  { key: "Cheat_Equipment_PendOfDirection", label: "Pendant of Direction", group: "Equipment Codes", item: ITEM_CLASS.PENDANT, Index: PENDANT.DIRECTION },
  { key: "Cheat_Equipment_PendOfSecrets", label: "Pendant of Secrets", group: "Equipment Codes", item: ITEM_CLASS.PENDANT, Index: PENDANT.SECRETS },
  { key: "Cheat_Equipment_PendOfImmunity", label: "Pendant of Immunity", group: "Equipment Codes", item: ITEM_CLASS.PENDANT, Index: PENDANT.IMMUNITY },
  { key: "Cheat_Equipment_PendOfWealth", label: "Pendant of Wealth", group: "Equipment Codes", item: ITEM_CLASS.PENDANT, Index: PENDANT.WEALTH },
  { key: "Cheat_Equipment_MoonPearl", label: "Moon Pearl", group: "Equipment Codes", item: ITEM_CLASS.MOON_PEARL },
  { key: "Cheat_Equipment_MasterKey", label: "Master Key", group: "Equipment Codes", item: ITEM_CLASS.MASTER_KEY },
  { key: "Cheat_Equipment_Quiver", label: "Quiver", group: "Equipment Codes", item: ITEM_CLASS.ARROW_QUIVER },
  { key: "Cheat_Equipment_OilLamp", label: "Oil Lamp", group: "Equipment Codes", item: ITEM_CLASS.LAMP },
  { key: "Cheat_Equipment_FoodBag", label: "Food Bag", group: "Equipment Codes", item: ITEM_CLASS.FOOD_BAG },
  { key: "Cheat_Equipment_BombBag", label: "Bomb Bag", group: "Equipment Codes", item: ITEM_CLASS.BOMB_BAG },
  { key: "Cheat_Equipment_PendantBag", label: "Pendant Bag", group: "Equipment Codes", item: ITEM_CLASS.PENDANT_BAG },
  { key: "Cheat_Equipment_TreasureBag", label: "Treasure Bag", group: "Equipment Codes", item: ITEM_CLASS.GEM_BAG }
];

#macro CHEAT_INF_RUPEES 9999

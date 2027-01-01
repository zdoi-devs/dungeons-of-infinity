// Every cheat available in the cheats menu. Adding an entry here adds it to both the menu and to user saves.
// Entries with a Group go on a sub-page named after it, linked under the ungrouped cheats in the order groups first appear here.
// Entries with an Item are given to Link when a new game starts (Index defaults to the highest level for upgradeable items like
// swords, otherwise 0). The rest are handled in the game code by checking cheat_on(key).
global.cheat_list = [
  { key: "Cheat_Inf_Health", label: "menu.cheats.inf_hp" },
  { key: "Cheat_Inf_Magic", label: "menu.cheats.inf_magic" },
  { key: "Cheat_Inf_Rupees", label: "menu.cheats.inf_rupees" },
  { key: "Cheat_Inf_Arrows", label: "menu.cheats.inf_arrows" },
  { key: "Cheat_Inf_Keys", label: "menu.cheats.inf_keys" },
  { key: "Cheat_Inf_Bombs", label: "menu.cheats.inf_bombs" },
  { key: "Cheat_Hookshot_Anything", label: "menu.cheats.hookshot_anything" },
  { key: "Cheat_Max_Tunic", label: "menu.cheats.max_tunic", item: ITEM_CLASS.TUNIC },
  { key: "Cheat_Max_Sword", label: "menu.cheats.max_sword", item: ITEM_CLASS.SWORD },
  { key: "Cheat_Max_Glove", label: "menu.cheats.max_glove", item: ITEM_CLASS.GLOVES },
  { key: "Cheat_Max_Shield", label: "menu.cheats.max_shield", item: ITEM_CLASS.SHIELD },
  { key: "Cheat_Equipment_PendOfHealth", label: "item.pendant.health", group: "menu.cheats.equipment_codes", item: ITEM_CLASS.PENDANT, Index: PENDANT.HEALTH },
  { key: "Cheat_Equipment_PendOfMagic", label: "item.pendant.magic", group: "menu.cheats.equipment_codes", item: ITEM_CLASS.PENDANT, Index: PENDANT.MAGIC },
  { key: "Cheat_Equipment_PendOfProtection", label: "item.pendant.protection", group: "menu.cheats.equipment_codes", item: ITEM_CLASS.PENDANT, Index: PENDANT.PROTECTION },
  { key: "Cheat_Equipment_PendOfRevival", label: "item.pendant.revival", group: "menu.cheats.equipment_codes", item: ITEM_CLASS.PENDANT, Index: PENDANT.REVIVAL },
  { key: "Cheat_Equipment_PendOfDirection", label: "item.pendant.direction", group: "menu.cheats.equipment_codes", item: ITEM_CLASS.PENDANT, Index: PENDANT.DIRECTION },
  { key: "Cheat_Equipment_PendOfSecrets", label: "item.pendant.secrets", group: "menu.cheats.equipment_codes", item: ITEM_CLASS.PENDANT, Index: PENDANT.SECRETS },
  { key: "Cheat_Equipment_PendOfImmunity", label: "item.pendant.immunity", group: "menu.cheats.equipment_codes", item: ITEM_CLASS.PENDANT, Index: PENDANT.IMMUNITY },
  { key: "Cheat_Equipment_PendOfWealth", label: "item.pendant.wealth", group: "menu.cheats.equipment_codes", item: ITEM_CLASS.PENDANT, Index: PENDANT.WEALTH },
  { key: "Cheat_Equipment_MoonPearl", label: "item.moon_pearl", group: "menu.cheats.equipment_codes", item: ITEM_CLASS.MOON_PEARL },
  { key: "Cheat_Equipment_MasterKey", label: "item.master_key", group: "menu.cheats.equipment_codes", item: ITEM_CLASS.MASTER_KEY },
  { key: "Cheat_Equipment_Quiver", label: "menu.cheats.quiver", group: "menu.cheats.equipment_codes", item: ITEM_CLASS.ARROW_QUIVER },
  { key: "Cheat_Equipment_OilLamp", label: "item.lamp.oil", group: "menu.cheats.equipment_codes", item: ITEM_CLASS.LAMP },
  { key: "Cheat_Equipment_FoodBag", label: "item.food_bag", group: "menu.cheats.equipment_codes", item: ITEM_CLASS.FOOD_BAG },
  { key: "Cheat_Equipment_BombBag", label: "item.bomb_bag", group: "menu.cheats.equipment_codes", item: ITEM_CLASS.BOMB_BAG },
  { key: "Cheat_Equipment_PendantBag", label: "item.pendant_bag", group: "menu.cheats.equipment_codes", item: ITEM_CLASS.PENDANT_BAG },
  { key: "Cheat_Equipment_TreasureBag", label: "item.treasure_bag", group: "menu.cheats.equipment_codes", item: ITEM_CLASS.GEM_BAG }
];

#macro CHEAT_INF_RUPEES 9999

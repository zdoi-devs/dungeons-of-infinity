enum STARTING_GEAR {
  NONE,
  RUPEES,
  INVENTORY,
  HEART,
  SHIELD,
  ROD,
  ORBS,
  ANTIDOTES
}

// Menu label and icon of each bonus item, keyed by STARTING_GEAR
global.gear_info = [];
global.gear_info[STARTING_GEAR.NONE]      = { label: "menu.gear.none", sprite: spr_empty_mask,       image: 0,               offset_x: 0,  offset_y: 0 };
global.gear_info[STARTING_GEAR.RUPEES]    = { label: "menu.gear.rupees", label_values: [STARTING_GEAR_RUPEES], sprite: spr_item_rupee,       image: 0,               offset_x: -1, offset_y: -3 };
global.gear_info[STARTING_GEAR.INVENTORY] = { label: "menu.gear.inventory", sprite: spr_item_bag_slot,    image: 0,               offset_x: 0,  offset_y: -1 };
global.gear_info[STARTING_GEAR.HEART]     = { label: "menu.gear.heart", sprite: spr_item_heart_piece, image: 0,               offset_x: 0,  offset_y: -2 };
global.gear_info[STARTING_GEAR.SHIELD]    = { label: "item.shield.wooden", sprite: spr_item_shield,      image: 0,               offset_x: 0,  offset_y: -2 };
global.gear_info[STARTING_GEAR.ROD]       = { label: "item.rod.stone", sprite: spr_item_rod,         image: 0,               offset_x: 0,  offset_y: -1 };
global.gear_info[STARTING_GEAR.ORBS]      = { label: "menu.gear.orbs", label_values: [STARTING_GEAR_ORBS], sprite: spr_item_orb,         image: ORB.FIRE,        offset_x: 0,  offset_y: -2 };
global.gear_info[STARTING_GEAR.ANTIDOTES] = { label: "menu.gear.antidotes", sprite: spr_item_potion,      image: POTION.ANTIDOTE, offset_x: 0,  offset_y: 0 };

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
global.gear_info[STARTING_GEAR.NONE]      = { label: "None",                                    sprite: spr_empty_mask,       image: 0,               offset_x: 0,  offset_y: 0 };
global.gear_info[STARTING_GEAR.RUPEES]    = { label: string(STARTING_GEAR_RUPEES) + " Rupees",  sprite: spr_item_rupee,       image: 0,               offset_x: -1, offset_y: -3 };
global.gear_info[STARTING_GEAR.INVENTORY] = { label: "+1 Inv Slot",                             sprite: spr_item_bag_slot,    image: 0,               offset_x: 0,  offset_y: -1 };
global.gear_info[STARTING_GEAR.HEART]     = { label: "+1 Health",                               sprite: spr_item_heart_piece, image: 0,               offset_x: 0,  offset_y: -2 };
global.gear_info[STARTING_GEAR.SHIELD]    = { label: "Wooden Shield",                           sprite: spr_item_shield,      image: 0,               offset_x: 0,  offset_y: -2 };
global.gear_info[STARTING_GEAR.ROD]       = { label: "Rod of Stone",                            sprite: spr_item_rod,         image: 0,               offset_x: 0,  offset_y: -1 };
global.gear_info[STARTING_GEAR.ORBS]      = { label: string(STARTING_GEAR_ORBS) + " Fire Orbs", sprite: spr_item_orb,         image: ORB.FIRE,        offset_x: 0,  offset_y: -2 };
global.gear_info[STARTING_GEAR.ANTIDOTES] = { label: "Antidote",                                sprite: spr_item_potion,      image: POTION.ANTIDOTE, offset_x: 0,  offset_y: 0 };

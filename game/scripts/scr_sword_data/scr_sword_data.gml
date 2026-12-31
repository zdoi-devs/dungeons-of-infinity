enum SWORDS {
  BASIC,
  STEEL,
  LONG,
  DRAGON,
  BLOOD,
  MASTER
}

#macro SWORD_CHARGE_READY 0.95

global.sword_name = ["item.sword.basic", "item.sword.steel", "item.sword.long", "item.sword.dragon", "item.sword.blood", "item.sword.master"];

global.sword_sound = [snd_sword1, snd_sword2, snd_sword3, snd_sword4, snd_sword5, snd_sword6];

// Steel:
// Long: Break pots
// Dragon: Shock resistance
// Blood: Destroy more enemy types
// Master: Sword beam

global.sword_collision_list = ds_list_create();

enum SOLDIER_HEAD {
  NORMAL,
  KNIGHT,
  WARRIOR,
  SKULL,
  PIG,
  PIG2,
  DRAGON,
  DEMON
}

enum SOLDIER_COLOR {
  BLUE,
  GREEN,
  RED,
  GREY,
  GOLD
}

enum SOLDIER_WEAPON {
  SWORD,
  SPEAR,
  FORK,
  STICK
}
global.soldier_weapon_str[SOLDIER_WEAPON.SWORD] = "sword";
global.soldier_weapon_str[SOLDIER_WEAPON.SPEAR] = "spear";
global.soldier_weapon_str[SOLDIER_WEAPON.FORK] = "fork";
global.soldier_weapon_str[SOLDIER_WEAPON.STICK] = "stick";

// Areas in which the weapon of a soldier hits with the "ALttP Hitbox" option, close to its tip: left and top edge, from
// the position of the weapon
#macro SOLDIER_WEAPON_HIT_BOX_SIZE 3
global.soldier_weapon_hit_boxes[DIR_UP] = [-3, -16];
global.soldier_weapon_hit_boxes[DIR_DOWN] = [-3, 0];
global.soldier_weapon_hit_boxes[DIR_LEFT] = [-16, -4];
global.soldier_weapon_hit_boxes[DIR_RIGHT] = [9, -4];

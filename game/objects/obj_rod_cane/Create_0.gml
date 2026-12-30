/// @description obj_rod_cane Create Event - Rod or cane in Link's hand

switch (Index) {
  case ROD.STONE:
    sprite_index = asset_get_index("spr_rod_stone_" + global.dir_str[facing]);
    break;
  case ROD.ICE:
    sprite_index = asset_get_index("spr_rod_ice_" + global.dir_str[facing]);
    break;
  case ROD.FIRE:
    sprite_index = asset_get_index("spr_rod_fire_" + global.dir_str[facing]);
    break;
  case ROD.BOMB:
    sprite_index = asset_get_index("spr_rod_bomb_" + global.dir_str[facing]);
    break;
  case ROD.HEART:
    sprite_index = asset_get_index("spr_rod_heart_" + global.dir_str[facing]);
    break;
  case ROD.WEALTH:
    sprite_index = asset_get_index("spr_rod_wealth_" + global.dir_str[facing]);
    break;
}

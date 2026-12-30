/// @function reset_unused_shop_keeper_list()
/// @desc Refills and shuffles the list of shop keepers that have not appeared yet.
function reset_unused_shop_keeper_list() {
  ds_list_clear(global.unused_shop_keepers);
  for (var i = 0; i < SHOP_KEEPER_IDS; i++) {
    ds_list_add(global.unused_shop_keepers, i);
  }
  ds_list_shuffle(global.unused_shop_keepers);
}

/// @function get_shop_type(_str)
/// @desc Converts the shop name used by room templates to a shop type.
/// @param {String} _str Name of the shop type
/// @return {Enum.SHOP_TYPES} The type
function get_shop_type(_str) {
  switch (_str) {
    case "Various":
      return SHOP_TYPES.VARIOUS;
    case "Weapons":
      return SHOP_TYPES.WEAPONS;
    case "Potions":
      return SHOP_TYPES.POTIONS;
    case "Foods":
      return SHOP_TYPES.FOODS;
    case "Treasures":
      return SHOP_TYPES.TREASURES;
    case "Magic":
      return SHOP_TYPES.MAGIC;
    case "Bombs":
      return SHOP_TYPES.BOMBS;
  }

  return SHOP_TYPES.VARIOUS;
}

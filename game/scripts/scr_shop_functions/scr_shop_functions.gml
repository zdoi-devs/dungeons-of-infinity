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

/// @function shop_dialogue_item_name()
/// @desc Returns the name and price of the item Link is looking at.
/// @return {String} The text
function shop_dialogue_item_name() {
  var _item = obj_link.shop_item_look;
  return text_get("shop.item_price", [item_name(_item.class, _item.Index, _item.Amount), _item.price_modified]);
}

/// @function shop_dialogue_item_info()
/// @desc Returns the description of the item Link is looking at.
/// @return {String} The text
function shop_dialogue_item_info() {
  return item_info(obj_link.shop_item_look.class, obj_link.shop_item_look.Index);
}

/// @function shop_dialogue_is_cursed()
/// @desc Checks whether a curse stops the shop from selling.
/// @return {Bool} True if it does
function shop_dialogue_is_cursed() {
  return curse_check(CURSE_EFFECTS.SHOPS_NO_SELL);
}

/// @function shop_dialogue_is_already_owned()
/// @desc Checks whether Link already owns the item he is looking at.
/// @return {Bool} True if he does
function shop_dialogue_is_already_owned() {
  var _item_class = obj_link.shop_item_look.class;
  var _item_index = obj_link.shop_item_look.Index;

  switch (global.item_data[_item_class].Type) {
    case ITEM_TYPE.INV_UPG:
      // Upgrades have one current variant instead of a list of owned ones
      return _item_index == global.inventory.ItemData[_item_class].Index;
    case ITEM_TYPE.INV_BOOL:
    case ITEM_TYPE.INV_CHRG:
      return global.inventory.ItemData[_item_class].Owns[_item_index];
  }

  return false;
}

/// @function shop_dialogue_is_downgrade()
/// @desc Checks whether the item Link is looking at is worse than the one he has.
/// @return {Bool} True if it is
function shop_dialogue_is_downgrade() {
  var _item_class = obj_link.shop_item_look.class;
  var _item_index = obj_link.shop_item_look.Index;

  return global.item_data[_item_class].Type == ITEM_TYPE.INV_UPG && _item_index < global.inventory.ItemData[_item_class].Index;
}

/// @function shop_dialogue_has_max_hearts()
/// @desc Checks whether the item is a heart container Link has no room for.
/// @return {Bool} True if he cannot buy it
function shop_dialogue_has_max_hearts() {
  if (obj_link.shop_item_look.class != ITEM_CLASS.HEART_PIECE)
    return false;

  return global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount >= CHALLENGE_MAX_HEARTS;
}

/// @function shop_dialogue_has_max_slots()
/// @desc Checks whether the item is an inventory slot and all are unlocked.
/// @return {Bool} True if he cannot buy it
function shop_dialogue_has_max_slots() {
  if (obj_link.shop_item_look.class != ITEM_CLASS.BAG_SLOT)
    return false;

  return inventory_find_locked_slot() == -1;
}

/// @function shop_dialogue_is_too_expensive()
/// @desc Checks whether Link cannot afford the item he is looking at.
/// @return {Bool} True if he cannot
function shop_dialogue_is_too_expensive() {
  return global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount < obj_link.shop_item_look.price_modified;
}

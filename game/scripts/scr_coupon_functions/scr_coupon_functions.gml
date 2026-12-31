/// @function coupon_pick_index(_item_from)
/// @desc Picks which coupon an item drop holds.
/// @param {Enum.ITEM_FROM} _item_from Where the item comes from (pot, enemy size, treasure, shop...)
/// @return {Enum.COUPON} The coupon
function coupon_pick_index(_item_from) {
  switch (_item_from) {
    case ITEM_FROM.TREASURE:
      return choose(COUPON.SILVER, COUPON.SILVER,
        COUPON.GREEN, COUPON.GREEN,
        COUPON.RED, COUPON.RED,
        COUPON.GOLD);

    case ITEM_FROM.POT:
    case ITEM_FROM.ENEMY_TINY:
    case ITEM_FROM.ENEMY_SMALL:
    case ITEM_FROM.ENEMY_MEDIUM:
      return choose(COUPON.BLUE, COUPON.BLUE, COUPON.BLUE,
        COUPON.SILVER,
        COUPON.PINK);

    case ITEM_FROM.ENEMY_LARGE:
      return choose(COUPON.BLUE, COUPON.BLUE, COUPON.BLUE, COUPON.BLUE,
        COUPON.SILVER, COUPON.SILVER, COUPON.SILVER, COUPON.SILVER, COUPON.SILVER, COUPON.SILVER,
        COUPON.GOLD,
        COUPON.GREEN, COUPON.GREEN,
        COUPON.RED, COUPON.RED,
        COUPON.PINK, COUPON.PINK);
  }

  return choose(COUPON.BLUE, COUPON.BLUE, COUPON.SILVER);
}

/// @function coupon_new_price(_price, _shop_item_class, _shop_item_index)
/// @desc Applies the equipped coupon to a shop price.
/// @param {Real} _price Price before the coupon
/// @param {Enum.ITEM_CLASS} _shop_item_class Class of the item for sale
/// @param {Real} _shop_item_index Variant of the item for sale
/// @return {Real} The new price
function coupon_new_price(_price, _shop_item_class, _shop_item_index) {
  if (INVENTORY_NO_ITEM_IS_EQUIPED)
    return _price;

  if (INVENTORY_EQUIPED_ITEM.ItemClass != ITEM_CLASS.COUPON)
    return _price;

  var _new_price = _price;

  var _coupon_index = INVENTORY_EQUIPED_ITEM.ItemIndex;
  var _apply_coupon = false;

  switch (_coupon_index) {
    case COUPON.BLUE:
    case COUPON.SILVER:
    case COUPON.GOLD:
      _apply_coupon = true;
      break;

    case COUPON.GREEN:

      switch (_shop_item_class) {
        case ITEM_CLASS.MAGIC_LARGE:
          _apply_coupon = true;
          break;

        case ITEM_CLASS.POTION:
          switch (_shop_item_index) {
            case POTION.MAGIC:
            case POTION.HEALTH_MAGIC:
              _apply_coupon = true;
              break;
          }
          break;
      }
      break;

    case COUPON.RED:

      switch (_shop_item_class) {
        case ITEM_CLASS.FOOD:
        case ITEM_CLASS.POP:
        case ITEM_CLASS.HEART_PIECE:
          _apply_coupon = true;
          break;

        case ITEM_CLASS.POTION:
          switch (_shop_item_index) {
            case POTION.MILK:
            case POTION.HEALTH:
            case POTION.HEALTH_MAGIC:
              _apply_coupon = true;
              break;
          }
          break;
      }
      break;

    case COUPON.PINK:
      _apply_coupon = (_shop_item_class == ITEM_CLASS.TREASURE);
      break;
  }

  if (_apply_coupon)
    _new_price = round(_new_price * global.coupon_modifier[_coupon_index]);

  return _new_price;
}

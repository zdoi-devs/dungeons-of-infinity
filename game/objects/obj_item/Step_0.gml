/// @description obj_item Step Event

item_spawn_animation_start();

if (item_spawn_animation_step())
  exit;

item_spawn_animation_end();

if (spawning) {
  switch (spawn_type) {
    case ITEM_SPAWN_TYPE.FLOAT:
      exit;
  }
}

if (class != ITEM_CLASS.TREASURE)
  item_check_water();

if (shop_item) {
  price_modified = (curse_check(CURSE_EFFECTS.SHOPS_MAX_PRICE) ? price_max : price);
  if (price_modified != price)
    price_color = c_red;

  price_coupon_applied = false;
  price_modified = coupon_new_price(price_modified, class, Index);
  if (price_modified != price) {
    price_coupon_applied = true;
    price_color = c_green;
  }
}

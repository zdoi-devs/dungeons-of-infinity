// Feather disable GM2064

/// @function treasure_limiter_reset()
/// @desc Picks a new limit for every item class.
function treasure_limiter_reset() {
  for (var _item_class = 0; _item_class < ITEM_CLASSES; _item_class++) {
    global.item_data[_item_class].LimitCount = treasure_limiter_new_limit_count(global.item_data[_item_class].LimitStart);
  }
}

/// @function treasure_limiter_update(_item_class, [_decrease_all])
/// @desc Counts down the limits that keep an item from appearing too often, and picks a new limit for the
/// item that just appeared.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Bool} [_decrease_all] True to count down every limit
function treasure_limiter_update(_item_class, _decrease_all = true) {
  // Decrease any limit counts
  if (_decrease_all) {
    for (var i = 0; i < ITEM_CLASSES; i++) {
      global.item_data[i].LimitCount = max(--global.item_data[i].LimitCount, 0);
    }
  }

  // Pick a new limit count for chosen object index
  if (global.item_data[_item_class].LimitMin > 0)
    global.item_data[_item_class].LimitCount = treasure_limiter_new_limit_count(global.item_data[_item_class].LimitMin);
}

/// @function treasure_limiter_new_limit_count(_min)
/// @desc Picks a random limit.
/// @param {Real} _min Lowest limit
/// @return {Real} Number of small treasures before the item can appear again
function treasure_limiter_new_limit_count(_min) {
  return floor(_min * random_range(1, 2.5));
}

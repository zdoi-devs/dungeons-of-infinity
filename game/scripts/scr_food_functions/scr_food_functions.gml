/// @function food_hearts(_item_index)
/// @desc Returns how many hearts a food heals: two plus the class it belongs to.
/// @param {Real} _item_index Variant of the item inside its class (e.g. a SWORDS or POTION value)
/// @return {Real} Number of hearts
function food_hearts(_item_index) {
  // Returns the heart value for given food index.
  // Searches the food classes array until it finds it, then it's 2 hearts plus class index the food is part of. Possible heart values: (2, 3, 4, 5, 6)

  switch (_item_index) {
    default:
      for (var _food_class_index = 0; _food_class_index < 5; _food_class_index++) {
        var _food_array = global.food_classes[_food_class_index];
        if (array_contains(_food_array, _item_index))
          return 2 + _food_class_index;
      }
      break;

    case FOOD.GOLDEN_EGG:
      return CHALLENGE_MAX_HEARTS;
  }
}

/// @function food_pick_item(_food_class_index)
/// @desc Picks a random food from a class.
/// @param {Real} _food_class_index Index in global.food_classes
/// @return {Enum.FOOD} The food
function food_pick_item(_food_class_index) {
  var _food_array = global.food_classes[_food_class_index];
  var _food_items = array_length(_food_array);
  return global.food_classes[_food_class_index][irandom(_food_items - 1)];
}

/// @function food_pick_class(_from)
/// @desc Picks how good the food from an item drop is.
/// @param {Enum.ITEM_FROM} _from Where the item comes from (pot, enemy size, treasure, shop...)
/// @return {Real} Index in global.food_classes
function food_pick_class(_from) {
  switch (_from) {
    case ITEM_FROM.TREASURE:
      return choose(1, 2, 3, 4);

    case ITEM_FROM.SHOP:
    case ITEM_FROM.FOOD_STORE:
      return choose(1, 2, 2, 3, 3, 4, 4);

    case ITEM_FROM.KINSTONE_GREEN:
      return choose(2, 3);

    case ITEM_FROM.KINSTONE_BLUE:
      return choose(3, 4);

    // In case fail safe food item is generated
    case ITEM_FROM.KINSTONE_RED:
    case ITEM_FROM.KINSTONE_GOLD:
    case ITEM_FROM.LARGE_TREASURE:
      return 4;

    case ITEM_FROM.POT:
    case ITEM_FROM.ENEMY_TINY:
    case ITEM_FROM.ENEMY_SMALL:
      return 0;

    case ITEM_FROM.ENEMY_MEDIUM:
      return choose(0, 0, 0, 0, 1);

    case ITEM_FROM.ENEMY_LARGE:
      return choose(0, 0, 1, 1, 2);
  }

  return choose(0, 0, 1);
}

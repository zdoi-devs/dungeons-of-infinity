/// @function arrows_pick_amount(_from)
/// @desc Picks how many arrows an item drop is worth.
/// @param {Enum.ITEM_FROM} _from Where the item comes from (pot, enemy size, treasure, shop...)
/// @return {Real} Number of arrows
function arrows_pick_amount(_from) {
  switch (_from) {
    case ITEM_FROM.POT:
    case ITEM_FROM.POT_SIMPLE:
    case ITEM_FROM.ENEMY_SMALL:
      return choose(1, 2, 2, 3, 3, 3, 4, 4, 4, 5, 5, 5, 5, 8, 10);

    case ITEM_FROM.ENEMY_TINY:
      return choose(1, 1, 1, 2, 2, 3, 3, 4, 5);

    case ITEM_FROM.ENEMY_MEDIUM:
      return choose(3, 4, 4, 5, 5, 5, 5, 8, 8, 10, 10, 10);

    case ITEM_FROM.ENEMY_LARGE:
      return choose(5, 5, 8, 8, 10, 10, 10, 10, 20);

    case ITEM_FROM.TREASURE:
    case ITEM_FROM.KINSTONE_GREEN:
      return choose(15, 20, 20, 25, 25, 30, 30, 40);

    case ITEM_FROM.SHOP:
    case ITEM_FROM.WEAPON_STORE:
      return choose(20, 25, 30, 40, 50);
  }

  return 10;
}

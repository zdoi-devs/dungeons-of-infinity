/// @function bombs_pick_amount(_from)
/// @desc Picks how many bombs an item drop is worth.
/// @param {Enum.ITEM_FROM} _from Where the item comes from (pot, enemy size, treasure, shop...)
/// @return {Real} Number of bombs
function bombs_pick_amount(_from) {
  switch (_from) {
    case ITEM_FROM.ENEMY_TINY:
    case ITEM_FROM.ENEMY_SMALL:
    case ITEM_FROM.POT:
      return choose(1, 1, 1, 1, 1, 2);

    case ITEM_FROM.ENEMY_MEDIUM:
      return choose(1, 1, 1, 2);

    case ITEM_FROM.ENEMY_LARGE:
      return choose(1, 1, 2, 3);

    case ITEM_FROM.TREASURE:
    case ITEM_FROM.KINSTONE_GREEN:
      return choose(3, 3, 4, 5, 6, 8);

    case ITEM_FROM.SHOP:
    case ITEM_FROM.WEAPON_STORE:
      return choose(3, 4, 5, 6, 8, 10);
  }

  return 1;
}

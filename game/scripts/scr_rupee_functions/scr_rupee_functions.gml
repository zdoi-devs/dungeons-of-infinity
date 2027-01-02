/// @function rupee_pick_amount(_from)
/// @desc Picks how many rupees a source gives.
/// @param {Enum.ITEM_FROM} _from Where the item comes from (pot, enemy size, treasure, shop...)
/// @return {Real} Number of rupees
function rupee_pick_amount(_from) {
  var _amount = 1;

  switch (_from) {
    default:
      _amount = choose(1, 1, 1, 1, 1, 1, 1, 5, 5, 5, 5, 5, 5, 5, 10, 10, 10, 10, 20, 20);
      break;

    case ITEM_FROM.ENEMY_TINY:
      _amount = choose(1, 1, 1, 1, 1, 1, 5, 5, 10);
      break;

    case ITEM_FROM.ENEMY_SMALL:
      _amount = choose(1, 1, 1, 1, 1, 1, 5, 5, 5, 10, 10, 20);
      break;

    case ITEM_FROM.ENEMY_MEDIUM:
      _amount = choose(1, 1, 1, 1, 5, 5, 5, 5, 5, 5, 5, 10, 10, 10, 20, 20, 40);
      break;

    case ITEM_FROM.ENEMY_LARGE:
      _amount = choose(1, 1, 5, 5, 5, 5, 5, 5, 5, 10, 10, 10, 10, 10, 10, 10, 20, 20, 20, 40, 40);
      break;

    case ITEM_FROM.TREASURE:
      _amount = choose(
        1,
        5, 5,
        10, 10, 10,
        20, 20, 20, 20, 20,
        25, 25, 25, 25, 25, 25, 25,
        30, 30, 30, 30, 30, 30, 30, 30, 30,
        40, 40, 40, 40, 40, 40, 40, 40, 40, 40, 40, 40,
        50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50,
        60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60,
        75, 75, 75, 75, 75, 75, 75, 75, 75, 75, 75, 75, 75, 75, 75, 75,
        80, 80, 80, 80, 80, 80, 80, 80, 80, 80, 80, 80, 80,
        100, 100, 100, 100, 100, 100, 100, 100,
        125, 125, 125, 125,
        150, 150,
        choose(150, 150, 150, 175, 175, 175, 200, 200, 225, 250, 275, 300)
      );

      if (global.level.Index <= DUNGEON_LEVEL.CASTLE_BASEMENT && _amount > 150)
        _amount = 150; // Prevent super large rupees to appear on first level
      break;

    case ITEM_FROM.LARGE_TREASURE:
      _amount = choose(125, 150, 175, 200, 225, 250);
      break;

    case ITEM_FROM.KINSTONE_GREEN:
      _amount = choose(60, 75, 80);
      break;
    case ITEM_FROM.KINSTONE_BLUE:
      _amount = choose(80, 100);
      break;
    case ITEM_FROM.KINSTONE_RED:
      _amount = choose(100, 125, 150);
      break;
    case ITEM_FROM.KINSTONE_GOLD:
      _amount = choose(150, 150, 150, 150, 175, 175, 175, 200, 200, 225, 250, 275, 300);
      break;

    case ITEM_FROM.RUPEE_CANE:
      _amount = 1;
      break;
  }

  return _amount;
}

/// @function rupee_get_index(_amount)
/// @desc Returns the rupee color for an amount.
/// @param {Real} _amount Amount to apply
/// @return {Real} Frame of the rupee sprite
function rupee_get_index(_amount) {
  if (_amount < 5)
    return 0; // green
  else if (_amount >= 5 && _amount < 20)
    return 1; // blue
  else if (_amount >= 20 && _amount < 60)
    return 2; // red
  else if (_amount >= 60 && _amount < 100)
    return 3; // purple
  else if (_amount >= 100 && _amount < 200)
    return 4; // silver
  else if (_amount >= 200)
    return 5; // gold
}

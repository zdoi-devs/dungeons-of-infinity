/// @description obj_zora Alarm 3 Event - Start talking

talking = true;

var _gem1 = gem_combo[0];
var _gem2 = gem_combo[1];
gem_prize = global.gem_prize[_gem1][_gem2];

// Some items are not allowed based on max level, challenges, etc, replace with rupees

var _rupees = false;

switch (global.item_data[gem_prize.class].Type) {
  case ITEM_TYPE.INV_BOOL:
  case ITEM_TYPE.INV_CHRG:
    if (global.inventory.ItemData[gem_prize.class].Owns[gem_prize.Index])
      _rupees = true;
    break;

  case ITEM_TYPE.INV_UPG:
    if (global.inventory.ItemData[gem_prize.class].Index >= global.inventory.ItemData[gem_prize.class].Index_Max)
      _rupees = true;
    break;
}

switch (gem_prize.class) {
  case ITEM_CLASS.RUPEE:
    _rupees = true;
    break;

  case ITEM_CLASS.HEART_PIECE:
    if (global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount >= CHALLENGE_MAX_HEARTS)
      _rupees = true;
    break;

  case ITEM_CLASS.LAMP:
    if (global.challenge_options[CHALLENGE_OPTION.DARKNESS] == CHALLENGE_OPTION_DARKNESS.NO_LIGHTS)
      _rupees = true;
    break;

  case ITEM_CLASS.PENDANT:
    switch (gem_prize.Index) {
      case PENDANT.DIRECTION:
        if (global.challenges[CHALLENGES.NO_MAP])
          _rupees = true;
        break;

      case PENDANT.IMMUNITY:
        if (global.challenge_options[CHALLENGE_OPTION.CURSES] > 0)
          _rupees = true;
        break;
    }
    break;

  case ITEM_CLASS.BAG_SLOT:
    if (inventory_find_locked_slot() == -1)
      _rupees = true;
    break;

  case ITEM_CLASS.SWORD:
    if (global.swordless)
      _rupees = true;
    break;

  case ITEM_CLASS.TUNIC:
  case ITEM_CLASS.SHIELD:
    if (max_defense_points_that_exist() >= CHALLENGE_MAX_DEFENSE)
      _rupees = true;
    break;

  case ITEM_CLASS.GLOVES:
    if (global.inventory.ItemData[ITEM_CLASS.GLOVES].Index == -1 && max_defense_points_that_exist() >= CHALLENGE_MAX_DEFENSE)
      _rupees = true;
    break;

  case ITEM_CLASS.FOOD:
  case ITEM_CLASS.POP:
  case ITEM_CLASS.FOOD_BAG:
    if (global.challenges[CHALLENGES.NO_FOOD])
      _rupees = true;
    break;

  case ITEM_CLASS.POTION:
    if (global.challenges[CHALLENGES.NO_FOOD] && gem_prize.Index == POTION.MILK)
      _rupees = true;
    break;
}

if (_rupees) {
  var _min_amount = max((_gem1 + 1) * (_gem2 + 1), 25);
  var _max_amount = _min_amount * 3;
  var _amount = irandom_range(_min_amount, _max_amount);
  var _rupee_amount = round(_amount / 5) * 5;
  gem_prize = { class: ITEM_CLASS.RUPEE, Index: 0, Amount: _rupee_amount };
}

prize_class = gem_prize.class;
prize_index = gem_prize.Index;

switch (prize_class) {
  case ITEM_CLASS.FOOD:
    prize_index = food_pick_item(prize_index); // Using prize index for the food class, then prize_index is the actual food index
    break;
  case ITEM_CLASS.POP:
    prize_index = irandom(global.pop_flavors - 1);
    break;
}

msg_box("Thank you for the gems.\\Here's an item.");

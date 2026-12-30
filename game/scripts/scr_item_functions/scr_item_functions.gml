// Feather disable GM2064

/// @function item_name(_item_class, _item_index, [_amount])
/// @desc Returns the display name of an item.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _item_index Variant of the item inside its class (e.g. a SWORDS or POTION value)
/// @param {Real} [_amount] Amount to apply
/// @return {String} The name
function item_name(_item_class, _item_index, _amount = 1) {
  switch (_item_class) {
    case ITEM_CLASS.ARROW_QUIVER:
      return "Arrow Quiver";
    case ITEM_CLASS.ARROWS:
      return "Arrows";
    case ITEM_CLASS.BAG_SLOT:
      return "Extra Inventory Slot";
    case ITEM_CLASS.BOMB_BAG:
      return "Bomb Bag";
    case ITEM_CLASS.GEM_BAG:
      return "Treasure Bag";
    case ITEM_CLASS.FOOD_BAG:
      return "Food Bag";
    case ITEM_CLASS.PENDANT_BAG:
      return "Pendant Bag";
    case ITEM_CLASS.BOMBS:
      return "Bombs";
    case ITEM_CLASS.BOOMERANG:
      return "Boomerang";
    case ITEM_CLASS.BOW:
      switch (_item_index) {
        case BOW.NORMAL:
          return "Bow";
        case BOW.SPREAD:
          return "Spread Bow";
      }
      break;
    case ITEM_CLASS.CAPE:
      return "Magic Cape";
    case ITEM_CLASS.COMPASS:
      return "Compass";
    case ITEM_CLASS.COUPON:
      return "Coupon";
    case ITEM_CLASS.FOOD:
      return _item_index == -1 ? "Invalid name" : (_amount > 1 ? global.food_names_plural[_item_index] : global.food_names[_item_index]);
    case ITEM_CLASS.GEM:
      return _item_index == -1 ? "Invalid name" : (global.gem_names[_item_index] + " Gemstone");
    case ITEM_CLASS.GLOVES:
      switch (_item_index) {
        case 0:
          return "Leather Gloves";
        case 1:
          return "Power Gloves";
        case 2:
          return "Super-Duper Gloves";
      }
      break;
    case ITEM_CLASS.HEART_PIECE:
      return "Heart Container";
    case ITEM_CLASS.HOOKSHOT:
      return "Hookshot";
    case ITEM_CLASS.KEY:
      return "Spare Key";
    case ITEM_CLASS.MASTER_KEY:
      return "Master Key";
    case ITEM_CLASS.KINSTONE:
      switch (_item_index) {
        case 0:
          return "Green Kinstone Piece";
        case 1:
          return "Blue Kinstone Piece";
        case 2:
          return "Red Kinstone Piece";
        case 3:
          return "Gold Kinstone Piece";
      }
      break;
    case ITEM_CLASS.LAMP:
      switch (_item_index) {
        case 0:
          return "Candle";
        case 1:
          return "Oil Lamp";
      }
      break;
    case ITEM_CLASS.MAGIC:
      return "Small Magic Refill";
    case ITEM_CLASS.MAGIC_LARGE:
      return "Large Magic Refill";
    case ITEM_CLASS.MAP:
      return "Map";
    case ITEM_CLASS.MOON_PEARL:
      return "Moon Pearl";
    case ITEM_CLASS.ORB:
      return _item_index == -1 ? "Invalid name" : (global.orb_names[_item_index] + " Orb" + (_amount > 1 ? "s" : ""));
    case ITEM_CLASS.PENDANT:
      return _item_index == -1 ? "Invalid name" : ("Pendant of " + global.pendant_names[_item_index]);
    case ITEM_CLASS.POP:
      return _item_index == -1 ? "Invalid name" : ("Can" + (_amount > 1 ? "s" : "") + " of " + global.pop_names[_item_index]);
    case ITEM_CLASS.POTION:
      return _item_index == -1 ? "Invalid name" : global.potion_names[_item_index];
    case ITEM_CLASS.RING:
      return _item_index == -1 ? "Invalid name" : ("Ring of " + global.ring_names[_item_index]);
    case ITEM_CLASS.ROD:
      return _item_index == -1 ? "Invalid name" : ("Rod of " + global.rod_names[_item_index]);
    case ITEM_CLASS.SHIELD:
      return _item_index == -1 ? "Invalid name" : (global.shield_names[_item_index] + " Shield");
    case ITEM_CLASS.SWORD:
      return _item_index == -1 ? "Invalid name" : (global.sword_name[_item_index] + " Sword");

    case ITEM_CLASS.TREASURE:
      return "Treasure Chest";
    case ITEM_CLASS.TUNIC:
      return _item_index == -1 ? "Invalid name" : ("Level " + string(_item_index + 1) + " Tunic");

    // Village items
    case ITEM_CLASS.BOOK:
      return "The All-Donut Diet Book";
    case ITEM_CLASS.MIRROR:
      return "Mirror";
    case ITEM_CLASS.MUSHROOM:
      return "Mushroom";
    case ITEM_CLASS.POWDER:
      return "Magic Powder";
    case ITEM_CLASS.MEDALLION:
      return "Bombos Medallion";
    case ITEM_CLASS.SPECIAL_KEY:
      return "Treasure Room Key";
    case ITEM_CLASS.LETTER:
      return "Pezo's Letter";
    case ITEM_CLASS.WISH_STONE:
      return "Wishing Stone";
  }

  return "Item Name Unavailable";
}

/// @function item_info(_item_class, _item_index)
/// @desc Returns the description of an item shown in the inventory.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _item_index Variant of the item inside its class (e.g. a SWORDS or POTION value)
/// @return {String} The description
function item_info(_item_class, _item_index) {
  switch (_item_class) {
    case ITEM_CLASS.ARROWS:
      return "Use with a bow to shoot enemies.";

    case ITEM_CLASS.ARROW_QUIVER:
      return "Increases your arrow capacity to " + string(MAX_ARROWS_QUIVER) + ". Arrows no longer take up an inventory slot.";

    case ITEM_CLASS.BOMB_BAG:
      return "Increases your bomb capacity to " + string(MAX_BOMBS_BAG) + ". Bombs no longer take up an inventory slot.";

    case ITEM_CLASS.GEM_BAG:
      return "A separate bag to hold your gems and kinstones.";

    case ITEM_CLASS.FOOD_BAG:
      return "A separate bag to hold 3 food items.";

    case ITEM_CLASS.PENDANT_BAG:
      return "A separate bag to hold 3 pendants.";

    case ITEM_CLASS.BAG_SLOT:
      return "Unlocks an extra inventory slot.";

    case ITEM_CLASS.BOOMERANG:
      return "Stuns enemies, kills small ones, shoots in 8 directions.";

    case ITEM_CLASS.BOMBS:
      return "Blow stuff up!";

    case ITEM_CLASS.BOW:
      switch (_item_index) {
        case BOW.NORMAL:
          return "Shoots arrows.";
        case BOW.SPREAD:
          return "Shoots 3 arrows at the cost of 1 arrow.";
      }
      break;

    case ITEM_CLASS.HOOKSHOT:
      return "Stuns enemies, kills small ones, can pick up items.";

    case ITEM_CLASS.MAP:
      return "Reveals all unexplored rooms on the dungeon map.";

    case ITEM_CLASS.COMPASS:
      return "Reveals doors and important locations on the dungeon map.";

    case ITEM_CLASS.COUPON:
      switch (_item_index) {
        case COUPON.BLUE:
          return "15% off any shop item. Equip to apply.";
        case COUPON.SILVER:
          return "30% off any shop item. Equip to apply.";
        case COUPON.GOLD:
          return "50% off any shop item. Equip to apply.";
        case COUPON.GREEN:
          return "Good for 1 free magic refill item at any shop. Equip to apply.";
        case COUPON.RED:
          return "Good for 1 free health item at any shop. Equip to apply.";
        case COUPON.PINK:
          return "Good for 1 free treasure chest at any shop. Equip to apply.";
      }
      break;

    case ITEM_CLASS.RING:
      switch (_item_index) {
        case RING.HEALTH:
          return "Converts magic from your magic meter into hearts.";
        case RING.RUPEES:
          return "Converts magic from your magic meter into rupees.";
        case RING.BOMBS:
          return "Converts magic from your magic meter into bombs.";
        case RING.ARROWS:
          return "Converts magic from your magic meter into arrows.";
      }
      break;

    case ITEM_CLASS.ROD:
      switch (_item_index) {
        case ROD.STONE:
          return "Shoot a beam that turns enemies into stone. Needs to be charged.";
        case ROD.ICE:
          return "Shoot a beam that turns enemies into ice. Needs to be charged.";
        case ROD.FIRE:
          return "Shoot a beam that ignites enemies on fire. Needs to be charged.";
        case ROD.BOMB:
          return "Shoot a beam that turns enemies into ignited bombs. Needs to be charged.";
        case ROD.HEART:
          return "Shoot a beam that turns enemies into hearts. Needs to be charged.";
        case ROD.WEALTH:
          return "Shoot a beam that turns enemies into rupees. Needs to be charged.";
      }
      break;

    case ITEM_CLASS.CAPE:
      return "You are invisible when you wear it. Uses magic.";

    case ITEM_CLASS.GEM:
      return "Find one of Zora's ponds to trade gems for items.";

    case ITEM_CLASS.FOOD:
      switch (_item_index) {
        default:
          var _food_hearts = food_hearts(_item_index);
          return "Replenishes " + string(_food_hearts) + " hearts.";
        case FOOD.GOLDEN_EGG:
          return "Replenishes all of your health and gives you " + string(GOLDEN_EGG_RUPEES) + " rupees.";
      }

    case ITEM_CLASS.POP:
      return "Replenishes " + string(POP_HEARTS) + " hearts.";

    case ITEM_CLASS.MAGIC_LARGE:
      return "Fills up 50% of your magic meter.";

    case ITEM_CLASS.HEART_PIECE:
      return "Increases your max health by 1.";

    case ITEM_CLASS.TREASURE:
      return "Contains a random item inside. Could be good, could be bad. Take a risk and find out.";

    case ITEM_CLASS.KEY:
      return "Spare key to unlock a door.";
    case ITEM_CLASS.MASTER_KEY:
      return "Unlocks all regular locked doors.";

    case ITEM_CLASS.MOON_PEARL:
      return "Colored gates will automatically lower when you walk up to them. No need to activate the crystal switches.";

    case ITEM_CLASS.SWORD:
      var _str = "+" + string(_item_index + 1) + " Attack";
      switch (_item_index) {
        case SWORDS.STEEL:
          _str += ". Break pots with your sword.";
          break;
        case SWORDS.LONG:
          _str += ". Spin Attack. Hold sword button to charge.";
          break;
        case SWORDS.DRAGON:
          _str += ". Shock resistant.";
          break;
        case SWORDS.BLOOD:
          _str += ". Destroy more enemy types.";
          break;
        case SWORDS.MASTER:
          _str += ". Shoot a beam when at max health.";
          break;
      }
      return _str;

    case ITEM_CLASS.TUNIC:
      return "+" + string(_item_index) + " Defense";
    case ITEM_CLASS.SHIELD:
      switch (_item_index) {
        case 0:
          return "+" + string(_item_index + 1) + " Defense. Blocks small projectiles.";
        case 1:
          return "+" + string(_item_index + 1) + " Defense. Blocks larger projectiles and small fireballs.";
        case 2:
          return "+" + string(_item_index + 1) + " Defense. Blocks larger projectiles, large fireballs, and magic beams.";
        case 3:
          return "+" + string(_item_index + 1) + " Defense. Blocks all projectiles, magic beams, and lasers.";
      }
      break;

    case ITEM_CLASS.GLOVES:
      switch (_item_index) {
        case 0:
          return "+1 Defense";
        case 1:
          return "+1 Attack, +1 Defense";
        case 2:
          return "+2 Attack, +1 Defense";
      }
      break;

    case ITEM_CLASS.KINSTONE:
      return "Find the other half of this kinstone and fuse them together.";
    case ITEM_CLASS.LETTER:
      return "Deliver this to his friend who lives in the rebel village.";
    case ITEM_CLASS.WISH_STONE:
      return "Throw this stone into a wishing pond and make a wish.";

    case ITEM_CLASS.LAMP:
      switch (_item_index) {
        case 0:
          return "Helps you see in the dark. You can light torches with the action button.";
        case 1:
          return "Shines brighter than the candle.";
      }
      break;

    case ITEM_CLASS.ORB:
      switch (_item_index) {
        case ORB.FIRE:
          return "Break to unleash a fire storm.";
        case ORB.ICE:
          return "Break to unleash an ice storm.";
        case ORB.FAIRY:
          return "Break to reveal 1 or more fairies inside.";
      }
      break;

    case ITEM_CLASS.PENDANT:
      switch (_item_index) {
        case PENDANT.HEALTH:
          return "+25% bonus for items that replenish your health.";
        case PENDANT.MAGIC:
          return "Items that use magic will use 25% less.";
        case PENDANT.PROTECTION:
          return "Protects you against floor spikes and explosion blasts.";
        case PENDANT.SECRETS:
          return "You will be alerted when a hidden door is in the room.";
        case PENDANT.DIRECTION:
          return "Gives you a permanent map and compass, revealing all dungeon rooms and special locations.";
        case PENDANT.IMMUNITY:
          return "Blocks all curses.";
        case PENDANT.WEALTH:
          return "+" + string(round((WEALTH_MULTIPLIER - 1) * 100)) + "% bonus added to all collected rupees.";
        case PENDANT.REVIVAL:
          return "You will be revived if you die. You will lose this pendant afterwards.";
      }
      break;

    case ITEM_CLASS.POTION:
      switch (_item_index) {
        case POTION.HEALTH:
          return "Restores all your health.";
        case POTION.MAGIC:
          return "Restores all your magic.";
        case POTION.HEALTH_MAGIC:
          return "Restores all your health and magic.";
        case POTION.ANTIDOTE:
          return "Cancels the effect of curses.";
        case POTION.MILK:
          return "Restores " + string(MILK_HEARTS) + " hearts.";
      }
      break;

    // Village items
    case ITEM_CLASS.BOOK:
      return "Probably belongs to the library.";
    case ITEM_CLASS.MIRROR:
      return "Someone is probably looking for this.";
    case ITEM_CLASS.MUSHROOM:
      return "Sweet and magical smelling.";
    case ITEM_CLASS.POWDER:
      return "Sprinkle it on things, who knows what might happen. Uses magic.";
    case ITEM_CLASS.MEDALLION:
      return "Wreak havoc! Uses magic.";
    case ITEM_CLASS.SPECIAL_KEY:
      return "Key to the King's treasure room!";
  }

  return "No Info Available";
}

/// @function item_price(_item_class, _item_index, _amount)
/// @desc Returns the shop price of an item.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _item_index Variant of the item inside its class (e.g. a SWORDS or POTION value)
/// @param {Real} _amount Amount to apply
/// @return {Real} Price in rupees
function item_price(_item_class, _item_index, _amount) {
  var _price = 20;

  switch (_item_class) {
    case ITEM_CLASS.ARROWS:
      _price = _amount / 2;
      break;

    case ITEM_CLASS.BOMBS:
      _price = _amount * 3;
      break;

    case ITEM_CLASS.POP:
      _price = _amount * 8;
      break;

    case ITEM_CLASS.ORB:
      switch (_item_index) {
        case ORB.FIRE:
        case ORB.ICE:
          _price = _amount * 6;
          break;

        case ORB.FAIRY:
          _price = 35;
          break;
      }

      break;

    case ITEM_CLASS.COMPASS:
    case ITEM_CLASS.MAP:
    case ITEM_CLASS.KEY:
      _price = irandom_range(10, 20);
      break;

    case ITEM_CLASS.FOOD:
      var _food_hearts = food_hearts(_item_index);
      _price = 5 + ((_food_hearts - 1) * 5);
      break;

    case ITEM_CLASS.GEM:
      _price = 10 + (_item_index * 3);
      break;

    case ITEM_CLASS.MAGIC_LARGE:
      _price = 25;
      break;

    case ITEM_CLASS.TREASURE:
      _price = 30;
      break;

    case ITEM_CLASS.KINSTONE:
      _price = 10 + (_item_index * 10);
      break;

    case ITEM_CLASS.POTION:
      switch (_item_index) {
        case POTION.MILK:
        case POTION.ANTIDOTE:
          _price = 40;
          break;
        case POTION.MAGIC:
        case POTION.HEALTH:
          _price = 50;
          break;
        case POTION.HEALTH_MAGIC:
          _price = 60;
          break;
      }
      break;

    case ITEM_CLASS.ROD:
      switch (_item_index) {
        case ROD.STONE:
          _price = irandom_range(40, 60);
          break;

        case ROD.BOMB:
        case ROD.ICE:
        case ROD.FIRE:
          _price = irandom_range(60, 80);
          break;

        case ROD.HEART:
        case ROD.WEALTH:
          _price = irandom_range(80, 100);
          break;
      }
      break;

    case ITEM_CLASS.SWORD:
    case ITEM_CLASS.TUNIC:
      _price = irandom_range(30, 50) + (_item_index * 20);
      break;

    case ITEM_CLASS.SHIELD:
      _price = irandom_range(40, 60) + (_item_index * 20);
      break;

    case ITEM_CLASS.GLOVES:
    case ITEM_CLASS.CANE:
      _price = 50 + (_item_index * 25);
      break;

    case ITEM_CLASS.BAG_SLOT:
    case ITEM_CLASS.HEART_PIECE:
      _price = 50;
      break;

    case ITEM_CLASS.LAMP:
      _price = irandom_range(50, 75);
      break;

    case ITEM_CLASS.RING:
      switch (_item_index) {
        case RING.BOMBS:
        case RING.ARROWS:
          _price = irandom_range(50, 75);
          break;
        case RING.HEALTH:
          _price = irandom_range(70, 90);
          break;
        case RING.RUPEES:
          _price = irandom_range(90, 120);
          break;
      }
      break;

    case ITEM_CLASS.PENDANT:
      switch (_item_index) {
        case PENDANT.MAGIC:
        case PENDANT.DIRECTION:
        case PENDANT.HEALTH:
        case PENDANT.PROTECTION:
          _price = irandom_range(80, 100);
          break;

        case PENDANT.WEALTH:
        case PENDANT.REVIVAL:
        case PENDANT.SECRETS:
        case PENDANT.IMMUNITY:
          _price = irandom_range(100, 125);
          break;
      }
      break;

    case ITEM_CLASS.ARROW_QUIVER:
    case ITEM_CLASS.BOMB_BAG:
      _price = irandom_range(60, 85);
      break;

    case ITEM_CLASS.FOOD_BAG:
    case ITEM_CLASS.PENDANT_BAG:
      _price = irandom_range(75, 100);
      break;

    case ITEM_CLASS.BOW:
      switch (_item_index) {
        default:
          _price = irandom_range(60, 85);
          break;
        case BOW.SPREAD:
          _price = irandom_range(100, 150);
          break;
      }
      break;

    case ITEM_CLASS.CAPE:
    case ITEM_CLASS.GEM_BAG:
      _price = irandom_range(90, 125);
      break;

    case ITEM_CLASS.BOOMERANG:
    case ITEM_CLASS.HOOKSHOT:
      _price = irandom_range(100, 150);
      break;

    case ITEM_CLASS.MOON_PEARL:
    case ITEM_CLASS.MASTER_KEY:
      _price = irandom_range(160, 225);
      break;
  }

  return floor(_price * CHALLENGE_MAX_SHOP_PRICES);
}

/// @function item_price_round_to_nearest(_price, _amount)
/// @desc Rounds a price, up to 999.
/// @param {Real} _price Price to round
/// @param {Real} _amount Multiple to round to
/// @return {Real} The rounded price
function item_price_round_to_nearest(_price, _amount) {
  return min(round(_price / _amount) * _amount, 999);
}

/// @function item_allowed(_item_class, [_item_index], [_from])
/// @desc Checks whether an item may appear right now, given the level, the challenges, the treasure
/// limits and what Link already has.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} [_item_index] Variant of the item, or -1 to check whether any variant may appear
/// @param {Enum.ITEM_FROM} [_from] Where the item comes from (pot, enemy size, treasure, shop...)
/// @return {Bool} True if the item may appear
function item_allowed(_item_class, _item_index = -1, _from = ITEM_FROM.ANYWHERE) {
  // Returns false if that item should not be allowed to be spawned
  // If itemIndex != -1, then it only checks that specific index

  // Limit items from small treasures if their limit count is above 0.
  // Should be from small treasures since if you start the game, all the good items have a high limit count, so most if not all would be not allowed for large treasure chests and gold kinstone.
  if (from_any_small_treasure(_from) && global.item_data[_item_class].LimitCount > 0 && !from_any_kinstone(_from))
    return false;

  switch (global.item_data[_item_class].Type) {
    default:
      if (item_blocked_default(_from, _item_class))
        return false;

      break;

    case ITEM_TYPE.INV_BOOL:
    case ITEM_TYPE.INV_CHRG:
      return item_allowed_inventory(_from, _item_class, _item_index);

    case ITEM_TYPE.INV_UPG:
      if (item_blocked_upgrade(_from, _item_class))
        return false;

      break;

    case ITEM_TYPE.INV_STK:
      switch (_item_class) {
        case ITEM_CLASS.FOOD:
        case ITEM_CLASS.POP:
          if (global.challenges[CHALLENGES.NO_FOOD])
            return false;
          break;
      }
      break;
  }

  return true;
}

/// @function item_blocked_default(_from, _item_class)
/// @desc Checks if an item that is not kept in a bag has to be left out.
/// @param {Enum.ITEM_FROM} _from Where the item comes from
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @return {Bool} True when the item must not appear
function item_blocked_default(_from, _item_class) {
  switch (_item_class) {
    case ITEM_CLASS.BAG_SLOT:
      if (inventory_find_locked_slot() == -1)
        return true;
      if (from_any_store(_from) && global.level.shop_bag_slots_created > 0)
        return true;
      break;

    case ITEM_CLASS.HEART_PIECE:
      if (global.inventory.ItemData[ITEM_CLASS.HEART_PIECE].Amount >= CHALLENGE_MAX_HEARTS)
        return true;
      if (from_any_store(_from) && global.level.shop_heart_pieces_created > 0)
        return true;
      break;
    case ITEM_CLASS.KEY:
      if (global.inventory.ItemData[ITEM_CLASS.KEY].Amount >= MAX_KEYS)
        return true;
      if (_from == ITEM_FROM.SHOP && global.level.shop_keys_created > 0)
        return true;
      break;
    case ITEM_CLASS.MAGIC_LARGE:
      if (_from == ITEM_FROM.SHOP && global.level.shop_large_magic_created > 0)
        return true;
      break;
    case ITEM_CLASS.ARROWS:
      if (_from == ITEM_FROM.SHOP && global.level.shop_arrows_created > 0)
        return true;
      break;
    case ITEM_CLASS.BOMBS:
      if (_from == ITEM_FROM.SHOP && global.level.shop_bombs_created > 0)
        return true;
      break;
    case ITEM_CLASS.ORB:
      if (_from == ITEM_FROM.SHOP && global.level.shop_orbs_created > 0)
        return true;
      break;
    case ITEM_CLASS.POP:
      if (_from == ITEM_FROM.SHOP && global.level.shop_pops_created > 0)
        return true;
      break;
  }

  return false;
}

/// @function item_allowed_inventory(_from, _item_class, _item_index)
/// @desc Checks an item that Link can own once per kind.
/// @param {Enum.ITEM_FROM} _from Where the item comes from
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _item_index Index of the item in its class
/// @return {Bool} True when the item may appear
function item_allowed_inventory(_from, _item_class, _item_index) {
  switch (_item_class) {
    case ITEM_CLASS.FOOD_BAG:
      if (global.challenges[CHALLENGES.NO_FOOD])
        return false;
      break;

    case ITEM_CLASS.MAP:
    case ITEM_CLASS.COMPASS:
      if (global.level.rooms_visted_percent > 0.6 || global.inventory.ItemData[ITEM_CLASS.PENDANT].Owns[PENDANT.DIRECTION] || global.challenges[CHALLENGES.NO_MAP] || global.level.Index == DUNGEON_LEVEL.VILLAGE || global.level.Index == DUNGEON_LEVEL.MINES)
        return false;
      break;

    case ITEM_CLASS.LAMP:
      if (global.challenge_options[CHALLENGE_OPTION.DARKNESS] == CHALLENGE_OPTION_DARKNESS.NO_LIGHTS || !global.global_lighting)
        return false;
      break;
  }

  var _indexes_to_check_list;
  // Make a list of indexes to check. If the index is specified, the list will only have that value. If it's -1, then the list will have all indexes
  if (_item_index == -1) {
    _indexes_to_check_list = ds_list_create_sequence(0, array_length(global.inventory.ItemData[_item_class].Owns) - 1);
  } else {
    _indexes_to_check_list = ds_list_create();
    ds_list_add(_indexes_to_check_list, _item_index);
  }

  var _item_is_available = false;
  var _indexes = ds_list_size(_indexes_to_check_list);

  for (var _list_index = 0; _list_index < _indexes; _list_index++) {
    var _index = _indexes_to_check_list[| _list_index];

    // Special cases for specific indexes
    switch (_item_class) {
      case ITEM_CLASS.PENDANT:
        switch (_index) {
          case PENDANT.DIRECTION:
            if (global.challenges[CHALLENGES.NO_MAP])
              continue;
            break;
          case PENDANT.SECRETS:
            if (!from_any_store(_from) || global.level.Index < DUNGEON_LEVEL.VILLAGE)
              continue; // Only allow pendent of secrets in shops and in later levels, too overpowering otherwise
            break;
          case PENDANT.IMMUNITY:
            if (global.challenge_options[CHALLENGE_OPTION.CURSES] > 0)
              continue; // No pendant of immunity for any curse challenge
            break;
        }
        break;
    }

    // Check if item doesn't exist and isn't owned

    if (global.inventory.ItemData[_item_class].Owns[_index])
      continue;

    if (item_non_duplicatable_list_find(_item_class, _index) != -1)
      continue;

    _item_is_available = true;
    break;
  }
  ds_list_destroy(_indexes_to_check_list);

  return _item_is_available;
}

/// @function item_blocked_upgrade(_from, _item_class)
/// @desc Checks if an item that replaces a weaker one has to be left out.
/// @param {Enum.ITEM_FROM} _from Where the item comes from
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @return {Bool} True when the item must not appear
function item_blocked_upgrade(_from, _item_class) {
  if (global.inventory.ItemData[_item_class].Index == global.inventory.ItemData[_item_class].Index_Max)
    return true;

  // if the upgradeable already exists(on-screen/active) and it's a level higher than what you own, then don't allow.
  var _item_class_exists = item_non_duplicatable_list_find(_item_class);
  if (_item_class_exists != -1 && global.inventory.ItemData[_item_class].Index <= global.non_duplicatable_items_that_exist[# 1, _item_class_exists])
    return true;

  switch (_item_class) {
    case ITEM_CLASS.SWORD:
      if (global.swordless)
        return true;

      if (attack_or_defense_too_high(max_attack_points_that_exist()))
        return true;

      break;

    case ITEM_CLASS.SHIELD:
    case ITEM_CLASS.TUNIC:
      var _max_defense_points_that_exist = max_defense_points_that_exist();

      if (_max_defense_points_that_exist >= CHALLENGE_MAX_DEFENSE)
        return true;

      if (attack_or_defense_too_high(_max_defense_points_that_exist))
        return true;

      break;

    case ITEM_CLASS.GLOVES:
      _max_defense_points_that_exist = max_defense_points_that_exist();

      var _attk_or_def;
      if (global.inventory.ItemData[ITEM_CLASS.GLOVES].Index == -1) {
        if (_max_defense_points_that_exist >= CHALLENGE_MAX_DEFENSE)
          return true;

        _attk_or_def = _max_defense_points_that_exist;
      } else {
        _attk_or_def = max_attack_points_that_exist();
      }

      if (attack_or_defense_too_high(_attk_or_def))
        return true;

      break;

    case ITEM_CLASS.BOW:
      if (global.inventory.ItemData[ITEM_CLASS.BOW].Index >= 0) {
        if (from_any_small_treasure(_from) || from_any_large_treasure(_from))
          return true;
      }
      break;
  }

  return false;
}

/// @function item_get_dialogue(_item_class, [_item_index], [_amount])
/// @desc Shows the message for getting an item, if the user has those messages turned on.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} [_item_index] Variant of the item inside its class (e.g. a SWORDS or POTION value)
/// @param {Real} [_amount] Amount to apply
function item_get_dialogue(_item_class, _item_index = 0, _amount = 1) {
  if (!item_get_dialogue_class(_item_class) || !global.users[global.user_index].Prefs[PREF.ITEM_MSG])
    exit;

  var _suffix = "a ";

  switch (_item_class) {
    case ITEM_CLASS.ARROW_QUIVER:
    case ITEM_CLASS.LAMP:
      _suffix = "an ";
      break;

    case ITEM_CLASS.ORB:
      if (_amount == 1) {
        switch (_item_index) {
          case ORB.ICE:
            _suffix = "an ";
            break;
        }
      } else {
        _suffix = "some ";
      }

      break;

    case ITEM_CLASS.POP:
      if (_amount != 1) {
        _suffix = "";
      }
      break;

    case ITEM_CLASS.FOOD:
      if (_amount == 1) {
        switch (_item_index) {
          case FOOD.APPLE:
          case FOOD.AVOCADO:
          case FOOD.EGG:
          case FOOD.ENERGY_BAR:
          case FOOD.ICE_CREAM_BAR:
          case FOOD.ORANGE:
            _suffix = "an ";
            break;

          case FOOD.BACON_EGGS:
          case FOOD.BANANAS:
          case FOOD.BLUEBERRIES:
          case FOOD.BROTH:
          case FOOD.CANDY:
          case FOOD.CHEESE:
          case FOOD.CHERRIES:
          case FOOD.CHILI:
          case FOOD.CHOCOLATE_MILK:
          case FOOD.CORN:
          case FOOD.MILK:
          case FOOD.NUTS:
          case FOOD.RAMEN:
          case FOOD.SOUP:
          case FOOD.SPAGHETTI:
          case FOOD.SUSHI:
            _suffix = "some ";
            break;
        }
      } else {
        _suffix = "some ";
      }
      break;

    case ITEM_CLASS.GEM:
      switch (_item_index) {
        case GEM.AMETHYST:
        case GEM.OPAL:
          _suffix = "an ";
          break;
      }
      break;

    case ITEM_CLASS.POTION:
      switch (_item_index) {
        case POTION.MILK:
          _suffix = "some ";
          break;

        case POTION.ANTIDOTE:
          _suffix = "an ";
          break;
      }
      break;

    case ITEM_CLASS.GLOVES:
    case ITEM_CLASS.BOOK:
      _suffix = "";
      break;

    case ITEM_CLASS.SWORD:
      switch (_item_index) {
        case SWORDS.MASTER:
          _suffix = "the ";
          break;
      }
      break;

    case ITEM_CLASS.MASTER_KEY:
    case ITEM_CLASS.MOON_PEARL:
      _suffix = "the ";
      break;
  }

  msg_box("You got " + _suffix + item_name(_item_class, _item_index, _amount) + "!^" + item_info(_item_class, _item_index));
}

/// @function item_get_dialogue_class(_item_class)
/// @desc Checks whether getting an item shows a message.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @return {Bool} True if it does
function item_get_dialogue_class(_item_class) {
  switch (_item_class) {
    case ITEM_CLASS.ARROWS:
    case ITEM_CLASS.BOMBS:
    case ITEM_CLASS.CRYSTAL:
    case ITEM_CLASS.FAIRY:
    case ITEM_CLASS.HEART:
    case ITEM_CLASS.HEART_PIECE:
    case ITEM_CLASS.KEY:
    case ITEM_CLASS.LETTER:
    case ITEM_CLASS.MAGIC:
    case ITEM_CLASS.MIRROR:
    case ITEM_CLASS.MUSHROOM:
    case ITEM_CLASS.POWDER:
    case ITEM_CLASS.RUPEE:
    case ITEM_CLASS.MEDALLION:
    case ITEM_CLASS.SPECIAL_KEY:
    case ITEM_CLASS.STAR:
    case ITEM_CLASS.STOPWATCH:
    case ITEM_CLASS.TREASURE:
    case ITEM_CLASS.WISH_STONE:
      return false;
  }
  return true;
}

/// @function item_can_consume(_item_class, _item_index)
/// @desc Checks whether Link would use an item up right away instead of storing it.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _item_index Variant of the item inside its class (e.g. a SWORDS or POTION value)
/// @return {Bool} True if it can be consumed now
function item_can_consume(_item_class, _item_index) {
  // Returns true if item can be consumed (instead of adding to inventory)

  if (_item_class == -1)
    return false;

  var _can_consume = false;
  var _health_item = false;
  var _magic_item = false;

  switch (_item_class) {
    case ITEM_CLASS.FOOD:
      if (_item_index == FOOD.GOLDEN_EGG)
        return true;
    case ITEM_CLASS.POP:
      _health_item = true;
      break;

    case ITEM_CLASS.MAGIC_LARGE:
      _magic_item = true;
      break;

    case ITEM_CLASS.POTION:
      switch (_item_index) {
        case POTION.HEALTH:
        case POTION.MILK:
          _health_item = true;
          break;
        case POTION.MAGIC:
          _magic_item = true;
          break;
        case POTION.HEALTH_MAGIC:
          _health_item = true;
          _magic_item = true;
          break;
        case POTION.ANTIDOTE:
          _can_consume = global.cursed;
          break;
      }
      break;
  }

  var _inv_health = global.inventory.ItemData[ITEM_CLASS.HEART];
  var _inv_health_max = global.inventory.ItemData[ITEM_CLASS.HEART_PIECE];
  var _inv_magic = global.inventory.ItemData[ITEM_CLASS.MAGIC];

  if (_health_item) {
    if (_inv_health.Amount < _inv_health_max.Amount && !curse_check(CURSE_EFFECTS.HEALTH_NO_VALUE))
      _can_consume = true;
  }

  if (_magic_item) {
    if (_inv_magic.Amount < MAGIC_AMOUNT_MAX)
      _can_consume = true;
  }

  return _can_consume;
}

/// @function item_can_use(_item_class, _item_index)
/// @desc Checks whether using an item would do anything right now.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _item_index Variant of the item inside its class (e.g. a SWORDS or POTION value)
/// @return {Bool} True if it can be used
function item_can_use(_item_class, _item_index) {
  var _inv_health = global.inventory.ItemData[ITEM_CLASS.HEART];
  var _inv_health_max = global.inventory.ItemData[ITEM_CLASS.HEART_PIECE];
  var _inv_magic = global.inventory.ItemData[ITEM_CLASS.MAGIC];

  var _cant_add_health = (_inv_health.Amount == _inv_health_max.Amount || curse_check(CURSE_EFFECTS.HEALTH_NO_VALUE));
  var _cant_add_magic = _inv_magic.Amount == MAGIC_AMOUNT_MAX;

  switch (_item_class) {
    case ITEM_CLASS.COUPON:
      return false;

    case ITEM_CLASS.FOOD:
    case ITEM_CLASS.POP:
      if (_cant_add_health && !(_item_class == ITEM_CLASS.FOOD && _item_index == FOOD.GOLDEN_EGG)) {
        return false;
      }
      break;

    case ITEM_CLASS.MAGIC_LARGE:
      if (_cant_add_magic)
        return false;
      break;

    case ITEM_CLASS.POTION:
      switch (_item_index) {
        case POTION.HEALTH:
        case POTION.MILK:
          if (_cant_add_health)
            return false;
          break;

        case POTION.MAGIC:
          if (_cant_add_magic)
            return false;
          break;

        case POTION.HEALTH_MAGIC:
          if (_cant_add_health && _cant_add_magic)
            return false;
          break;
        case POTION.ANTIDOTE:
          if (!global.cursed)
            return false;
          break;
      }
      break;

    case ITEM_CLASS.RING:
      switch (_item_index) {
        case RING.HEALTH:
          if (_cant_add_health)
            return false;
          break;
        case RING.BOMBS:
          if (global.inventory.ItemData[ITEM_CLASS.BOMBS].Amount[0] >= inventory_max_amount(ITEM_CLASS.BOMBS))
            return false;
          break;
        case RING.ARROWS:
          if (global.inventory.ItemData[ITEM_CLASS.ARROWS].Amount[0] >= inventory_max_amount(ITEM_CLASS.ARROWS))
            return false;
          break;
      }
      break;

    case ITEM_CLASS.BOMB_BAG:
      if (global.inventory.ItemData[ITEM_CLASS.BOMBS].Amount[0] == 0)
        return false;
    case ITEM_CLASS.BOMBS:
    case ITEM_CLASS.ORB:
    case ITEM_CLASS.GEM:
    case ITEM_CLASS.WISH_STONE:
      if (obj_link.in_door_facing || obj_link.in_door_block_item || obj_link.in_door_house || !obj_link.in_door_aligned)
        return false;

      // Prevents using a pick-up obj from the inventory while carrying one
      if (obj_link.item_holding != noone) {
        return false;
      }
      break;
  }

  return true;
}

/// @function item_spawn(_item_class, _x, _y, _from, _spawn_type, _floor_level, [_valid_check])
/// @desc Creates an item in the room.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Enum.ITEM_FROM} _from Where the item comes from (pot, enemy size, treasure, shop...)
/// @param {Enum.ITEM_SPAWN_TYPE} _spawn_type How the item appears (dropped, lifted, etc.)
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
/// @param {Bool} [_valid_check] True to check first whether the item may appear
/// @return {Id.Instance} The item, or noone if it may not appear
function item_spawn(_item_class, _x, _y, _from, _spawn_type, _floor_level, _valid_check = true) {
  var _floor_level_str = get_floor_level_string(_floor_level);

  var _layer;
  switch (_spawn_type) {
    default:
      _layer = "ObjsHigher_" + _floor_level_str;
      break;

    case ITEM_SPAWN_TYPE.DROP_SKY:
    case ITEM_SPAWN_TYPE.FLOAT:
      _layer = "ObjsHighest";
      break;

    case ITEM_SPAWN_TYPE.DROP_INVENTORY:
    case ITEM_SPAWN_TYPE.DROP_SCATTER:
    case ITEM_SPAWN_TYPE.APPEAR:
      _layer = "Objs_" + _floor_level_str;
      break;
  }

  var _obj_index = obj_index_from_item_class(_item_class);
  var _inst = instance_create_layer(_x, _y, _layer, _obj_index, { from: _from, floor_level: _floor_level });

  if (_valid_check) {
    if (!item_valid(_inst.class, _inst.Index)) {
      instance_destroy(_inst);
      return noone;
    }
  }

  _inst.spawn_type = _spawn_type;
  if (_spawn_type != ITEM_SPAWN_TYPE.NONE) {
    _inst.spawning = true;
    _inst.spawn_animation_init = true;
  }

  switch (_spawn_type) {
    case ITEM_SPAWN_TYPE.FLOAT:
      // These are on highest layer which don't get drawn obj_depth_draw_objs, so set inst.visible to true
      _inst.visible = true;
      break;

    case ITEM_SPAWN_TYPE.APPEAR:
      _inst.alpha = 0; // 1 frame too late if set in the step init routine, flashes for 1 frame with full alpha
      _inst.Lighting = false;
      break;
  }

  if (from_any_treasure(_from)) {
    if (item_is_non_duplicatable_class_type(_item_class))
      item_non_duplicatable_list_add(_item_class, _inst.Index);
  }

  return _inst;
}

/// @function item_explosion(_x, _y, _floor_level, _item_from, [_rupees], [_hearts], [_magics], [_extra_item_class], [_extra_item_spawn_type])
/// @desc Throws a burst of rupees, hearts and magic out of a position.
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Real} _floor_level Floor the check happens on (LOWER, UPPER or UPPER_LOWER)
/// @param {Enum.ITEM_FROM} _item_from Where the item comes from (pot, enemy size, treasure, shop...)
/// @param {Real} [_rupees] Number of rupees
/// @param {Real} [_hearts] Number of hearts
/// @param {Real} [_magics] Number of magic jars
/// @param {Enum.ITEM_CLASS} [_extra_item_class] One more item to add, or -1
/// @param {Enum.ITEM_SPAWN_TYPE} [_extra_item_spawn_type] How the extra item appears
function item_explosion(_x, _y, _floor_level, _item_from, _rupees = 0, _hearts = 0, _magics = 0, _extra_item_class = -1, _extra_item_spawn_type = ITEM_SPAWN_TYPE.DROP_SHORT) {
  if (_extra_item_class != -1) {
    var _item_inst = item_spawn(_extra_item_class, _x, _y, _item_from, _extra_item_spawn_type, _floor_level);
    item_explosion_inst_check_walls(_item_inst);
  }

  var _rupee_count = 0; // Keep track to only play sound if there's more than 1 rupee item

  if (_extra_item_class == ITEM_CLASS.RUPEE)
    _rupee_count++;

  if (_rupees > 0) {
    while (_rupees > 0) {
      var _item_inst = item_spawn(ITEM_CLASS.RUPEE, _x, _y, _item_from, ITEM_SPAWN_TYPE.DROP_SCATTER, _floor_level);
      item_explosion_inst_check_walls(_item_inst);
      if (_rupees >= 20 && chance_roll(0.4)) {
        _item_inst.Amount = 20;
      } else if (_rupees >= 10 && chance_roll(0.4)) {
        _item_inst.Amount = 10;
      } else if (_rupees >= 5 && chance_roll(0.4)) {
        _item_inst.Amount = 5;
      } else {
        _item_inst.Amount = 1;
      }
      with (_item_inst) {
        setup = false;
        rupee_init(Amount);
      }
      _rupees -= _item_inst.Amount;
      _rupee_count++;
    }
  }

  if (_rupee_count > 1)
    audio_play_sound(snd_rupee_get_register, 1, false);

  if (_hearts > 0) {
    while (_hearts > 0) {
      var _item_inst = item_spawn(ITEM_CLASS.HEART, _x, _y, _item_from, ITEM_SPAWN_TYPE.DROP_SCATTER, _floor_level);
      item_explosion_inst_check_walls(_item_inst);
      _hearts--;
    }
  }

  if (_magics > 0) {
    while (_magics > 0) {
      var _item_inst = item_spawn(ITEM_CLASS.MAGIC, _x, _y, _item_from, ITEM_SPAWN_TYPE.DROP_SCATTER, _floor_level);
      item_explosion_inst_check_walls(_item_inst);
      _magics--;
    }
  }
}

/// @function item_explosion_inst_check_walls(_inst)
/// @desc Moves an item out of a wall if the burst placed it inside one.
/// @param {Id.Instance} _inst Item to check
function item_explosion_inst_check_walls(_inst) {
  // Sometimes items from item explosions get stuck in walls if item is larger than enemy, so check for walls and adjust position
  with (_inst) {
    var _buffer = 5;

    var _wall_inst = instance_place(x - _buffer, y_base, obj_wall);
    if (_wall_inst != noone) {
      if (_wall_inst.block_items)
        x += _buffer;
    }
    _wall_inst = instance_place(x + _buffer, y_base, obj_wall);
    if (_wall_inst != noone) {
      if (_wall_inst.block_items)
        x -= _buffer;
    }
    _wall_inst = instance_place(x, y_base - _buffer, obj_wall);
    if (_wall_inst != noone) {
      if (_wall_inst.block_items)
        obj_set_y(y_base + _buffer);
    }
    _wall_inst = instance_place(x, y_base + _buffer, obj_wall);
    if (_wall_inst != noone) {
      if (_wall_inst.block_items)
        obj_set_y(y_base - _buffer);
    }
  }
}

/// @function item_drop(_x, _y, _item_class, _item_index, _amount, _spawn_from)
/// @desc Drops an item from the inventory into the room.
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _item_index Variant of the item inside its class (e.g. a SWORDS or POTION value)
/// @param {Real} _amount Amount to apply
/// @param {Enum.ITEM_FROM} _spawn_from Source to record on the item
/// @return {Id.Instance} The item
function item_drop(_x, _y, _item_class, _item_index, _amount, _spawn_from) {
  var _dropped_inst = item_spawn(_item_class, _x, _y, _spawn_from, ITEM_SPAWN_TYPE.DROP_SHORT, obj_link.floor_level, false);

  switch (_item_class) {
    case ITEM_CLASS.SHIELD:
      // Fix shadows here. since upgradeable items have their index increased in the create event, and here it resets it back to the original index after drop, some shadows are the wrong ones.
      // A solution would be to have a function that sets the shadow for any object with any index
      _dropped_inst.shadow_spr = (_dropped_inst.Index == 0 ? spr_shadow_medium : spr_shadow_large);
      break;
  }

  with (_dropped_inst) {
    item_set_index(_item_index);
    layer = layer_get_id("Objs_" + get_floor_level_string(obj_link.floor_level));
    Amount = _amount;
    setup = false;
  }

  if (item_is_non_duplicatable_class_type(_item_class))
    item_non_duplicatable_list_add(_item_class, _item_index);

  return _dropped_inst;
}

/// @function item_drop_pos()
/// @desc Finds a safe spot near Link to drop an item, avoiding walls and holes.
/// @return {Array} [x, y]
function item_drop_pos() {
  for (var i = 0; i < array_length(global.item_drop_pos_table); i++) {
    var _x = obj_link.x + global.item_drop_pos_table[i][0];
    var _y = obj_link.y + global.item_drop_pos_table[i][1];

    var _hole = false;
    if (obj_link.floor_level == UPPER) {
      _hole = (tilemap_get_at_pixel(global.tmid_floor_upper, _x, _y) == 0);
    } else {
      _hole = (tilemap_get_at_pixel(global.tmid_floor_lower, _x, _y) == 0);
    }
    if (_hole)
      continue;

    if (instance_position(_x, _y - 6, obj_wall) == noone && instance_position(_x, _y - 6, obj_item) == noone)
      return [_x, _y];
  }

  return [obj_link.x, obj_link.y];
}

/// @function item_pick_available_index(_item_class, [_from])
/// @desc Picks a random variant that Link does not own yet, for items he can have only one of.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Enum.ITEM_FROM} [_from] Where the item comes from (pot, enemy size, treasure, shop...)
/// @return {Real} Variant of the item, or -1 if none is left
function item_pick_available_index(_item_class, _from = ITEM_FROM.ANYWHERE) {
  // for objects that have different indexes and can have only 1 of each(pendants, rods, etc),
  // This figures out the available items left from the owns array, then returns a random one from that list

  var _available_items = ds_list_create();
  var _item_count = array_length(global.inventory.ItemData[_item_class].Owns);
  var _index = -1;

  for (var _item_index = 0; _item_index < _item_count; _item_index++) {
    if (!item_allowed(_item_class, _item_index, _from))
      continue;

    ds_list_add(_available_items, _item_index);
  }

  if (ds_list_size(_available_items) > 0) {
    ds_list_shuffle(_available_items);
    _index = _available_items[| 0];
  }

  ds_list_destroy(_available_items);

  return _index;
}

/// @function probs_random_item_class(_from)
/// @desc Picks a random item that the source can give.
/// @param {Enum.ITEM_FROM} _from Where the item comes from (pot, enemy size, treasure, shop...)
/// @return {Enum.ITEM_CLASS} Class of the item
function probs_random_item_class(_from) {
  var _chosen_item = ITEM_CLASS.FOOD; // fail-safe

  var _item_list = ds_list_create();
  ds_list_copy(_item_list, global.possible_item_lists[_from]);

  ds_list_shuffle(_item_list);

  while (ds_list_size(_item_list) > 0) {
    var _list_item = _item_list[| 0];

    if (item_allowed(_list_item, -1, _from)) {
      _chosen_item = _list_item;
      break;
    } else {
      ds_list_find_delete_all(_item_list, _list_item);
    }
  }

  ds_list_destroy(_item_list);

  return _chosen_item;
}

/// @function probs_random_item_class_pot(_force, [_simple_items])
/// @desc Picks what is inside a pot.
/// @param {Bool} _force True to never return an empty pot
/// @param {Bool} [_simple_items] True to only allow simple items
/// @return {Enum.ITEM_CLASS} Class of the item, or -1 if the pot is empty
function probs_random_item_class_pot(_force, _simple_items = true) {
  var _item_class = -1;
  if (_force || chance_roll(CHANCE_POT_HAS_ITEM)) {
    _item_class = probs_random_item_class((_simple_items || global.level.Index == DUNGEON_LEVEL.VILLAGE) ? ITEM_FROM.POT_SIMPLE : ITEM_FROM.POT);
  }

  if (global.cursed) {
    if (global.curse_task == CURSE_TASKS.COLLECT && global.curse_task_item == ITEM_CLASS.HEART) {
      if (_item_class != ITEM_CLASS.HEART) {
        if (chance_roll(CHANCE_CURSE_EXTRA_CHANCE_HEART)) {
          _item_class = ITEM_CLASS.HEART;
        }
      }
    }
  }

  return _item_class;
}

/// @function from_any_treasure(_from)
/// @desc Checks whether an item comes from any kind of treasure.
/// @param {Enum.ITEM_FROM} _from Where the item comes from (pot, enemy size, treasure, shop...)
/// @return {Bool} True for chests, the wishing pond and Zora
function from_any_treasure(_from) {
  return from_any_treasure_chest(_from) || _from == ITEM_FROM.WISH_POND || _from == ITEM_FROM.ZORA;
}

/// @function from_any_small_treasure(_from)
/// @desc Checks whether an item comes from a small treasure.
/// @param {Enum.ITEM_FROM} _from Where the item comes from (pot, enemy size, treasure, shop...)
/// @return {Bool} True for small chests and the kinstones that give one
function from_any_small_treasure(_from) {
  return _from == ITEM_FROM.TREASURE || _from == ITEM_FROM.KINSTONE_GREEN || _from == ITEM_FROM.KINSTONE_BLUE || _from == ITEM_FROM.KINSTONE_RED;
}

/// @function from_any_large_treasure(_from)
/// @desc Checks whether an item comes from a large treasure.
/// @param {Enum.ITEM_FROM} _from Where the item comes from (pot, enemy size, treasure, shop...)
/// @return {Bool} True for large chests and golden kinstones
function from_any_large_treasure(_from) {
  return _from == ITEM_FROM.LARGE_TREASURE || _from == ITEM_FROM.KINSTONE_GOLD;
}

/// @function from_any_treasure_chest(_from)
/// @desc Checks whether an item comes from a chest of any size.
/// @param {Enum.ITEM_FROM} _from Where the item comes from (pot, enemy size, treasure, shop...)
/// @return {Bool} True for small and large chests
function from_any_treasure_chest(_from) {
  return from_any_small_treasure(_from) || from_any_large_treasure(_from);
}

/// @function from_any_store(_from)
/// @desc Checks whether an item comes from a store.
/// @param {Enum.ITEM_FROM} _from Where the item comes from (pot, enemy size, treasure, shop...)
/// @return {Bool} True for every kind of store
function from_any_store(_from) {
  return (_from == ITEM_FROM.SHOP || _from == ITEM_FROM.TREASURE_STORE || _from == ITEM_FROM.WEAPON_STORE || _from == ITEM_FROM.MAGIC_STORE || _from == ITEM_FROM.FOOD_STORE);
}

/// @function from_any_kinstone(_from)
/// @desc Checks whether an item comes from a kinstone.
/// @param {Enum.ITEM_FROM} _from Where the item comes from (pot, enemy size, treasure, shop...)
/// @return {Bool} True for every kinstone color
function from_any_kinstone(_from) {
  return (_from == ITEM_FROM.KINSTONE_GREEN || _from == ITEM_FROM.KINSTONE_BLUE || _from == ITEM_FROM.KINSTONE_RED || _from == ITEM_FROM.KINSTONE_GOLD);
}

/// @function item_health_bonus_str(_original_amount)
/// @desc Returns the text for the extra hearts the Pendant of Health gives.
/// @param {Real} _original_amount Number of hearts before the bonus
/// @return {String} The text, or "" without the pendant
function item_health_bonus_str(_original_amount) {
  // Returns a string that says how many bonus hearts you get because of the pendant of health. Used in Item Info dialogues
  var _bonus_amount = _original_amount * 0.25;
  return pendant_check(PENDANT.HEALTH) ? " (+" + string_format(_bonus_amount, 1, frac(_bonus_amount) != 0 ? 1 : 0) + " bonus)" : "";
}

/// @function item_class_from_obj_index(_obj_index)
/// @desc Returns the item class of an item object.
/// @param {Asset.GMObject} _obj_index Item object
/// @return {Enum.ITEM_CLASS} The class
function item_class_from_obj_index(_obj_index) {
  // Returns the item ID based on the object index

  switch (_obj_index) {
    case obj_item_arrow_quiver:
      return ITEM_CLASS.ARROW_QUIVER;
    case obj_item_arrows:
      return ITEM_CLASS.ARROWS;
    case obj_item_bag_slot:
      return ITEM_CLASS.BAG_SLOT;
    case obj_item_bomb_bag:
      return ITEM_CLASS.BOMB_BAG;
    case obj_item_gem_bag:
      return ITEM_CLASS.GEM_BAG;
    case obj_item_food_bag:
      return ITEM_CLASS.FOOD_BAG;
    case obj_item_pendant_bag:
      return ITEM_CLASS.PENDANT_BAG;
    case obj_item_bombs:
      return ITEM_CLASS.BOMBS;
    case obj_item_boomerang:
      return ITEM_CLASS.BOOMERANG;
    case obj_item_bow:
      return ITEM_CLASS.BOW;
    case obj_item_cane:
      return ITEM_CLASS.CANE;
    case obj_item_cape:
      return ITEM_CLASS.CAPE;
    case obj_item_compass:
      return ITEM_CLASS.COMPASS;
    case obj_item_coupon:
      return ITEM_CLASS.COUPON;
    case obj_item_crystal:
      return ITEM_CLASS.CRYSTAL;
    case obj_item_fairy:
      return ITEM_CLASS.FAIRY;
    case obj_item_food:
      return ITEM_CLASS.FOOD;
    case obj_item_gem:
      return ITEM_CLASS.GEM;
    case obj_item_gloves:
      return ITEM_CLASS.GLOVES;
    case obj_item_heart:
      return ITEM_CLASS.HEART;
    case obj_item_heart_piece:
      return ITEM_CLASS.HEART_PIECE;
    case obj_item_hookshot:
      return ITEM_CLASS.HOOKSHOT;
    case obj_item_key:
      return ITEM_CLASS.KEY;
    case obj_item_key_master:
      return ITEM_CLASS.MASTER_KEY;
    case obj_item_kinstone:
      return ITEM_CLASS.KINSTONE;
    case obj_item_lamp:
      return ITEM_CLASS.LAMP;
    case obj_item_magic:
      return ITEM_CLASS.MAGIC;
    case obj_item_magic_large:
      return ITEM_CLASS.MAGIC_LARGE;
    case obj_item_map:
      return ITEM_CLASS.MAP;
    case obj_item_moon_pearl:
      return ITEM_CLASS.MOON_PEARL;
    case obj_item_orb:
      return ITEM_CLASS.ORB;
    case obj_item_pendant:
      return ITEM_CLASS.PENDANT;
    case obj_item_pop:
      return ITEM_CLASS.POP;
    case obj_item_potion:
      return ITEM_CLASS.POTION;
    case obj_item_ring:
      return ITEM_CLASS.RING;
    case obj_item_rod:
      return ITEM_CLASS.ROD;
    case obj_item_rupee:
      return ITEM_CLASS.RUPEE;
    case obj_item_shield:
      return ITEM_CLASS.SHIELD;
    case obj_item_star:
      return ITEM_CLASS.STAR;
    case obj_item_stopwatch:
      return ITEM_CLASS.STOPWATCH;
    case obj_item_sword:
      return ITEM_CLASS.SWORD;
    case obj_item_treasure:
      return ITEM_CLASS.TREASURE;
    case obj_item_tunic:
      return ITEM_CLASS.TUNIC;

    // Village items
    case obj_item_book:
      return ITEM_CLASS.BOOK;
    case obj_item_mirror:
      return ITEM_CLASS.MIRROR;
    case obj_item_mushroom:
      return ITEM_CLASS.MUSHROOM;
    case obj_item_powder:
      return ITEM_CLASS.POWDER;
    case obj_item_medallion:
      return ITEM_CLASS.MEDALLION;
    case obj_item_key_special:
      return ITEM_CLASS.SPECIAL_KEY;
    case obj_item_letter:
      return ITEM_CLASS.LETTER;
    case obj_item_wish_stone:
      return ITEM_CLASS.WISH_STONE;
  }

  return -1;
}

/// @function obj_index_from_item_class(_item_class)
/// @desc Returns the item object of an item class.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @return {Asset.GMObject} The object
function obj_index_from_item_class(_item_class) {
  // Returns the item ID based on the object index

  switch (_item_class) {
    case ITEM_CLASS.ARROW_QUIVER:
      return obj_item_arrow_quiver;
    case ITEM_CLASS.ARROWS:
      return obj_item_arrows;
    case ITEM_CLASS.BAG_SLOT:
      return obj_item_bag_slot;
    case ITEM_CLASS.BOMB_BAG:
      return obj_item_bomb_bag;
    case ITEM_CLASS.GEM_BAG:
      return obj_item_gem_bag;
    case ITEM_CLASS.FOOD_BAG:
      return obj_item_food_bag;
    case ITEM_CLASS.PENDANT_BAG:
      return obj_item_pendant_bag;
    case ITEM_CLASS.BOMBS:
      return obj_item_bombs;
    case ITEM_CLASS.BOOMERANG:
      return obj_item_boomerang;
    case ITEM_CLASS.BOW:
      return obj_item_bow;
    case ITEM_CLASS.CANE:
      return obj_item_cane;
    case ITEM_CLASS.CAPE:
      return obj_item_cape;
    case ITEM_CLASS.COMPASS:
      return obj_item_compass;
    case ITEM_CLASS.COUPON:
      return obj_item_coupon;
    case ITEM_CLASS.CRYSTAL:
      return obj_item_crystal;
    case ITEM_CLASS.FAIRY:
      return obj_item_fairy;
    case ITEM_CLASS.FOOD:
      return obj_item_food;
    case ITEM_CLASS.GEM:
      return obj_item_gem;
    case ITEM_CLASS.GLOVES:
      return obj_item_gloves;
    case ITEM_CLASS.HEART:
      return obj_item_heart;
    case ITEM_CLASS.HEART_PIECE:
      return obj_item_heart_piece;
    case ITEM_CLASS.HOOKSHOT:
      return obj_item_hookshot;
    case ITEM_CLASS.KEY:
      return obj_item_key;
    case ITEM_CLASS.MASTER_KEY:
      return obj_item_key_master;
    case ITEM_CLASS.KINSTONE:
      return obj_item_kinstone;
    case ITEM_CLASS.LAMP:
      return obj_item_lamp;
    case ITEM_CLASS.MAGIC:
      return obj_item_magic;
    case ITEM_CLASS.MAGIC_LARGE:
      return obj_item_magic_large;
    case ITEM_CLASS.MAP:
      return obj_item_map;
    case ITEM_CLASS.MOON_PEARL:
      return obj_item_moon_pearl;
    case ITEM_CLASS.ORB:
      return obj_item_orb;
    case ITEM_CLASS.PENDANT:
      return obj_item_pendant;
    case ITEM_CLASS.POP:
      return obj_item_pop;
    case ITEM_CLASS.POTION:
      return obj_item_potion;
    case ITEM_CLASS.RING:
      return obj_item_ring;
    case ITEM_CLASS.ROD:
      return obj_item_rod;
    case ITEM_CLASS.RUPEE:
      return obj_item_rupee;
    case ITEM_CLASS.SHIELD:
      return obj_item_shield;
    case ITEM_CLASS.STAR:
      return obj_item_star;
    case ITEM_CLASS.STOPWATCH:
      return obj_item_stopwatch;
    case ITEM_CLASS.SWORD:
      return obj_item_sword;
    case ITEM_CLASS.TREASURE:
      return obj_item_treasure;
    case ITEM_CLASS.TUNIC:
      return obj_item_tunic;

    // Village items
    case ITEM_CLASS.BOOK:
      return obj_item_book;
    case ITEM_CLASS.MIRROR:
      return obj_item_mirror;
    case ITEM_CLASS.MUSHROOM:
      return obj_item_mushroom;
    case ITEM_CLASS.POWDER:
      return obj_item_powder;
    case ITEM_CLASS.MEDALLION:
      return obj_item_medallion;
    case ITEM_CLASS.SPECIAL_KEY:
      return obj_item_key_special;
    case ITEM_CLASS.LETTER:
      return obj_item_letter;
    case ITEM_CLASS.WISH_STONE:
      return obj_item_wish_stone;
  }

  return -1;
}

/// @function obj_from_item(_obj_index)
/// @desc Returns the thrown or placed version of an item.
/// @param {Asset.GMObject} _obj_index Item object
/// @return {Asset.GMObject} The object, or noone
function obj_from_item(_obj_index) {
  switch (_obj_index) {
    case obj_item_orb:
      return obj_orb;
    case obj_item_gem:
      return obj_gem;
    case obj_item_bombs:
      return obj_bomb;
    case obj_item_wish_stone:
      return obj_wish_stone;
  }
  return noone;
}

/// @function item_from_obj(_obj_index)
/// @desc Returns the item version of a thrown or placed object.
/// @param {Asset.GMObject} _obj_index Thrown or placed object
/// @return {Asset.GMObject} The item object, or noone
function item_from_obj(_obj_index) {
  switch (_obj_index) {
    case obj_orb:
      return obj_item_orb;
    case obj_gem:
      return obj_item_gem;
    case obj_bomb:
      return obj_item_bombs;
    case obj_wish_stone:
      return obj_item_wish_stone;
  }
  return noone;
}

/// @function item_amount_offset_x(_item_class)
/// @desc Returns how far to move an item's amount so it lines up with the sprite.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @return {Real} Offset in pixels
function item_amount_offset_x(_item_class) {
  switch (_item_class) {
    case ITEM_CLASS.RUPEE:
      return 0;

    case ITEM_CLASS.ARROWS:
    case ITEM_CLASS.POP:
    case ITEM_CLASS.MAGIC_LARGE:
    case ITEM_CLASS.ORB:
      return 1;

    default:
      return 2;
  }
}

/// @function item_valid(_item_class, _item_index)
/// @desc Checks whether an item has a valid variant.
/// @param {Enum.ITEM_CLASS} _item_class Class of the item
/// @param {Real} _item_index Variant of the item inside its class (e.g. a SWORDS or POTION value)
/// @return {Bool} False if the class needs a variant and none is given
function item_valid(_item_class, _item_index) {
  switch (_item_class) {
    case ITEM_CLASS.FOOD:
    case ITEM_CLASS.GEM:
    case ITEM_CLASS.GLOVES:
    case ITEM_CLASS.KINSTONE:
    case ITEM_CLASS.ORB:
    case ITEM_CLASS.PENDANT:
    case ITEM_CLASS.POP:
    case ITEM_CLASS.POTION:
    case ITEM_CLASS.RING:
    case ITEM_CLASS.ROD:
    case ITEM_CLASS.SHIELD:
    case ITEM_CLASS.SWORD:
    case ITEM_CLASS.TUNIC:
      if (_item_index == -1)
        return false;
  }

  return true;
}

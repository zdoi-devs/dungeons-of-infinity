// Feather disable GM2064

/// @function link_check_gravity_ball()
/// @desc Pulls Link towards Aghanim's gravity balls.
/// @return {Bool} True if there is a gravity ball
function link_check_gravity_ball() {
  var _gravity_ball = false;

  with (obj_aghanim_gravity_ball) {
    var _dir = point_direction(x, y, obj_link.x, obj_link.y);
    obj_link.vx += lengthdir_x(1.75, _dir);
    obj_link.vy += lengthdir_y(1.75, _dir);
    _gravity_ball = true;
  }

  return _gravity_ball;
}

/// @function link_shock(_enemy_inst, [_show_sword])
/// @desc Shocks Link when he touches an electric enemy.
/// @param {Id.Instance} _enemy_inst Enemy to work on
/// @param {Bool} [_show_sword] True to draw the sword during the shock
function link_shock(_enemy_inst, _show_sword = false) {
  with (obj_link) {
    if (state == LINK_STATE.SHOCKED || state == LINK_STATE.DASH_BONK || invincible)
      exit;

    link_update_state(LINK_STATE.SHOCKED);

    shock_enemy_x = _enemy_inst.x;
    shock_enemy_y = _enemy_inst.y;
    shock_enemy_attack = _enemy_inst.attack;
    shock_draw_sword = _show_sword;
  }

  mosaic(MOSAIC_TYPE.SHOCK);
}

/// @function link_get_attack()
/// @desc Returns Link's attack points, including curses.
/// @return {Real} Attack points
function link_get_attack() {
  // Returns total attack points from items that link owns and factoring modifiers like curses

  var _attack_points = link_get_gear_attack();

  if (curse_check(CURSE_EFFECTS.ATTACK_REDUCED))
    _attack_points -= CURSE_ATT_DEF_REDUCTION;

  return max(_attack_points, 0);
}

/// @function link_get_gear_attack()
/// @desc Returns the attack points Link gets from his sword and gloves.
/// @return {Real} Attack points
function link_get_gear_attack() {
  var _sword_points = global.inventory.ItemData[ITEM_CLASS.SWORD].Index + 1;
  var _glove_points = max(global.inventory.ItemData[ITEM_CLASS.GLOVES].Index, 0);

  return _sword_points + _glove_points;
}

/// @function link_get_defense()
/// @desc Returns Link's defense points, including curses.
/// @return {Real} Defense points
function link_get_defense() {
  // return total defense points from items that Link owns and factoring modifiers like curses

  var _defense_points = link_get_gear_defense();

  if (curse_check(CURSE_EFFECTS.DEFENSE_REDUCED))
    _defense_points -= CURSE_ATT_DEF_REDUCTION;

  return max(_defense_points, 0);
}

/// @function link_get_gear_defense()
/// @desc Returns the defense points Link gets from his tunic, shield and gloves.
/// @return {Real} Defense points
function link_get_gear_defense() {
  var _tunic_points = max(global.inventory.ItemData[ITEM_CLASS.TUNIC].Index, 0);
  var _shield_points = global.inventory.ItemData[ITEM_CLASS.SHIELD].Index + 1;
  var _glove_points = global.inventory.ItemData[ITEM_CLASS.GLOVES].Index >= 0 ? 1 : 0;

  return _tunic_points + _shield_points + _glove_points;
}

/// @function attack_or_defense_too_high(_attack_or_defense)
/// @desc Checks whether an attack or defense value is too high for the current level, so no better gear
/// should appear yet.
/// @param {Real} _attack_or_defense Attack or defense points
/// @return {Bool} True if it is too high, otherwise undefined
function attack_or_defense_too_high(_attack_or_defense) {
  if (global.level.Index == DUNGEON_LEVEL.VILLAGE)
    return false; // Ignore village level as Link can upgrade all he wants, he would just be denied upgrades in later levels if he's too high

  // Checks if attack or defense value is too higher too early.
  if ((_attack_or_defense >= 3 && global.level.Index <= DUNGEON_LEVEL.CASTLE_JAILS) ||
    (_attack_or_defense >= 4 && global.level.Index <= DUNGEON_LEVEL.SEWERS) ||
    (_attack_or_defense >= 5 && global.level.Index <= DUNGEON_LEVEL.LANMOLAS_LAIR) ||
    (_attack_or_defense >= 6 && global.level.Index <= DUNGEON_LEVEL.WATER_TEMPLE)) {
    return true;
  }
}

/// @function max_attack_points_that_exist()
/// @desc Returns the attack points Link would have if he collected every upgrade that currently exists.
/// @return {Real} Attack points
function max_attack_points_that_exist() {
  // Returns maximum attack points Link can achieve from the items he owns and items that exist. This is for checking if his possible attack is too high for the level he's on.
  // Another way to put it is if he were to collect all the existing attack items in the level, what would his attack points then be

  var _link_sword_index = global.inventory.ItemData[ITEM_CLASS.SWORD].Index;
  var _link_glove_index = global.inventory.ItemData[ITEM_CLASS.GLOVES].Index;

  var _highest_sword_index_that_exists = _link_sword_index;
  var _highest_glove_index_that_exists = _link_glove_index;

  var _grid_h = ds_grid_height(global.non_duplicatable_items_that_exist);

  for (var i = 0; i < _grid_h; i++) {
    var _item_class = global.non_duplicatable_items_that_exist[# 0, i];
    var _item_index = global.non_duplicatable_items_that_exist[# 1, i];

    switch (_item_class) {
      case ITEM_CLASS.SWORD:
        _highest_sword_index_that_exists = max(_highest_sword_index_that_exists, _item_index);
        break;
      case ITEM_CLASS.GLOVES:
        _highest_glove_index_that_exists = max(_highest_glove_index_that_exists, _item_index);
        break;
    }
  }

  var _sword_points = _highest_sword_index_that_exists + 1;
  var _glove_points = max(_highest_glove_index_that_exists, 0);

  return _sword_points + _glove_points;
}

/// @function max_defense_points_that_exist()
/// @desc Returns the defense points Link would have if he collected every upgrade that currently exists.
/// @return {Real} Defense points
function max_defense_points_that_exist() {
  // Returns maximum defense points Link can achieve from the items he owns and items that exist. This is for checking if his possible defense is too high for the level he's on
  // Another way to put it is if he were to collect all the existing defense items in the level, what would his defense points then be

  var _link_glove_index = global.inventory.ItemData[ITEM_CLASS.GLOVES].Index;
  var _link_shield_index = global.inventory.ItemData[ITEM_CLASS.SHIELD].Index;
  var _link_tunic_index = max(global.inventory.ItemData[ITEM_CLASS.TUNIC].Index, 0);

  var _highest_glove_index_that_exists = _link_glove_index;
  var _highest_shield_index_that_exists = _link_shield_index;
  var _highest_tunic_index_that_exists = _link_tunic_index;

  var _grid_h = ds_grid_height(global.non_duplicatable_items_that_exist);

  for (var i = 0; i < _grid_h; i++) {
    var _item_class = global.non_duplicatable_items_that_exist[# 0, i];
    var _item_index = global.non_duplicatable_items_that_exist[# 1, i];

    switch (_item_class) {
      case ITEM_CLASS.GLOVES:
        _highest_glove_index_that_exists = max(_highest_glove_index_that_exists, _item_index);
        break;
      case ITEM_CLASS.SHIELD:
        _highest_shield_index_that_exists = max(_highest_shield_index_that_exists, _item_index);
        break;
      case ITEM_CLASS.TUNIC:
        _highest_tunic_index_that_exists = max(_highest_tunic_index_that_exists, _item_index);
        break;
    }
  }

  var _glove_points = _highest_glove_index_that_exists >= 0 ? 1 : 0;
  var _shield_points = _highest_shield_index_that_exists + 1;
  var _tunic_points = _highest_tunic_index_that_exists;

  return _tunic_points + _shield_points + _glove_points;
}

/// @function link_update_attack_defence()
/// @desc Recalculates Link's attack and defense points.
function link_update_attack_defence() {
  obj_link.attack_points = link_get_attack();
  obj_link.defense_points = link_get_defense();
}

/// @function link_pause_hit_flashing_timer()
/// @desc Holds the timers of Link's invincibility for this frame.
function link_pause_hit_flashing_timer() {
  with (obj_link) {
    if (invincible && alarm[4] != -1) {
      alarm[4]++;
      alarm[5]++;
      hit_flashing_status = false;
    }
  }
}

/// @function link_get_weapon_class(_obj, [_index])
/// @desc Returns the weapon class of one of Link's weapons or projectiles.
/// @param {Asset.GMObject} _obj Weapon object
/// @param {Real} [_index] Variant of the weapon
/// @return {Enum.LINK_WEAPON_CLASS} The class
function link_get_weapon_class(_obj, _index = 0) {
  switch (_obj) {
    case obj_sword:
      return LINK_WEAPON_CLASS.SWORD;
    case obj_arrow:
      return LINK_WEAPON_CLASS.ARROW;
    case obj_boomerang:
      return LINK_WEAPON_CLASS.BOOMERANG;
    case obj_bomb_explosion:
      return LINK_WEAPON_CLASS.BOMB;
    case obj_hookshot:
      return LINK_WEAPON_CLASS.HOOKSHOT;
    case obj_rod_beam:
    case obj_cane_beam:
      switch (_index) {
        case ROD.STONE:
          return LINK_WEAPON_CLASS.STONE;
        case ROD.ICE:
          return LINK_WEAPON_CLASS.ICE;
        case ROD.FIRE:
          return LINK_WEAPON_CLASS.FIRE;
        case ROD.BOMB:
        case ROD.HEART:
        case ROD.WEALTH:
          return LINK_WEAPON_CLASS.TRANSFORM;
      }
      break;
    ////case oMagic:
    case obj_fire_tower:
      return LINK_WEAPON_CLASS.FIRE;
    case obj_ice_tower:
      return LINK_WEAPON_CLASS.ICE;
    case obj_sword_beam:
      return LINK_WEAPON_CLASS.SWORD_BEAM;

    case obj_pot:
    case obj_bush:
      return LINK_WEAPON_CLASS.POT;
  }

  return -1;
}

/// @function link_get_hit_box(_x, _y)
/// @desc Returns the area in which Link gets hurt with the "ALttP Hitbox" option.
/// @param {Real} _x X position of Link
/// @param {Real} _y Y position of Link
/// @return {Array<Real>} Left, top, right and bottom edge in room pixels
function link_get_hit_box(_x, _y) {
  var _left = floor(_x) + LINK_ALTTP_HIT_BOX_X;
  var _top = floor(_y) + LINK_ALTTP_HIT_BOX_Y;
  return [_left, _top, _left + LINK_ALTTP_HIT_BOX_SIZE, _top + LINK_ALTTP_HIT_BOX_SIZE];
}

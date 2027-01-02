// Feather disable GM2064

/// @function enemy_link_weapon_hit(_weapon_class, _weapon_index, _enemy_inst, _x, _y, _dir)
/// @desc Works out what one of Link's weapons does to an enemy: damage, stun, freeze, burn, transform or
/// nothing.
/// @param {Enum.LINK_WEAPON_CLASS} _weapon_class Weapon that hit
/// @param {Real} _weapon_index Variant of the weapon
/// @param {Id.Instance} _enemy_inst Enemy to work on
/// @param {Real} _x X position in room pixels
/// @param {Real} _y Y position in room pixels
/// @param {Real} _dir Direction the hit came from
/// @return {Bool} True if the hit counted
function enemy_link_weapon_hit(_weapon_class, _weapon_index, _enemy_inst, _x, _y, _dir) {
  with (_enemy_inst) {
    if (!is_struct(global.enemy_data[object_index]))
      return false;

    hit_link_weapon_effect = global.enemy_data[object_index].link_weapon_effects[_weapon_class];

    switch (state) {
      case ENEMY_STATE.FROZEN:
        // If frozen and hit by one of these weapons, just set the hit effect to 100 causing 100 damage to destroy any enemy that's frozen, bypassing all the following blocks of code

        switch (object_index) {
          case obj_enemy_guru:
            hit_link_weapon_effect = ENEMY_HIT_EFFECT.IGNORE;
            break;
        }

        switch (_weapon_class) {
          case LINK_WEAPON_CLASS.TRANSFORM:
            hit_link_weapon_effect = ENEMY_HIT_EFFECT.TRANSFORM;
            break;

          case LINK_WEAPON_CLASS.SWORD:
          case LINK_WEAPON_CLASS.SWORD_BEAM:
          case LINK_WEAPON_CLASS.FIRE:
          case LINK_WEAPON_CLASS.STONE:
          case LINK_WEAPON_CLASS.BOMB:
          case LINK_WEAPON_CLASS.ARROW:
          case LINK_WEAPON_CLASS.BOOMERANG:
          case LINK_WEAPON_CLASS.HOOKSHOT:
          case LINK_WEAPON_CLASS.POT:
            hit_link_weapon_effect = 100;
            break;

          default:
            hit_link_weapon_effect = ENEMY_HIT_EFFECT.IGNORE;
            break;
        }
        break;

      case ENEMY_STATE.STUNNED:
        if (is_array(hit_link_weapon_effect))
          hit_link_weapon_effect = hit_link_weapon_effect[0]; // First element is always the hit condition
        break;

      case ENEMY_STATE.STONE:
        switch (_weapon_class) {
          case LINK_WEAPON_CLASS.STONE:
            hit_link_weapon_effect = ENEMY_HIT_EFFECT.IGNORE;
            break;

          default:
            if (is_array(hit_link_weapon_effect))
              hit_link_weapon_effect = hit_link_weapon_effect[0]; // First element is always the hit condition
            break;
        }

        break;
    }

    if (_weapon_class == LINK_WEAPON_CLASS.SWORD && obj_link.state == LINK_STATE.STAR) { // Defeat enemies at once during the star power-up, because Gurus lose their alignment if they survive the hit
      energy = 1;
      hit_link_weapon_effect = 100;
    } else {
      if (is_array(hit_link_weapon_effect)) {
        // Effects in brackets are the true/false values after checking a condition

        enemy_weapon_effect_index(_weapon_class);
      }
    }

    if (hit_link_weapon_effect == ENEMY_HIT_EFFECT.IGNORE)
      return false;

    hit = true;
    hit_pos_x = _x;
    hit_pos_y = _y;
    hit_dir_x = lengthdir_x(1, _dir);
    hit_dir_y = lengthdir_y(1, _dir);
    hit_link_weapon_class = _weapon_class;
    hit_link_weapon_index = _weapon_index;
  }

  return true;
}

/// @function enemy_attack(_max_attack_points)
/// @desc Returns the damage an enemy does to Link after his defense is subtracted.
/// @param {Real} _max_attack_points Attack points before Link's defense is subtracted
/// @return {Real} Damage
function enemy_attack(_max_attack_points) {
  // Gives the attack points based on the enemy's max amount and Link's armor, subtracting a factor for every Link defense point

  if (_max_attack_points == 0)
    return 0;

  if (curse_check(CURSE_EFFECTS.TOUGH_ENEMIES))
    _max_attack_points *= 1.5;

  return max(_max_attack_points - (obj_link.defense_points * 0.25), 0.125);
}

/// @function enemy_get_max_energy(_energy_index)
/// @desc Returns the energy an enemy starts with.
/// @param {Real} _energy_index Row of the hits-to-kill table that sets the enemy's energy
/// @return {Real} Hits needed with the basic sword
function enemy_get_max_energy(_energy_index) {
  return global.enemy_hits_to_kill[SWORDS.BASIC][_energy_index];
}

/// @function enemy_check_energy_index(_energy_index)
/// @desc Raises an energy index while the Tougher Enemies curse is active.
/// @param {Real} _energy_index Row of the hits-to-kill table that sets the enemy's energy
/// @return {Real} The energy index to use
function enemy_check_energy_index(_energy_index) {
  if (_energy_index >= ENERGY_INDEXES - 2)
    return _energy_index;

  if (curse_check(CURSE_EFFECTS.TOUGH_ENEMIES))
    _energy_index++;

  return _energy_index;
}

/// @function enemy_good_for_special_attack(_enemy_index)
/// @desc Checks whether an enemy makes sense for effects such as the star and stopwatch.
/// @param {Asset.GMObject} _enemy_index Enemy object to look up
/// @return {Bool} True if the enemy can be used
function enemy_good_for_special_attack(_enemy_index) {
  // Returns true if enemy is good for things like stars and stopwatches
  return !enemy_is_wall(_enemy_index) && !enemy_can_be_hidden(_enemy_index) && !enemy_is_invincible(_enemy_index) && !enemy_is_obstacle(_enemy_index);
}

/// @function enemy_good_for_trap(_enemy_index)
/// @desc Checks whether an enemy can be used in a trap. Small, weak, flying and jumping enemies cannot.
/// @param {Asset.GMObject} _enemy_index Enemy object to look up
/// @return {Bool} True if the enemy can be used
function enemy_good_for_trap(_enemy_index) {
  switch (_enemy_index) {
    // Don't use small weak enemies
    case obj_enemy_buzz_blob:
    case obj_enemy_hover:
    case obj_enemy_rat:
    case obj_enemy_rope:
      return false;
  }

  return enemy_good_for_special_attack(_enemy_index) && !enemy_can_fly(_enemy_index);
}

/// @function enemy_is_wall(_enemy_index)
/// @desc Checks whether an enemy is fixed in place like a wall.
/// @param {Asset.GMObject} _enemy_index Enemy object to look up
/// @return {Bool} True for the Beamos, cannon and Medusa
function enemy_is_wall(_enemy_index) {
  switch (_enemy_index) {
    case obj_enemy_beamos:
    case obj_enemy_cannon:
    case obj_enemy_medusa:
      return true;
  }

  return false;
}

/// @function enemy_is_underground(_enemy_index)
/// @desc Checks whether an enemy hides under the ground.
/// @param {Asset.GMObject} _enemy_index Enemy object to look up
/// @return {Bool} True for the Delavant, Geldman and Leever
function enemy_is_underground(_enemy_index) {
  switch (_enemy_index) {
    case obj_enemy_delavant:
    case obj_enemy_geldman:
    case obj_enemy_leever:
      return true;
  }

  return false;
}

/// @function enemy_can_be_hidden(_enemy_index)
/// @desc Checks whether an enemy can be out of sight.
/// @param {Asset.GMObject} _enemy_index Enemy object to look up
/// @return {Bool} True if the enemy can hide
function enemy_can_be_hidden(_enemy_index) {
  if (enemy_is_underground(_enemy_index))
    return true;

  switch (_enemy_index) {
    case obj_enemy_wizzrobe:
    case obj_enemy_zol:
      return true;
  }

  return false;
}

/// @function enemy_is_invincible(_enemy_index)
/// @desc Checks whether an enemy cannot be killed.
/// @param {Asset.GMObject} _enemy_index Enemy object to look up
/// @return {Bool} True for the Bubble, Kyameron emitter and Wallmaster
function enemy_is_invincible(_enemy_index) {
  switch (_enemy_index) {
    case obj_enemy_bubble:
    case obj_enemy_kyameron_emitter:
    case obj_enemy_wallmaster:
      return true;
  }

  return false;
}

/// @function enemy_is_obstacle(_enemy_index)
/// @desc Checks whether an enemy is really a moving obstacle.
/// @param {Asset.GMObject} _enemy_index Enemy object to look up
/// @return {Bool} True for Guru bars and spikes
function enemy_is_obstacle(_enemy_index) {
  switch (_enemy_index) {
    case obj_enemy_guru:
    case obj_enemy_guru_bar:
    case obj_enemy_rolling_spike:
    case obj_enemy_moving_spike_block:
      return true;
  }

  return false;
}

/// @function enemy_can_jump(_enemy_index)
/// @desc Checks whether an enemy can jump.
/// @param {Asset.GMObject} _enemy_index Enemy object to look up
/// @return {Bool} True for the skeleton, Tektite and Ropa
function enemy_can_jump(_enemy_index) {
  switch (_enemy_index) {
    case obj_enemy_skeleton:
    case obj_enemy_tektite:
    case obj_enemy_ropa:
      return true;
  }

  return false;
}

/// @function enemy_can_fly(_enemy_index)
/// @desc Checks whether an enemy flies.
/// @param {Asset.GMObject} _enemy_index Enemy object to look up
/// @return {Bool} True for the Keese, Kyune, Poe and Zirro
function enemy_can_fly(_enemy_index) {
  switch (_enemy_index) {
    case obj_enemy_keese:
    case obj_enemy_kyune:
    case obj_enemy_poe:
    case obj_enemy_zirro:
      return true;
  }

  return false;
}

/// @function item_from_enemy_size(_size)
/// @desc Converts the size of an enemy into the matching item source.
/// @param {Enum.ENEMY_SIZE} _size Size of the enemy
/// @return {Enum.ITEM_FROM} The item source
function item_from_enemy_size(_size) {
  switch (_size) {
    case ENEMY_SIZE.TINY:
      return ITEM_FROM.ENEMY_TINY;
    case ENEMY_SIZE.SMALL:
      return ITEM_FROM.ENEMY_SMALL;
    case ENEMY_SIZE.MEDIUM:
      return ITEM_FROM.ENEMY_MEDIUM;
    case ENEMY_SIZE.LARGE:
      return ITEM_FROM.ENEMY_LARGE;
  }
}

/// @function enemy_steer(_distance_x, _distance_y, _speed)
/// @desc Returns the speed towards a point like A Link to the Past does: full speed along the longer axis,
/// and a whole number along the other. This is why its enemies do not move in perfectly straight lines.
/// @param {Real} _distance_x Whole pixels to the target
/// @param {Real} _distance_y Whole pixels to the target
/// @param {Real} _speed Full speed in 1/16 pixels per frame
/// @return {Struct} Speed in 1/16 pixels per frame, as vx and vy
function enemy_steer(_distance_x, _distance_y, _speed) {
  var _w = abs(_distance_x);
  var _h = abs(_distance_y);
  var _longer = max(_w, _h);

  // On the exact spot, the original moves at full speed along both axes
  var _slower = _longer == 0 ? _speed : (_speed * min(_w, _h)) div _longer;

  return {
    vx: (_w >= _h ? _speed : _slower) * (_distance_x < 0 ? -1 : 1),
    vy: (_w >= _h ? _slower : _speed) * (_distance_y < 0 ? -1 : 1)
  };
}

/// @function enemy_get_turn_angle(_vx, _vy)
/// @desc Returns which of the 16 angles of A Link to the Past belongs to a speed. The steps are uneven, as in
/// the original.
/// @param {Real} _vx Horizontal speed in 1/16 pixels per frame
/// @param {Real} _vy Vertical speed on the screen in 1/16 pixels per frame
/// @return {Real} Angle from 0 to 15, clockwise. 0 is right, 4 is down
function enemy_get_turn_angle(_vx, _vy) {
  static _steps = [0, 0, 1, 1, 1, 2, 2, 2];

  var _is_horizontal = abs(_vx) >= abs(_vy);
  var _step = _steps[min(min(abs(_vx), abs(_vy)) div 4, 7)];

  // Turn from the closest straight direction towards the other axis
  var _angle;
  if (_is_horizontal)
    _angle = (_vx < 0 ? 8 : 0) + ((_vx < 0) == (_vy < 0) ? _step : -_step);
  else
    _angle = (_vy < 0 ? 12 : 4) - ((_vx < 0) == (_vy < 0) ? _step : -_step);

  return (_angle + 16) mod 16;
}

/// @function enemy_dir_to_turn_angle(_dir)
/// @desc Returns which of the 16 angles of A Link to the Past is the closest to a direction.
/// @param {Real} _dir Direction in degrees
/// @return {Real} Angle from 0 to 15, clockwise. 0 is right, 4 is down
function enemy_dir_to_turn_angle(_dir) {
  return ((-round(_dir / 22.5) mod 16) + 16) mod 16;
}

/// @function enemy_turn_angle_to_dir(_angle)
/// @desc Returns the direction of one of the 16 angles of A Link to the Past.
/// @param {Real} _angle Angle from 0 to 15, clockwise. 0 is right, 4 is down
/// @return {Real} Direction in degrees
function enemy_turn_angle_to_dir(_angle) {
  return ((16 - _angle) mod 16) * 22.5;
}

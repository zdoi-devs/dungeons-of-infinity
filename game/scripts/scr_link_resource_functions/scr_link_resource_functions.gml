// Feather disable GM2064

/// @function health_add(_amount, [_checks])
/// @desc Adds or removes health. Pendants, curses and cheats can change the amount.
/// @param {Real} _amount Amount to apply
/// @param {Bool} [_checks] False to ignore pendants and curses
/// @return {Real} Health that was really added
function health_add(_amount, _checks = true) {
  if (cheat_on("Cheat_Inf_Health")) {
    _amount = 0;
  }

  if (_checks && _amount > 0 && !global.curse_treasure_heart_piece) {
    if (curse_check(CURSE_EFFECTS.HEALTH_NO_VALUE))
      return 0;
    if (pendant_check(PENDANT.HEALTH))
      _amount *= 1.25;
    if (curse_check(CURSE_EFFECTS.HEALTH_DRAIN))
      obj_link.alarm[3] = global.curse_health_drain_delay;
  }
  global.curse_treasure_heart_piece = false;

  var _original_amount = _amount; // Before modifying it, remember the original amount since will add to obj_hud only if the original amount is higher than 1

  var _health = global.inventory.ItemData[ITEM_CLASS.HEART];
  var _health_max = global.inventory.ItemData[ITEM_CLASS.HEART_PIECE];

  if (_health.Amount + _amount > _health_max.Amount)
    _amount = _health_max.Amount - _health.Amount; // Make Amount the exact amount that will be added to HUD

  _health.Amount = max(0, _health.Amount + _amount);

  if (_original_amount > 1)
    obj_hud.add_health = _amount;

  if (LINK_HEALTH <= 0) {
    with (obj_link) {
      link_update_state(LINK_STATE.DEAD);
    }
  }

  return _amount;
}

/// @function health_check_sound()
/// @desc Plays the low health beep when it is due, as often as the "Low-Health Beep Speed" option says. Call it every
/// step.
function health_check_sound() {
  if (global.fade_in)
    exit; // So when continuing game from save, the sound doesn't start immediately, it waits for the fade to end

  if (instance_exists(obj_menu_game))
    exit;

  if (global.paused)
    exit;

  if (global.game_beaten)
    exit;

  obj_hud.low_health_beep_age++;

  if (LINK_HEALTH < min(4 - global.challenge_options[CHALLENGE_OPTION.STARTING_HEARTS], 2)) {
    if (obj_link.state != LINK_STATE.DEAD && LINK_HEALTH > 0 && obj_link.state != LINK_STATE.IDLE) {
      var _is_due = obj_hud.low_health_beep_age >= global.low_health_beep_frames[global.low_health_beep_speed];
      if (_is_due || !sound_is_playing(obj_link.low_health_sound)) {
        obj_link.low_health_sound = sound_play(SND_LOW_HEALTH);
        obj_hud.low_health_beep_age = 0;
        obj_hud.health_low_pulse_dir = 1;
      }
    }
  }
}

/// @function magic_add(_amount)
/// @desc Adds or removes magic, unless a curse or cheat prevents it.
/// @param {Real} _amount Amount to apply
function magic_add(_amount) {
  if (cheat_on("Cheat_Inf_Magic")) {
    if (_amount < 0)
      exit;
  }

  if (curse_check(CURSE_EFFECTS.MAGIC_NO_VALUE))
    exit;

  var _magic = global.inventory.ItemData[ITEM_CLASS.MAGIC];
  if (_magic.Amount + _amount > MAGIC_AMOUNT_MAX)
    _amount = MAGIC_AMOUNT_MAX - _magic.Amount; // Make Amount the exact amount that will be added to HUD

  _magic.Amount += _amount;

  obj_hud.add_magic += _amount;
}

/// @function magic_use(_amount)
/// @desc Uses magic. The Pendant of Magic lowers the cost and a curse can double it.
/// @param {Real} _amount Amount to apply
/// @return {Real} Magic that was used, or 0 if there is not enough
function magic_use(_amount) {
  if (pendant_check(PENDANT.MAGIC))
    _amount *= 0.75;
  if (curse_check(CURSE_EFFECTS.MAGIC_USES_DOUBLE))
    _amount *= 2;

  var _magic = global.inventory.ItemData[ITEM_CLASS.MAGIC];
  if (_amount > _magic.Amount)
    return 0;

  // Inf. Magic cheat
  // The item still works, but won't cost anything
  if (!cheat_on("Cheat_Inf_Magic"))
    _magic.Amount -= _amount;
  return _amount;
}

/// @function rupees_add(_amount, [_roll])
/// @desc Adds or removes rupees. Every rupee gain or loss goes through here.
/// @param {Real} _amount Amount to apply
/// @param {Bool} [_roll] True to let the HUD count towards the new total (pickups, shops), false to
/// change it at once (arcade bets, theft)
function rupees_add(_amount, _roll = true) {
  // Inf. Rupees cheat
  // Whatever was bought/won/lost still happens, but the total doesn't move
  if (cheat_on("Cheat_Inf_Rupees")) {
    global.inventory.ItemData[ITEM_CLASS.RUPEE].Amount = CHEAT_INF_RUPEES;
    return;
  }

  if (_roll) {
    obj_hud.add_rupees += _amount;
  } else {
    var _rupees = global.inventory.ItemData[ITEM_CLASS.RUPEE];
    _rupees.Amount = max(_rupees.Amount + _amount, 0);
  }
}

/// @function heart_piece_add()
/// @desc Adds a heart container and refills Link's health.
function heart_piece_add() {
  var _health_max = global.inventory.ItemData[ITEM_CLASS.HEART_PIECE];

  _health_max.Amount++;
  if (_health_max.Amount >= CHALLENGE_MAX_HEARTS) {
    _health_max.Amount = CHALLENGE_MAX_HEARTS;
  }

  health_add(_health_max.Amount);
}

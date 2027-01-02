/// @function chance_roll(_percentage)
/// @desc Rolls the dice.
/// @param {Real} _percentage Chance of success, from 0 to 1
/// @return {Bool} True if the roll succeeded
function chance_roll(_percentage) {
  // Percentage 0.0 - 1.0
  return random(1) < _percentage;
}

/// @function flip_coin_bin()
/// @desc Flips a coin.
/// @return {Real} 0 or 1
function flip_coin_bin() {
  return choose(0, 1);
}

/// @function flip_coin_bool()
/// @desc Flips a coin.
/// @return {Bool} True or false
function flip_coin_bool() {
  return choose(false, true);
}

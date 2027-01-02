/// @function real_to_bool(_val)
/// @desc Converts a number to a bool.
/// @param {Real} _val Number to convert
/// @return {Bool} False for 0, true for everything else
function real_to_bool(_val) {
  // Converts _val	to true if non-zero, otherwise converts to false
  return _val != 0 ? true : false;
}

/// @function dec_to_hex(_dec, [_len])
/// @desc Converts a number to a hexadecimal string.
/// @param {Real} _dec Number to convert
/// @param {Real} [_len] Minimum number of digits
/// @return {String} Uppercase hex digits
function dec_to_hex(_dec, _len = 1) {
  var _hex = "";

  if (_dec < 0) {
    _len = max(_len, ceil(logn(16, 2 * abs(_dec))));
  }

  var _dig = "0123456789ABCDEF";
  while (_len-- || _dec) {
    _hex = string_char_at(_dig, (_dec & $F) + 1) + _hex;
    _dec = _dec >> 4;
  }

  return _hex;
}

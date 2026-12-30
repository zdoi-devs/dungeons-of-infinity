/// @function real_to_bool(_val)
/// @desc Converts a number to a bool.
/// @param {Real} _val Number to convert
/// @return {Bool} False for 0, true for everything else
function real_to_bool(_val) {
  // Converts _val	to true if non-zero, otherwise converts to false
  return _val != 0 ? true : false;
}

/// @function angle_check(_angle)
/// @desc Wraps an angle that went slightly out of range back between 0 and 360.
/// @param {Real} _angle Angle in degrees
/// @return {Real} Angle in degrees
function angle_check(_angle) {
  if (_angle < 0)
    return _angle + 360;
  if (_angle >= 360)
    return _angle - 360;
  return _angle;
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

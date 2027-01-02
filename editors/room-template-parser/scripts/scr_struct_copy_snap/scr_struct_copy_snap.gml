// SNAP by Juju Adams (@jujuadams), 2020-06-24: copies nested structs and arrays.
// Third-party code: only the layout follows our style.

/// @function struct_copy(_value)
/// @desc Copies a struct or array, including everything nested inside it. Written by @jujuadams,
/// 2020-06-24.
/// @param {Any} _value Struct or array to copy
/// @return {Any} The copy
function struct_copy(_value) {
  return (new __snap_deep_copy(_value)).copy;
}

/// @function __snap_deep_copy(_value)
/// @desc Worker of struct_copy: walks through a value and keeps the result in copy.
/// @constructor
/// @param {Any} _value Struct or array to copy
function __snap_deep_copy(_value) constructor {
  source = _value;
  copy = undefined;

  /// @function copy_struct(_source)
  /// @desc Copies a struct and everything inside it.
  /// @param {Struct} _source Struct to copy
  /// @return {Struct} The copy
  static copy_struct = function(_source) {
    var _copy = {};

    var _names = variable_struct_get_names(_source);
    var _i = 0;
    repeat (array_length(_names)) {
      var _name = _names[_i];
      var _value = variable_struct_get(_source, _name);

      if (is_struct(_value)) {
        _value = copy_struct(_value);
      } else if (is_array(_value)) {
        _value = copy_array(_value);
      }

      variable_struct_set(_copy, _name, _value);

      ++_i;
    }

    return _copy;
  };

  /// @function copy_array(_source)
  /// @desc Copies an array and everything inside it.
  /// @param {Array} _source Array to copy
  /// @return {Array} The copy
  static copy_array = function(_source) {
    var _length = array_length(_source);
    var _copy = array_create(_length,);

    var _i = 0;
    repeat (_length) {
      var _value = _source[_i];

      if (is_struct(_value)) {
        _value = copy_struct(_value);
      } else if (is_array(_value)) {
        _value = copy_array(_value);
      }

      _copy[@ _i] = _value;

      ++_i;
    }

    return _copy;
  };

  if (is_struct(source)) {
    copy = copy_struct(source);
  } else if (is_array(source)) {
    copy = copy_array(source);
  } else {
    copy = source;
  }
}

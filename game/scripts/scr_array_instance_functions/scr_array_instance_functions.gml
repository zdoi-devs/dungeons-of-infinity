/// @function array_create_sequence(_min, _max)
/// @desc Creates an array holding every whole number from _min to _max. The work array is an instance
/// variable, so call it from an instance or struct.
/// @self Id.Instance
/// @param {Real} _min Lowest value
/// @param {Real} _max Highest value
/// @return {Array} The numbers in order
function array_create_sequence(_min, _max) {
  work_value = array_create(_max - _min + 1);
  for (var i = _min; i <= _max; i++) {
    work_value[i] = i;
  }
  return work_value;
}

/// @function array_create_sequence_shuffled(_min, _max)
/// @desc Creates an array holding every whole number from _min to _max, in random order.
/// @self Id.Instance
/// @param {Real} _min Lowest value
/// @param {Real} _max Highest value
/// @return {Array} The shuffled numbers
function array_create_sequence_shuffled(_min, _max) {
  work_value = array_create_sequence(_min, _max);
  array_shuffle_ext(work_value);
  return work_value;
}

/// @function rupee_init(_amount)
/// @desc Sets the amount of a rupee and the matching color.
/// @self Id.Instance
/// @param {Real} _amount Amount to apply
function rupee_init(_amount) {
  Amount = _amount;
  show_amount = (Amount > 5);
  Index = rupee_get_index(_amount);
}
